import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Patient Tracker'**
  String get appTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue'**
  String get loginSubtitle;

  /// No description provided for @emailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get emailOrPhone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @enterEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone number'**
  String get enterEmailOrPhone;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @newHereCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get newHereCreateAccount;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccountTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For patients and caregivers'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @loginWithThis.
  ///
  /// In en, this message translates to:
  /// **'You will use this to log in'**
  String get loginWithThis;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get phoneOptional;

  /// No description provided for @phoneOptionalHelp.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number as well as your email'**
  String get phoneOptionalHelp;

  /// No description provided for @phoneAlreadyEntered.
  ///
  /// In en, this message translates to:
  /// **'You already entered a phone number above. Leave this empty.'**
  String get phoneAlreadyEntered;

  /// No description provided for @passwordHelp.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHelp;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDontMatch;

  /// No description provided for @createAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountButton;

  /// No description provided for @haveAccountLogIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccountLogIn;

  /// No description provided for @passwordChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChangedTitle;

  /// No description provided for @passwordChangedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can now log in with your new password.'**
  String get passwordChangedSubtitle;

  /// No description provided for @backToLogIn.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogIn;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from the email and choose a new password.'**
  String get forgotEnterCode;

  /// No description provided for @forgotEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email. We will send you a code to reset your password.'**
  String get forgotEnterEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @sixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get sixDigitCode;

  /// No description provided for @enterSixDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits from the email'**
  String get enterSixDigits;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @repeatNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get repeatNewPassword;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @sendNewCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get it? Send a new code'**
  String get sendNewCode;

  /// No description provided for @phoneOnlyAskAdmin.
  ///
  /// In en, this message translates to:
  /// **'Registered with a phone number only? Ask the hospital admin to reset your password.'**
  String get phoneOnlyAskAdmin;

  /// No description provided for @valFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get valFullName;

  /// No description provided for @valNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long'**
  String get valNameTooLong;

  /// No description provided for @valEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get valEmail;

  /// No description provided for @valPhone.
  ///
  /// In en, this message translates to:
  /// **'A phone number needs 11 to 13 digits (you entered {count}). Example: 03001234567'**
  String valPhone(int count);

  /// No description provided for @valPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get valPasswordShort;

  /// No description provided for @valPasswordLong.
  ///
  /// In en, this message translates to:
  /// **'Password is too long'**
  String get valPasswordLong;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get navPatients;

  /// No description provided for @navAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get navAppointments;

  /// No description provided for @navStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get navStaff;

  /// No description provided for @navFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get navFeedback;

  /// No description provided for @navLogs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get navLogs;

  /// No description provided for @navRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get navRecords;

  /// No description provided for @navDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get navDoctors;

  /// No description provided for @navCaregivers.
  ///
  /// In en, this message translates to:
  /// **'Caregivers'**
  String get navCaregivers;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRole;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @roleName.
  ///
  /// In en, this message translates to:
  /// **'{role, select, patient{Patient} caregiver{Caregiver} doctor{Doctor} receptionist{Receptionist} admin{Admin} other{User}}'**
  String roleName(String role);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get sizeNormal;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @sizeLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get sizeLarger;

  /// No description provided for @sizeLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get sizeLargest;

  /// No description provided for @textPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview: your next appointment is on Monday at 10:30.'**
  String get textPreview;

  /// No description provided for @savedOnDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device only. {message}'**
  String savedOnDeviceOnly(String message);

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @inactivityLogout.
  ///
  /// In en, this message translates to:
  /// **'You were logged out after {minutes} minutes of inactivity.'**
  String inactivityLogout(int minutes);

  /// No description provided for @errNoServer.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection and try again.'**
  String get errNoServer;

  /// No description provided for @errWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email/phone or password'**
  String get errWrongLogin;

  /// No description provided for @errDeactivated.
  ///
  /// In en, this message translates to:
  /// **'This account has been deactivated'**
  String get errDeactivated;

  /// No description provided for @errLockedTryLater.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Please try again later.'**
  String get errLockedTryLater;

  /// No description provided for @errLockedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Account locked for {minutes} minutes.'**
  String errLockedMinutes(int minutes);

  /// No description provided for @errAccountExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email or phone already exists'**
  String get errAccountExists;

  /// No description provided for @errCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired. Request a new code.'**
  String get errCodeWrong;

  /// No description provided for @errNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this'**
  String get errNoPermission;

  /// No description provided for @errSessionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Your session is no longer valid. Please log in again.'**
  String get errSessionInvalid;

  /// No description provided for @msgCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If an account with this email exists, we have sent a 6-digit code to it. It is valid for 15 minutes.'**
  String get msgCodeSent;

  /// No description provided for @msgPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed. You can log in now.'**
  String get msgPasswordChanged;

  /// No description provided for @errFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be 11 to 13 digits.'**
  String get errFieldPhone;

  /// No description provided for @errFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errFieldEmail;

  /// No description provided for @errFieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be 8 to 128 characters.'**
  String get errFieldPassword;

  /// No description provided for @errFieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name (2 to 100 characters).'**
  String get errFieldFullName;

  /// No description provided for @errFieldDob.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid date of birth.'**
  String get errFieldDob;

  /// No description provided for @errFieldGender.
  ///
  /// In en, this message translates to:
  /// **'Choose a gender.'**
  String get errFieldGender;

  /// No description provided for @errFieldBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Choose a blood group.'**
  String get errFieldBloodGroup;

  /// No description provided for @errFieldPatientCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a patient ID like PT-000005.'**
  String get errFieldPatientCode;

  /// No description provided for @errFieldDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Enter the diagnosis.'**
  String get errFieldDiagnosis;

  /// No description provided for @errFieldPrescription.
  ///
  /// In en, this message translates to:
  /// **'Fill in medicine, dosage and frequency for every prescription.'**
  String get errFieldPrescription;

  /// No description provided for @errFileTooBig.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 5 MB.'**
  String get errFileTooBig;

  /// No description provided for @errFileType.
  ///
  /// In en, this message translates to:
  /// **'Only JPG, PNG and PDF files are allowed.'**
  String get errFileType;

  /// No description provided for @errInvalidForm.
  ///
  /// In en, this message translates to:
  /// **'Some of the details are not valid. Please check the form.'**
  String get errInvalidForm;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong (error {status}). Please try again.'**
  String errGeneric(String status);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
