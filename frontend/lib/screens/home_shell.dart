import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/user.dart';
import '../state/auth_provider.dart';
import '../widgets/display_settings.dart';
import '../widgets/reminder_banner.dart';
import 'admin/admin_patients_page.dart';
import 'admin/admin_appointments_page.dart';
import 'account/change_login_dialogs.dart';
import 'admin/feedback_page.dart';
import 'admin/logs_page.dart';
import 'admin/staff_page.dart';
import 'appointments/appointment_pages.dart';
import 'appointments/doctor_today_page.dart';
import 'caregivers/care_patients_page.dart';
import 'caregivers/my_caregivers_page.dart';
import 'doctors/doctors_page.dart';
import 'reception/reception_patients_page.dart';
import 'records/patient_record_view.dart';
import 'visits/doctor_patients_page.dart';

/// One entry in the navigation: a label, an icon, and the page it opens.
class _Destination {
  final String label;
  final IconData icon;
  final Widget page;
  const _Destination(this.label, this.icon, this.page);
}

/// The sections each role sees after login, labelled in the language in use.
List<_Destination> _destinationsFor(User user, AppLocalizations t) {
  final profile = _Destination(
    t.navProfile,
    Icons.person_outline,
    const _ProfilePage(),
  );

  switch (user.role) {
    case 'doctor':
      return [
        _Destination(t.navToday, Icons.today_outlined, const DoctorTodayPage()),
        _Destination(
          t.navPatients,
          Icons.groups_outlined,
          const DoctorPatientsPage(),
        ),
        profile,
      ];
    case 'receptionist':
      return [
        _Destination(
          t.navPatients,
          Icons.person_add_alt_outlined,
          const ReceptionPatientsPage(),
        ),
        _Destination(
          t.navAppointments,
          Icons.event_outlined,
          const ReceptionPatientsPage(
            key: ValueKey('reception-appointments'),
            forAppointments: true,
          ),
        ),
        profile,
      ];
    case 'admin':
      return [
        _Destination(t.navStaff, Icons.badge_outlined, const StaffPage()),
        _Destination(
          t.navPatients,
          Icons.groups_outlined,
          const AdminPatientsPage(),
        ),
        _Destination(
          t.navAppointments,
          Icons.event_note_outlined,
          const AdminAppointmentsPage(),
        ),
        _Destination(t.navFeedback, Icons.star_outline, const FeedbackPage()),
        _Destination(t.navLogs, Icons.receipt_long_outlined, const LogsPage()),
        profile,
      ];
    case 'caregiver':
      return [
        _Destination(
          t.navPatients,
          Icons.family_restroom_outlined,
          const CarePatientsPage(),
        ),
        _Destination(
          t.navAppointments,
          Icons.event_outlined,
          const CaregiverAppointmentsPage(),
        ),
        profile,
      ];
    default: // patient
      return [
        _Destination(
          t.navRecords,
          Icons.folder_shared_outlined,
          const PatientRecordView(),
        ),
        _Destination(
          t.navDoctors,
          Icons.medical_services_outlined,
          const DoctorsPage(),
        ),
        _Destination(
          t.navCaregivers,
          Icons.family_restroom_outlined,
          const MyCaregiversPage(),
        ),
        _Destination(
          t.navAppointments,
          Icons.event_outlined,
          const MyAppointmentsPage(),
        ),
        profile,
      ];
  }
}

/// The frame around every signed-in screen: a title bar, a logout button and
/// the navigation. It is responsive:
/// - narrow screens (phones): a bottom navigation bar
/// - wide screens (tablets, browsers): a side rail on the left
/// The same code therefore serves the Android app and the website.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  /// Screens at least this wide get the side rail.
  static const double _wideBreakpoint = 720;

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    // For one frame during logout the user is already null.
    if (user == null) return const SizedBox.shrink();

    final t = context.t;
    final destinations = _destinationsFor(user, t);
    final index = _index.clamp(0, destinations.length - 1);
    final isWide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;
    // FR-20: patients and caregivers see appointment reminders above
    // every page.
    final hasReminders = user.role == 'patient' || user.role == 'caregiver';
    final page = hasReminders
        ? ReminderBanner(role: user.role, child: destinations[index].page)
        : destinations[index].page;

    return Scaffold(
      appBar: AppBar(
        title: Text(destinations[index].label),
        actions: [
          if (isWide)
            Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Text('${user.fullName} (${t.roleName(user.role)})'),
              ),
            ),
          IconButton(
            tooltip: t.logOut,
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon),
                        label: Text(d.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: page),
              ],
            )
          : page,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: index,
              // With more than five sections (admin) the labels do not fit
              // under every icon, so only the selected one is labelled.
              labelBehavior: destinations.length > 5
                  ? NavigationDestinationLabelBehavior.onlyShowSelected
                  : null,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final d in destinations)
                  NavigationDestination(icon: Icon(d.icon), label: d.label),
              ],
            ),
    );
  }
}

/// Shows the logged-in user's own details, straight from AuthProvider,
/// and their language and text size settings (NFR-13, NFR-14).
class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();
    final t = context.t;
    // Patients and caregivers change their own login; staff accounts are
    // managed by the admin.
    final canChange = user.role == 'patient' || user.role == 'caregiver';

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ProfileHeader(user: user),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: Text(t.email),
                    subtitle: Text(user.email ?? t.notProvided),
                    trailing: canChange
                        ? TextButton(
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => const ChangeEmailDialog(),
                            ),
                            child: Text(t.change),
                          )
                        : null,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: Text(t.profilePhone),
                    subtitle: Text(user.phone ?? t.notProvided),
                    trailing: canChange
                        ? TextButton(
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => const ChangePhoneDialog(),
                            ),
                            child: Text(t.change),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const DisplaySettings(),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => auth.logout(),
              icon: const Icon(Icons.logout),
              label: Text(t.logOut),
            ),
          ],
        ),
      ),
    );
  }
}

/// Initials in a green circle, the name, and the role as a small label.
class _ProfileHeader extends StatelessWidget {
  final User user;
  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final initials = user.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase())
        .join();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: Text(initials, style: theme.textTheme.titleLarge),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.iso(user.fullName),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  context.t.roleName(user.role),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
