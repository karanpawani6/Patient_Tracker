import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

import 'package:provider/provider.dart';

import '../models/appointment.dart';
import '../services/api_service.dart';
import '../services/phone_reminders.dart';
import '../utils/dates.dart';

/// FR-20, US-06: a banner above the page for appointments in the next 24
/// hours (patients and caregivers). It asks the server when it appears and
/// then every few minutes, so a reminder shows up even if the app stays
/// open. The email reminder is sent by the backend (reminders.py). On
/// Android each check also refreshes the phone notifications
/// (phone_reminders.dart, Step 9F).
///
/// "OK" hides one reminder until the next login (the list of hidden
/// reminders lives only in this widget).
class ReminderBanner extends StatefulWidget {
  final Widget child;

  /// The logged-in user's role; with 'patient' or 'caregiver' the phone
  /// notifications are refreshed too (Android only).
  final String? role;
  const ReminderBanner({super.key, required this.child, this.role});

  @override
  State<ReminderBanner> createState() => _ReminderBannerState();
}

class _ReminderBannerState extends State<ReminderBanner> {
  static const _checkEvery = Duration(minutes: 5);

  List<Appointment> _due = const [];
  final Set<int> _hidden = {};
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _check();
    _timer = Timer.periodic(_checkEvery, (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final api = context.read<ApiService>();
    PhoneReminders.refresh(api, widget.role);
    try {
      final due = await api.getReminders();
      if (!mounted) return;
      setState(() {
        _due = due;
      });
    } on ApiException {
      // A reminder is a convenience: if the check fails (no network), the
      // page still works, and the next check tries again.
    }
  }

  /// "today at 10:30" or "tomorrow at 10:30".
  static String _when(DateTime start) {
    final local = start.toLocal();
    final today = DateUtils.dateOnly(DateTime.now());
    final time = Dates.time(local);
    return DateUtils.isSameDay(local, today)
        ? L10n.current.todayAt(time)
        : L10n.current.tomorrowAt(time);
  }

  @override
  Widget build(BuildContext context) {
    final visible = _due.where((a) => !_hidden.contains(a.id)).toList();
    // Always the same Column, with or without banners: returning the page
    // alone when there is no reminder would rebuild it from scratch (and
    // lose anything typed) whenever a reminder appears or is closed.
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        for (final a in visible)
          MaterialBanner(
            key: ValueKey(a.id),
            backgroundColor: colors.secondaryContainer,
            leading: Icon(
              Icons.notifications_active_outlined,
              color: colors.onSecondaryContainer,
            ),
            content: Text(
              context.t.reminderText(
                L10n.iso(a.patientName),
                _when(a.startTime),
                L10n.iso(a.doctorName),
              ),
              style: TextStyle(color: colors.onSecondaryContainer),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _hidden.add(a.id);
                  });
                },
                child: Text(context.t.ok),
              ),
            ],
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
