import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/l10n.dart';
import '../models/appointment.dart';
import '../utils/dates.dart';
import 'api_service.dart';

/// FR-20, US-06 (Step 9F): appointment reminders as Android phone
/// notifications, 24 hours and 2 hours before each booked appointment.
///
/// How it works: the app asks the server for the next 60 days of booked
/// appointments and gives Android an alarm for each reminder time. Android
/// keeps those alarms itself, so the notification appears even when the app
/// is closed, and the plugin sets them again after a restart (the receivers
/// in AndroidManifest.xml). No internet is needed when the reminder fires.
///
/// The list is refreshed when the home page opens, every few minutes while
/// the app is open (reminder_banner.dart) and right after booking or
/// cancelling, so a cancelled appointment loses its reminders.
///
/// Web and other platforms: nothing happens; the web app has the in-app
/// banner and the email reminder instead.
class PhoneReminders {
  PhoneReminders._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<void>? _ready;
  static bool _askedPermission = false;

  /// How far ahead to set reminders. The server allows up to 60 days.
  static const _lookAheadHours = 24 * 60;

  /// Hours before the appointment, and the number added to the
  /// notification id so the two reminders of one appointment differ.
  static const _offsets = {24: 0, 2: 1};

  /// Widget tests run as "Android" but have no notification plugin, so
  /// they set this to false.
  static bool enabled = true;

  static bool get _supported =>
      enabled && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Starts the plugin once. Times are given to Android in UTC, so the
  /// phone's own time zone does not matter.
  static Future<void> _init() => _ready ??= () async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }();

  /// Fetches the upcoming appointments and sets their reminders.
  /// Only patients and caregivers have reminders (the server refuses
  /// everyone else). Errors are ignored: reminders are a convenience and
  /// the next refresh tries again.
  static Future<void> refresh(ApiService api, String? role) async {
    if (!_supported || (role != 'patient' && role != 'caregiver')) return;
    try {
      await _init();
      await _askPermissionOnce();
      final upcoming = await api.getReminders(withinHours: _lookAheadHours);
      await _schedule(upcoming);
    } catch (e) {
      debugPrint('Phone reminders not updated: $e');
    }
  }

  /// Removes every reminder that has not fired yet. Called when the user
  /// logs out on purpose, so the next person using this phone does not get
  /// them. (The automatic logout after 15 minutes keeps them; otherwise
  /// they would almost always be gone before their time.)
  static Future<void> clear() async {
    if (!_supported) return;
    try {
      await _init();
      await _plugin.cancelAllPendingNotifications();
    } catch (e) {
      debugPrint('Phone reminders not cleared: $e');
    }
  }

  /// Android 13 and newer asks the user once whether the app may show
  /// notifications. Asked once per app start; if the user said no, Android
  /// does not show the question again and this returns quietly.
  static Future<void> _askPermissionOnce() async {
    if (_askedPermission) return;
    _askedPermission = true;
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  /// Replaces all pending reminders with the ones for [appointments].
  /// Clearing first is what removes reminders of cancelled appointments.
  /// Only pending ones are cleared: a reminder already in the
  /// notification bar stays there.
  static Future<void> _schedule(List<Appointment> appointments) async {
    await _plugin.cancelAllPendingNotifications();
    final t = L10n.current;
    final now = DateTime.now().toUtc();

    for (final a in appointments) {
      for (final entry in _offsets.entries) {
        final fireAt = a.startTime.toUtc().subtract(Duration(hours: entry.key));
        if (!fireAt.isAfter(now)) continue; // that moment has passed
        final body = t.reminderText(
          L10n.iso(a.patientName),
          _when(a.startTime, fireAt),
          L10n.iso(a.doctorName),
        );
        await _plugin.zonedSchedule(
          id: a.id * 2 + entry.value,
          scheduledDate: tz.TZDateTime.from(fireAt, tz.UTC),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'appointment_reminders',
              t.reminderTitle,
              channelDescription: t.reminderChannelInfo,
              importance: Importance.high,
              priority: Priority.high,
              // On a locked screen only "Patient Tracker" shows; the
              // doctor's name and the time appear after unlocking.
              visibility: NotificationVisibility.private,
              // Shows the whole sentence when expanded, not one cut line.
              styleInformation: BigTextStyleInformation(body),
            ),
          ),
          // Android may delay an inexact alarm a few minutes to save
          // battery. Exact alarms would need a permission the user has to
          // switch on by hand in Settings.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: t.reminderTitle,
          body: body,
        );
      }
    }
  }

  /// "today at 10:30" or "tomorrow at 10:30", as seen when the reminder
  /// appears (not when it is set).
  static String _when(DateTime start, DateTime fireAt) {
    final local = start.toLocal();
    final time = Dates.time(local);
    return DateUtils.isSameDay(local, fireAt.toLocal())
        ? L10n.current.todayAt(time)
        : L10n.current.tomorrowAt(time);
  }
}
