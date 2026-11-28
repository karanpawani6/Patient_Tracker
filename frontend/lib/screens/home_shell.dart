import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../state/auth_provider.dart';
import '../widgets/reminder_banner.dart';
import 'admin/admin_patients_page.dart';
import 'admin/feedback_page.dart';
import 'admin/staff_page.dart';
import 'appointments/appointment_pages.dart';
import 'appointments/doctor_today_page.dart';
import 'caregivers/care_patients_page.dart';
import 'caregivers/my_caregivers_page.dart';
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

/// The sections each role sees after login. The pages are placeholders for
/// now; each later step replaces one with the real screen.
List<_Destination> _destinationsFor(User user) {
  const profile = _Destination('Profile', Icons.person_outline, _ProfilePage());

  switch (user.role) {
    case 'doctor':
      return const [
        _Destination('Today', Icons.today_outlined, DoctorTodayPage()),
        _Destination('Patients', Icons.groups_outlined, DoctorPatientsPage()),
        profile,
      ];
    case 'receptionist':
      return const [
        _Destination(
          'Patients',
          Icons.person_add_alt_outlined,
          ReceptionPatientsPage(),
        ),
        _Destination(
          'Appointments',
          Icons.event_outlined,
          ReceptionPatientsPage(
            key: ValueKey('reception-appointments'),
            forAppointments: true,
          ),
        ),
        profile,
      ];
    case 'admin':
      return const [
        _Destination('Staff', Icons.badge_outlined, StaffPage()),
        _Destination('Patients', Icons.groups_outlined, AdminPatientsPage()),
        _Destination('Feedback', Icons.star_outline, FeedbackPage()),
        _Destination(
          'Logs',
          Icons.receipt_long_outlined,
          _ComingSoon('Access logs', 'Step 8 (FR-26)'),
        ),
        profile,
      ];
    case 'caregiver':
      return const [
        _Destination(
          'Patients',
          Icons.family_restroom_outlined,
          CarePatientsPage(),
        ),
        _Destination(
          'Appointments',
          Icons.event_outlined,
          CaregiverAppointmentsPage(),
        ),
        profile,
      ];
    default: // patient
      return const [
        _Destination(
          'Records',
          Icons.folder_shared_outlined,
          PatientRecordView(),
        ),
        _Destination(
          'Caregivers',
          Icons.family_restroom_outlined,
          MyCaregiversPage(),
        ),
        _Destination(
          'Appointments',
          Icons.event_outlined,
          MyAppointmentsPage(),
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

    final destinations = _destinationsFor(user);
    final index = _index.clamp(0, destinations.length - 1);
    final isWide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;
    // FR-20: patients and caregivers see appointment reminders above
    // every page.
    final hasReminders = user.role == 'patient' || user.role == 'caregiver';
    final page = hasReminders
        ? ReminderBanner(child: destinations[index].page)
        : destinations[index].page;

    return Scaffold(
      appBar: AppBar(
        title: Text(destinations[index].label),
        actions: [
          if (isWide)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text('${user.fullName} (${user.roleLabel})'),
              ),
            ),
          IconButton(
            tooltip: 'Log out',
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
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final d in destinations)
                  NavigationDestination(icon: Icon(d.icon), label: d.label),
              ],
            ),
    );
  }
}

/// Placeholder for a feature that a later step will build.
class _ComingSoon extends StatelessWidget {
  final String title;
  final String plannedIn;
  const _ComingSoon(this.title, this.plannedIn);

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
              Icons.construction,
              size: 48,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text('Coming in $plannedIn', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Shows the logged-in user's own details, straight from AuthProvider.
class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Name'),
              subtitle: Text(user.fullName),
            ),
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('Role'),
              subtitle: Text(user.roleLabel),
            ),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Email'),
              subtitle: Text(user.email ?? 'Not provided'),
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: const Text('Phone'),
              subtitle: Text(user.phone ?? 'Not provided'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => auth.logout(),
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}
