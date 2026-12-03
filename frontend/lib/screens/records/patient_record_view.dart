import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../models/appointment.dart';
import '../../models/patient.dart';
import '../../models/report.dart';
import '../../models/visit.dart';
import '../../services/api_service.dart';
import '../../state/auth_provider.dart';
import '../../utils/dates.dart';
import '../visits/rate_visit_dialog.dart';
import '../visits/visit_form_screen.dart';
import '../visits/visits_card.dart';
import 'activity_screen.dart';
import 'entry_form_screen.dart';
import 'profile_form_screen.dart';
import 'record_overview.dart';
import 'report_upload_screen.dart';

/// A patient's whole record on one screen: personal details, medical
/// history, allergies and medications (US-02, FR-05).
///
/// - [patientId] null: the logged-in patient's own record (GET /patients/me).
///   If they have no profile yet, they are invited to create one.
/// - [patientId] set: that patient's record, for a caregiver, doctor or
///   admin. The backend decides whether the user may open it (NFR-03).
class PatientRecordView extends StatefulWidget {
  final int? patientId;
  const PatientRecordView({super.key, this.patientId});

  @override
  State<PatientRecordView> createState() => _PatientRecordViewState();
}

class _PatientRecordViewState extends State<PatientRecordView> {
  late Future<PatientRecord?> _future;

  /// The visit history, loaded together with the record (FR-13).
  List<Visit> _visits = const [];

  /// The soonest booked appointment, for the overview card.
  Appointment? _next;

  /// Doctors: true while the patient has a booking with them today that
  /// has no visit yet. Only then is "Add visit" shown (one visit per booking).
  bool _canAddVisit = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<PatientRecord?> _load() async {
    final api = context.read<ApiService>();
    final id = widget.patientId;
    final record = id == null
        ? await api.getMyRecord()
        : await api.getRecord(id);
    if (record != null) {
      _visits = await api.getVisits(record.profile.id);
      _next = await _nextAppointment(api, record.profile.id);
      _canAddVisit = _isDoctor && await _doctorCanAddVisit(api, record.profile.id);
    }
    return record;
  }

  /// The overview is a convenience: if the appointments cannot be read,
  /// the record still opens, just without the next appointment.
  Future<Appointment?> _nextAppointment(ApiService api, int patientId) async {
    try {
      final upcoming =
          (await api.getAppointments(patientId))
              .where((a) => a.isUpcoming)
              .toList()
            ..sort((a, b) => a.startTime.compareTo(b.startTime));
      return upcoming.isEmpty ? null : upcoming.first;
    } on ApiException {
      return null;
    }
  }

  Future<bool> _doctorCanAddVisit(ApiService api, int patientId) async {
    try {
      return await api.canAddVisit(patientId);
    } on ApiException {
      return false;
    }
  }

  /// Only doctors add visits (FR-14); for everyone else the history is
  /// read-only (FR-17). The backend enforces this too. Read as nullable so
  /// the screen also works where no AuthProvider exists (widget tests).
  bool get _isDoctor => context.read<AuthProvider?>()?.user?.role == 'doctor';

  /// FR-21: only the patient rates their own visits.
  bool get _isPatient => context.read<AuthProvider?>()?.user?.role == 'patient';

  Future<void> _rateVisit(Visit visit) async {
    final saved = await showRateVisitDialog(context, visit);
    if (!saved || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.t.thanksFeedback)));
    _reload();
  }

  void _openVisitForm(PatientRecord record, {Visit? correcting}) => _open(
    VisitFormScreen(
      patientId: record.profile.id,
      patientName: record.profile.fullName,
      conditions: record.entries[RecordSection.conditions]!,
      allergies: record.entries[RecordSection.allergies]!,
      correcting: correcting,
    ),
  );

  /// Loads the record again and redraws the screen.
  /// The braces matter: `setState(() => _future = _load())` would *return*
  /// the Future, which setState rejects, and the screen would not redraw.
  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  /// Opens a form screen and reloads the record if it saved something.
  Future<void> _open(Widget screen) async {
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => screen));
    if (saved == true && mounted) _reload();
  }

  Future<void> _archive(
    PatientRecord record,
    RecordSection section,
    HealthEntry entry,
  ) async {
    final title = L10n.iso(entry.values[section.mainField.key]);
    final t = context.t;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.removeItemTitle(section.singular)),
        content: Text(t.archivedNotDeleted(title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ApiService>().archiveEntry(
        record.profile.id,
        section,
        entry.id,
      );
      messenger.showSnackBar(SnackBar(content: Text(t.removedItem(title))));
      if (mounted) _reload();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  /// Opens a report in a new browser tab (web) or the phone's browser or
  /// PDF viewer (Android). The backend gives a link valid for 2 minutes.
  Future<void> _openReport(PatientRecord record, Report report) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final url = await context.read<ApiService>().getReportLink(
        record.profile.id,
        report.id,
      );
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        messenger.showSnackBar(
          SnackBar(content: Text(L10n.current.reportOpenFailed)),
        );
      }
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _archiveReport(PatientRecord record, Report report) async {
    final t = context.t;
    final title = L10n.iso(report.title);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.removeReportTitle),
        content: Text(t.archivedNotDeleted(title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ApiService>().archiveReport(
        record.profile.id,
        report.id,
      );
      messenger.showSnackBar(SnackBar(content: Text(t.removedItem(title))));
      if (mounted) _reload();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PatientRecord?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _ErrorMessage(
            message: snapshot.error.toString(),
            onRetry: _reload,
          );
        }
        final record = snapshot.data;
        if (record == null) {
          return _NoProfileYet(
            onCreate: () => _open(const ProfileFormScreen()),
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            _reload();
            await _future;
          },
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (record.profile.isArchived)
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: ListTile(
                        leading: const Icon(Icons.archive_outlined),
                        title: Text(context.t.recordArchivedTitle),
                        subtitle: Text(context.t.recordArchivedBody),
                      ),
                    ),
                  // Overview first (Step 10): who, next appointment and the
                  // key facts; the full details follow.
                  if (widget.patientId == null)
                    RecordGreeting(fullName: record.profile.fullName),
                  PatientIdCard(
                    profile: record.profile,
                    showName: widget.patientId != null,
                    // Doctors cannot change personal details (backend:
                    // refuse_doctor in access.py).
                    onEdit: _isDoctor
                        ? null
                        : () => _open(
                            ProfileFormScreen(existing: record.profile),
                          ),
                    onActivity: () => _open(
                      ActivityScreen(
                        patientId: record.profile.id,
                        patientName: record.profile.fullName,
                      ),
                    ),
                  ),
                  // A reminder for the patient; not shown to doctors.
                  if (!_isDoctor) NextAppointmentCard(next: _next),
                  HealthSummaryCard(record: record),
                  _ProfileCard(profile: record.profile),
                  VisitsCard(
                    visits: _visits,
                    onAdd: _canAddVisit ? () => _openVisitForm(record) : null,
                    addHint: _isDoctor ? context.t.addVisitHint : null,
                    onEdit: _isDoctor
                        ? (v) => _openVisitForm(record, correcting: v)
                        : null,
                    editorId: context.read<AuthProvider?>()?.user?.id,
                    onRate: _isPatient ? _rateVisit : null,
                  ),
                  for (final section in RecordSection.values)
                    _SectionCard(
                      section: section,
                      entries: record.entries[section]!,
                      onAdd: () => _open(
                        EntryFormScreen(
                          patientId: record.profile.id,
                          section: section,
                        ),
                      ),
                      onEdit: (entry) => _open(
                        EntryFormScreen(
                          patientId: record.profile.id,
                          section: section,
                          existing: entry,
                        ),
                      ),
                      // Doctors add and edit entries but cannot remove them.
                      onArchive: _isDoctor
                          ? null
                          : (entry) => _archive(record, section, entry),
                    ),
                  _ReportsCard(
                    reports: record.reports,
                    onUpload: () =>
                        _open(ReportUploadScreen(patientId: record.profile.id)),
                    onOpen: (report) => _openReport(record, report),
                    // Doctors upload reports but cannot remove them.
                    onArchive: _isDoctor
                        ? null
                        : (report) => _archiveReport(record, report),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Personal details, below the overview. (Name, patient ID and the edit
/// and history buttons are on PatientIdCard.)
class _ProfileCard extends StatelessWidget {
  final PatientProfile profile;
  const _ProfileCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;
    final p = profile;

    Widget row(IconData icon, String label, String? value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 110,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(
              value == null ? t.notProvided : L10n.iso(value),
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.personalDetails, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            row(Icons.phone_outlined, t.profilePhone, p.phone),
            row(Icons.email_outlined, t.email, p.email),
            row(Icons.home_outlined, t.address, p.address),
            const SizedBox(height: 8),
            // Who created and who last changed the profile (FR-08).
            Text(
              [
                t.createdByOn(
                  L10n.iso(p.registeredByName),
                  Dates.displayDateTime(p.createdAt),
                ),
                if (p.updatedByName != null)
                  t.updatedByOn(
                    L10n.iso(p.updatedByName),
                    Dates.displayDateTime(p.updatedAt),
                  ),
              ].join('\n'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of medical history / allergies / medications.
class _SectionCard extends StatelessWidget {
  final RecordSection section;
  final List<HealthEntry> entries;
  final VoidCallback onAdd;
  final void Function(HealthEntry) onEdit;

  /// Null hides "Remove" (doctors).
  final void Function(HealthEntry)? onArchive;

  const _SectionCard({
    required this.section,
    required this.entries,
    required this.onAdd,
    required this.onEdit,
    this.onArchive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      section.title,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                    label: Text(context.t.addItem(section.singular)),
                  ),
                ],
              ),
            ),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  context.t.nothingAddedYet,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ),
            for (final entry in entries) _entryTile(context, entry),
          ],
        ),
      ),
    );
  }

  Widget _entryTile(BuildContext context, HealthEntry entry) {
    final theme = Theme.of(context);
    final t = context.t;
    final summary = entry.summary(section);
    // FR-08: who added it and who last edited it, with the time.
    final audit = [
      t.addedByOn(
        L10n.iso(entry.enteredByName),
        Dates.displayDateTime(entry.createdAt),
      ),
      if (entry.updatedAt != null)
        t.editedByOn(
          L10n.iso(entry.updatedByName ?? t.unknownPerson),
          Dates.displayDateTime(entry.updatedAt!),
        ),
    ].join('\n');

    return ListTile(
      title: Text(entry.values[section.mainField.key].toString()),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (summary.isNotEmpty) Text(summary),
          Text(
            audit,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
      isThreeLine: summary.isNotEmpty,
      trailing: PopupMenuButton<String>(
        tooltip: t.options,
        onSelected: (choice) =>
            choice == 'edit' ? onEdit(entry) : onArchive?.call(entry),
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(t.edit)),
          if (onArchive != null)
            PopupMenuItem(value: 'archive', child: Text(t.remove)),
        ],
      ),
      onTap: () => onEdit(entry),
    );
  }
}

/// Uploaded reports and old prescriptions (US-03, FR-07).
class _ReportsCard extends StatelessWidget {
  final List<Report> reports;
  final VoidCallback onUpload;
  final void Function(Report) onOpen;

  /// Null hides "Remove" (doctors).
  final void Function(Report)? onArchive;

  const _ReportsCard({
    required this.reports,
    required this.onUpload,
    required this.onOpen,
    this.onArchive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.t.reports,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onUpload,
                    icon: const Icon(Icons.upload_file),
                    label: Text(context.t.uploadReport),
                  ),
                ],
              ),
            ),
            if (reports.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  context.t.noReportsYet,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ),
            for (final report in reports)
              ListTile(
                leading: Icon(
                  report.isPdf
                      ? Icons.picture_as_pdf_outlined
                      : Icons.image_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(report.title),
                // FR-08: who uploaded it, e.g. a caregiver for the patient.
                subtitle: Text(
                  '${L10n.iso('${report.fileType.toUpperCase()} · ${report.sizeLabel}')} · '
                  '${context.t.uploadedByOn(L10n.iso(report.uploadedByName), Dates.displayDateTime(report.uploadedAt))}',
                ),
                trailing: PopupMenuButton<String>(
                  tooltip: context.t.options,
                  onSelected: (choice) => choice == 'open'
                      ? onOpen(report)
                      : onArchive?.call(report),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'open', child: Text(context.t.open)),
                    if (onArchive != null)
                      PopupMenuItem(
                        value: 'archive',
                        child: Text(context.t.remove),
                      ),
                  ],
                ),
                onTap: () => onOpen(report),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shown to a new patient who has not filled in their details yet.
class _NoProfileYet extends StatelessWidget {
  final VoidCallback onCreate;
  const _NoProfileYet({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_ind_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(context.t.welcome, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(context.t.welcomeBody, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.edit_note),
              label: Text(context.t.createMyProfile),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorMessage({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.t.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
