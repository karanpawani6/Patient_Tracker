import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// English and Urdu (NFR-13).
///
/// The app's sentences live in app_en.arb and app_ur.arb. `flutter gen-l10n`
/// (run by itself on flutter run / build) turns them into AppLocalizations,
/// with one getter per sentence, e.g. `t.logIn`.
///
/// In a widget:   `context.t.logIn`
/// Without a BuildContext (validators, server messages): `L10n.current.logIn`
extension L10nContext on BuildContext {
  /// Falls back to L10n.current where no translations are set up above
  /// this widget (e.g. a widget test with a plain MaterialApp).
  AppLocalizations get t =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      L10n.current;
}

class L10n {
  L10n._();

  /// The sentences of the language in use. SettingsProvider updates it
  /// whenever the language changes.
  static AppLocalizations current = lookupAppLocalizations(const Locale('en'));

  static void use(String language) {
    current = lookupAppLocalizations(Locale(language));
  }

  static bool get isUrdu => current.localeName == 'ur';

  /// Marks a piece of data (a name, email, phone, "O+", a patient ID) as
  /// its own island inside a sentence, so right-to-left Urdu text does not
  /// reorder it: "O+" stays "O+", not "+O". The marks are invisible
  /// Unicode characters (first-strong isolate ... pop isolate).
  /// Only needed in Urdu: in English the text is left to right anyway.
  static String iso(Object? value) =>
      isUrdu ? '\u2068${value ?? ''}\u2069' : '${value ?? ''}';

  /// A message the server sent (in English) in the user's language.
  /// Messages not in this list are shown as they are, in English.
  static String server(String message) {
    if (!isUrdu) return message;
    final t = current;
    final text = message.trim();
    final key = text.endsWith('.') ? text.substring(0, text.length - 1) : text;
    final known = <String, String Function()>{
      'Incorrect email/phone or password': () => t.errWrongLogin,
      'This account has been deactivated': () => t.errDeactivated,
      'Too many failed attempts. Please try again later': () =>
          t.errLockedTryLater,
      'An account with this email or phone already exists': () =>
          t.errAccountExists,
      'The code is wrong or has expired. Request a new code': () =>
          t.errCodeWrong,
      'You do not have permission to do this': () => t.errNoPermission,
      'Invalid or expired token': () => t.errSessionInvalid,
      'If an account with this email exists, we have sent a 6-digit code to it. It is valid for 15 minutes':
          () => t.msgCodeSent,
      'Your password has been changed. You can log in now': () =>
          t.msgPasswordChanged,
      'Appointment not found': () => t.srvAppointmentNotFound,
      'Doctor not found': () => t.srvDoctorNotFound,
      'Enter a title for the report': () => t.srvEnterReportTitle,
      'Entry not found': () => t.srvEntryNotFound,
      'Link not found': () => t.srvLinkNotFound,
      'No patient found with this ID': () => t.srvNoPatientWithId,
      'Only JPG, PNG and PDF files are allowed': () => t.errFileType,
      'Only upcoming booked appointments can be cancelled': () =>
          t.srvOnlyUpcomingCancel,
      'Patient not found': () => t.srvPatientNotFound,
      'Report not found': () => t.srvReportNotFound,
      'Sorry, this slot was just booked by someone else. Choose another': () =>
          t.srvSlotTaken,
      'The file is empty': () => t.srvFileEmpty,
      'The file is larger than 5 MB': () => t.errFileTooBig,
      'The patient already has an appointment at this time': () =>
          t.srvPatientBusy,
      'This entry is a correction. Rate the original visit instead': () =>
          t.srvRateOriginal,
      'This is not a bookable time slot': () => t.srvNotBookable,
      'This link is invalid or has expired': () => t.srvLinkInvalid,
      'This link was changed meanwhile. Please reload': () => t.srvLinkChanged,
      'This patient does not use the app, so they cannot approve requests':
          () => t.srvPatientNoApp,
      'This record is archived. Restore it to make changes': () =>
          t.srvRecordArchived,
      'Visit not found': () => t.srvVisitNotFound,
      'You already have a pending or approved link with this patient': () =>
          t.srvLinkExists,
      'You do not have access to this patient': () => t.srvNoAccessPatient,
      'You have already rated this visit': () => t.srvAlreadyRated,
      'You have not created your patient profile yet': () => t.srvNoProfileYet,
      'Your profile already exists': () => t.srvProfileExists,
    };
    final found = known[key];
    if (found != null) return found();

    // Messages with a number in them.
    final locked = RegExp(
      r'^Too many failed attempts\. Account locked for (\d+) minutes$',
    ).firstMatch(key);
    if (locked != null) return t.errLockedMinutes(int.parse(locked.group(1)!));
    final dayAhead = RegExp(
      r'^Choose a day between today and (\d+) days ahead$',
    ).firstMatch(key);
    if (dayAhead != null) {
      return t.srvChooseDayAhead(int.parse(dayAhead.group(1)!));
    }

    return message;
  }
}
