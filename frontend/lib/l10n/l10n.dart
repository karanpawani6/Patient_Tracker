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
      'Please verify your email first. Enter the code we sent to it': () =>
          t.srvVerifyEmailFirst,
      'Your email is verified. You can log in now': () => t.srvEmailVerified,
      'No approved or pending caregiver link with this id': () =>
          t.srvNoCaregiverLink,
      'Your current password is wrong': () => t.srvWrongCurrentPassword,
      'This account logs in with its phone, so it needs a phone number': () =>
          t.srvNeedsPhone,
      'This is already your email': () => t.srvAlreadyYourEmail,
      'This is already your phone number': () => t.srvAlreadyYourPhone,
      'Please wait a minute before asking for a new code': () =>
          t.srvWaitForNewCode,
      'If this email is waiting for verification, we have sent a new 6-digit code to it. It is valid for 10 minutes':
          () => t.srvVerifyCodeResent,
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
      'There is no booked appointment today to add a visit for': () =>
          t.srvNoBookingToday,
      'Only the doctor who wrote this visit can edit it': () =>
          t.srvOnlyAuthorEdits,
      'This visit was already edited. Reload and edit the latest version': () =>
          t.srvAlreadyEdited,
      'The patient already has an appointment with this doctor on this day':
          () => t.srvSameDayDoctor,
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
      // Admin, reception and doctor screens (Step 9D).
      "The doctor's account is deactivated": () => t.srvDoctorDeactivated,
      'The doctor is on leave that day': () => t.srvDoctorOnLeave,
      "Outside the doctor's working hours": () => t.srvOutsideHours,
      'Staff account not found': () => t.srvStaffNotFound,
      'This record is already archived': () => t.srvAlreadyArchived,
      'This record is not archived': () => t.srvNotArchived,
      'This doctor does not work at that time': () => t.srvDoctorNotWorking,
      'This doctor already has an appointment at that time': () =>
          t.srvDoctorBusy,
      'This is already the doctor': () => t.srvAlreadyDoctor,
      'No upcoming booked appointment with this id': () =>
          t.srvNoUpcomingBooking,
      'Leave not found': () => t.srvLeaveNotFound,
      'This leave is already over': () => t.srvLeaveOver,
      'Another doctor already has this licence number': () => t.srvLicenceTaken,
      'A doctor needs a specialization and a licence number': () =>
          t.srvDoctorNeedsDetails,
      "Complete this doctor's specialization and licence first (Edit)": () =>
          t.srvCompleteDoctorFirst,
      'Each day can appear only once': () => t.srvDayOnce,
      'Patient or caregiver account not found': () => t.srvAccountNotFound,
      'You can only edit walk-in patients you registered': () =>
          t.srvOnlyOwnWalkIns,
      'Your doctor profile is incomplete. Ask an admin to finish it': () =>
          t.srvDoctorProfileIncomplete,
      'The visit to correct was not found for this patient': () =>
          t.srvCorrectedVisitMissing,
      'Some linked conditions do not belong to this patient': () =>
          t.srvConditionsNotPatients,
      'This patient may already be registered': () => t.srvMayBeRegistered,
      'A prescribed medicine matches a recorded allergy': () =>
          t.srvMedicineMatchesAllergy,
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
    final codeSent = RegExp(
      r'^We have sent a 6-digit code to (\S+)\. It is valid for 10 minutes$',
    ).firstMatch(key);
    if (codeSent != null) return t.srvChangeCodeSent(iso(codeSent.group(1)));

    return message;
  }
}
