// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Patient Tracker';

  @override
  String get loginSubtitle => 'Log in to continue';

  @override
  String get emailOrPhone => 'Email or phone number';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get enterEmailOrPhone => 'Enter your email or phone number';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get logIn => 'Log in';

  @override
  String get newHereCreateAccount => 'New here? Create an account';

  @override
  String get createAccountTitle => 'Create an account';

  @override
  String get registerSubtitle => 'For patients and caregivers';

  @override
  String get fullName => 'Full name';

  @override
  String get loginWithThis => 'You will use this to log in';

  @override
  String get phoneOptional => 'Phone number (optional)';

  @override
  String get phoneOptionalHelp => 'Add a phone number as well as your email';

  @override
  String get phoneAlreadyEntered =>
      'You already entered a phone number above. Leave this empty.';

  @override
  String get passwordHelp => 'At least 8 characters';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDontMatch => 'Passwords do not match';

  @override
  String get createAccountButton => 'Create account';

  @override
  String get haveAccountLogIn => 'Already have an account? Log in';

  @override
  String get passwordChangedTitle => 'Password changed';

  @override
  String get passwordChangedSubtitle =>
      'You can now log in with your new password.';

  @override
  String get backToLogIn => 'Back to log in';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotEnterCode =>
      'Enter the 6-digit code from the email and choose a new password.';

  @override
  String get forgotEnterEmail =>
      'Enter your account email. We will send you a code to reset your password.';

  @override
  String get email => 'Email';

  @override
  String get sixDigitCode => '6-digit code';

  @override
  String get enterSixDigits => 'Enter the 6 digits from the email';

  @override
  String get newPassword => 'New password';

  @override
  String get repeatNewPassword => 'Repeat new password';

  @override
  String get changePassword => 'Change password';

  @override
  String get sendCode => 'Send code';

  @override
  String get sendNewCode => 'Didn\'t get it? Send a new code';

  @override
  String get phoneOnlyAskAdmin =>
      'Registered with a phone number only? Ask the hospital admin to reset your password.';

  @override
  String get valFullName => 'Enter your full name';

  @override
  String get valNameTooLong => 'Name is too long';

  @override
  String get valEmail => 'Enter a valid email address';

  @override
  String valPhone(int count) {
    return 'A phone number needs 11 to 13 digits (you entered $count). Example: 03001234567';
  }

  @override
  String get valPasswordShort => 'Password must be at least 8 characters';

  @override
  String get valPasswordLong => 'Password is too long';

  @override
  String get navProfile => 'Profile';

  @override
  String get navToday => 'Today';

  @override
  String get navPatients => 'Patients';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navStaff => 'Staff';

  @override
  String get navFeedback => 'Feedback';

  @override
  String get navLogs => 'Logs';

  @override
  String get navRecords => 'Records';

  @override
  String get navDoctors => 'Doctors';

  @override
  String get navCaregivers => 'Caregivers';

  @override
  String get logOut => 'Log out';

  @override
  String get profileName => 'Name';

  @override
  String get profileRole => 'Role';

  @override
  String get profilePhone => 'Phone';

  @override
  String get notProvided => 'Not provided';

  @override
  String roleName(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'patient': 'Patient',
      'caregiver': 'Caregiver',
      'doctor': 'Doctor',
      'receptionist': 'Receptionist',
      'admin': 'Admin',
      'other': 'User',
    });
    return '$_temp0';
  }

  @override
  String get language => 'Language';

  @override
  String get textSize => 'Text size';

  @override
  String get sizeSmall => 'Small';

  @override
  String get sizeNormal => 'Normal';

  @override
  String get sizeLarge => 'Large';

  @override
  String get sizeLarger => 'Larger';

  @override
  String get sizeLargest => 'Largest';

  @override
  String get textPreview =>
      'Preview: your next appointment is on Monday at 10:30.';

  @override
  String savedOnDeviceOnly(String message) {
    return 'Saved on this device only. $message';
  }

  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';

  @override
  String inactivityLogout(int minutes) {
    return 'You were logged out after $minutes minutes of inactivity.';
  }

  @override
  String get errNoServer =>
      'Cannot reach the server. Check your connection and try again.';

  @override
  String get errWrongLogin => 'Incorrect email/phone or password';

  @override
  String get errDeactivated => 'This account has been deactivated';

  @override
  String get errLockedTryLater =>
      'Too many failed attempts. Please try again later.';

  @override
  String errLockedMinutes(int minutes) {
    return 'Too many failed attempts. Account locked for $minutes minutes.';
  }

  @override
  String get errAccountExists =>
      'An account with this email or phone already exists';

  @override
  String get errCodeWrong =>
      'The code is wrong or has expired. Request a new code.';

  @override
  String get errNoPermission => 'You do not have permission to do this';

  @override
  String get errSessionInvalid =>
      'Your session is no longer valid. Please log in again.';

  @override
  String get msgCodeSent =>
      'If an account with this email exists, we have sent a 6-digit code to it. It is valid for 15 minutes.';

  @override
  String get msgPasswordChanged =>
      'Your password has been changed. You can log in now.';

  @override
  String get errFieldPhone => 'Phone number must be 11 to 13 digits.';

  @override
  String get errFieldEmail => 'Enter a valid email address.';

  @override
  String get errFieldPassword => 'Password must be 8 to 128 characters.';

  @override
  String get errFieldFullName => 'Enter your full name (2 to 100 characters).';

  @override
  String get errFieldDob => 'Enter a valid date of birth.';

  @override
  String get errFieldGender => 'Choose a gender.';

  @override
  String get errFieldBloodGroup => 'Choose a blood group.';

  @override
  String get errFieldPatientCode => 'Enter a patient ID like PT-000005.';

  @override
  String get errFieldDiagnosis => 'Enter the diagnosis.';

  @override
  String get errFieldPrescription =>
      'Fill in medicine, dosage and frequency for every prescription.';

  @override
  String get errFileTooBig => 'The file is larger than 5 MB.';

  @override
  String get errFileType => 'Only JPG, PNG and PDF files are allowed.';

  @override
  String get errInvalidForm =>
      'Some of the details are not valid. Please check the form.';

  @override
  String errGeneric(String status) {
    return 'Something went wrong (error $status). Please try again.';
  }
}
