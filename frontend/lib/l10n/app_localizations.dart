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

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @doctorName.
  ///
  /// In en, this message translates to:
  /// **'Dr. {name}'**
  String doctorName(String name);

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String dateRange(String from, String to);

  /// No description provided for @removeItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this {item}?'**
  String removeItemTitle(String item);

  /// No description provided for @archivedNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will no longer appear in the record. It is archived, not deleted, so it can be recovered if needed.'**
  String archivedNotDeleted(String title);

  /// No description provided for @removedItem.
  ///
  /// In en, this message translates to:
  /// **'Removed \"{title}\"'**
  String removedItem(String title);

  /// No description provided for @reportOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the report. If your browser blocked a pop-up, allow pop-ups for this site and try again.'**
  String get reportOpenFailed;

  /// No description provided for @removeReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this report?'**
  String get removeReportTitle;

  /// No description provided for @recordArchivedTitle.
  ///
  /// In en, this message translates to:
  /// **'This record is archived'**
  String get recordArchivedTitle;

  /// No description provided for @recordArchivedBody.
  ///
  /// In en, this message translates to:
  /// **'Only admins can see it, and nothing can be changed. Restore it from the Patients tab to make changes.'**
  String get recordArchivedBody;

  /// No description provided for @patientIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient ID: {code}'**
  String patientIdLabel(String code);

  /// No description provided for @activityHistory.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get activityHistory;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editDetails;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @dobWithAge.
  ///
  /// In en, this message translates to:
  /// **'{date} (age {age})'**
  String dobWithAge(String date, int age);

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @genderName.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, male{Male} female{Female} other{Other}}'**
  String genderName(String gender);

  /// No description provided for @bloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get bloodGroup;

  /// No description provided for @notKnown.
  ///
  /// In en, this message translates to:
  /// **'Not known'**
  String get notKnown;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @createdByOn.
  ///
  /// In en, this message translates to:
  /// **'Created by {name} on {when}'**
  String createdByOn(String name, String when);

  /// No description provided for @updatedByOn.
  ///
  /// In en, this message translates to:
  /// **'Last updated by {name} on {when}'**
  String updatedByOn(String name, String when);

  /// No description provided for @addedByOn.
  ///
  /// In en, this message translates to:
  /// **'Added by {name} on {when}'**
  String addedByOn(String name, String when);

  /// No description provided for @editedByOn.
  ///
  /// In en, this message translates to:
  /// **'Edited by {name} on {when}'**
  String editedByOn(String name, String when);

  /// No description provided for @unknownPerson.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get unknownPerson;

  /// No description provided for @secConditions.
  ///
  /// In en, this message translates to:
  /// **'Medical history'**
  String get secConditions;

  /// No description provided for @secAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get secAllergies;

  /// No description provided for @secMedications.
  ///
  /// In en, this message translates to:
  /// **'Current medications'**
  String get secMedications;

  /// No description provided for @itemCondition.
  ///
  /// In en, this message translates to:
  /// **'condition'**
  String get itemCondition;

  /// No description provided for @itemAllergy.
  ///
  /// In en, this message translates to:
  /// **'allergy'**
  String get itemAllergy;

  /// No description provided for @itemMedication.
  ///
  /// In en, this message translates to:
  /// **'medication'**
  String get itemMedication;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add {item}'**
  String addItem(String item);

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit {item}'**
  String editItem(String item);

  /// No description provided for @nothingAddedYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing added yet.'**
  String get nothingAddedYet;

  /// No description provided for @fieldLabel.
  ///
  /// In en, this message translates to:
  /// **'{key, select, condition_name{Condition} diagnosed_on{Diagnosed on} notes{Notes} allergen{Allergic to} reaction{Reaction} severity{Severity} name{Medicine} dosage{Dosage} frequency{How often} start_date{Started on} end_date{Ends on} other{Value}}'**
  String fieldLabel(String key);

  /// No description provided for @severityName.
  ///
  /// In en, this message translates to:
  /// **'{severity, select, mild{Mild} moderate{Moderate} severe{Severe} other{Unknown}}'**
  String severityName(String severity);

  /// No description provided for @enterField.
  ///
  /// In en, this message translates to:
  /// **'Enter the {field}'**
  String enterField(String field);

  /// No description provided for @chooseField.
  ///
  /// In en, this message translates to:
  /// **'Choose the {field}'**
  String chooseField(String field);

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @notBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Cannot be before the start date'**
  String get notBeforeStart;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @uploadReport.
  ///
  /// In en, this message translates to:
  /// **'Upload report'**
  String get uploadReport;

  /// No description provided for @noReportsYet.
  ///
  /// In en, this message translates to:
  /// **'No reports uploaded yet.'**
  String get noReportsYet;

  /// No description provided for @uploadedByOn.
  ///
  /// In en, this message translates to:
  /// **'Uploaded by {name} on {when}'**
  String uploadedByOn(String name, String when);

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcome;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Add your personal details so your doctor has your complete information before your visit.'**
  String get welcomeBody;

  /// No description provided for @createMyProfile.
  ///
  /// In en, this message translates to:
  /// **'Create my profile'**
  String get createMyProfile;

  /// No description provided for @thanksFeedback.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback'**
  String get thanksFeedback;

  /// No description provided for @duplicateWarning.
  ///
  /// In en, this message translates to:
  /// **'These existing patients look similar. If one of them is this person, go back and use their Patient ID instead of registering them again.'**
  String get duplicateWarning;

  /// No description provided for @matches.
  ///
  /// In en, this message translates to:
  /// **'Matches: {reasons}'**
  String matches(String reasons);

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @registerAnyway.
  ///
  /// In en, this message translates to:
  /// **'Register anyway'**
  String get registerAnyway;

  /// No description provided for @registerWalkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Register walk-in patient'**
  String get registerWalkInTitle;

  /// No description provided for @createYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Create your profile'**
  String get createYourProfile;

  /// No description provided for @walkInHelp.
  ///
  /// In en, this message translates to:
  /// **'For patients who do not use the app. They get a Patient ID but no login. Fields marked * are required.'**
  String get walkInHelp;

  /// No description provided for @profileHelp.
  ///
  /// In en, this message translates to:
  /// **'Fields marked * are required. Your doctor will see these details before your visit.'**
  String get profileHelp;

  /// No description provided for @enterDob.
  ///
  /// In en, this message translates to:
  /// **'Enter your date of birth'**
  String get enterDob;

  /// No description provided for @chooseGender.
  ///
  /// In en, this message translates to:
  /// **'Choose a gender'**
  String get chooseGender;

  /// No description provided for @chooseBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Choose a blood group'**
  String get chooseBloodGroup;

  /// No description provided for @bloodGroupHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose \"Not known\" if you are not sure'**
  String get bloodGroupHelp;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @registerPatient.
  ///
  /// In en, this message translates to:
  /// **'Register patient'**
  String get registerPatient;

  /// No description provided for @createProfile.
  ///
  /// In en, this message translates to:
  /// **'Create profile'**
  String get createProfile;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @fileOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open that file. Please try another.'**
  String get fileOpenFailed;

  /// No description provided for @chooseFileFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a file first.'**
  String get chooseFileFirst;

  /// No description provided for @uploadHelp.
  ///
  /// In en, this message translates to:
  /// **'Upload old reports, lab results or prescriptions so your doctor can see them. JPG, PNG or PDF, up to 5 MB.'**
  String get uploadHelp;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @fileTapToChange.
  ///
  /// In en, this message translates to:
  /// **'{name} ({size}) · tap to change'**
  String fileTapToChange(String name, String size);

  /// No description provided for @titleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleField;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Blood test, March 2025'**
  String get titleHint;

  /// No description provided for @enterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get enterTitle;

  /// No description provided for @uploadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Uploading… {percent}%'**
  String uploadingPercent(int percent);

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity: {name}'**
  String activityTitle(String name);

  /// No description provided for @noActivityYet.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get noActivityYet;

  /// No description provided for @deniedAccess.
  ///
  /// In en, this message translates to:
  /// **'was refused access to the record'**
  String get deniedAccess;

  /// No description provided for @actionText.
  ///
  /// In en, this message translates to:
  /// **'{action, select, create_profile{created the patient profile} register_walk_in{registered the patient at reception} update_profile{updated the profile} add_conditions{added a medical condition} edit_conditions{edited a medical condition} archive_conditions{removed a medical condition} add_allergies{added an allergy} edit_allergies{edited an allergy} archive_allergies{removed an allergy} add_medications{added a medication} edit_medications{edited a medication} archive_medications{removed a medication} add_visit{added a visit} book_appointment{booked an appointment} cancel_appointment{cancelled an appointment} rate_visit{rated a visit} assign_doctor{assigned the patient to a doctor} view_record{opened the record} view_visits{viewed the visit history} view_activity{viewed the activity history} view_report{opened a report} view_appointments{viewed the appointments} search_patients{searched for patients} password_reset{reset their password with an email code} create_staff{created a staff account} edit_staff{edited a staff account} deactivate_staff{deactivated a staff account} activate_staff{activated a staff account} set_staff_password{set a new password for a staff account} set_doctor_hours{changed a doctor\'s working hours} add_doctor_leave{added leave for a doctor} remove_doctor_leave{removed a doctor\'s leave} move_appointment{moved an appointment to another doctor} archive_patient{archived the whole record} restore_patient{restored the archived record} set_account_password{set a new password for the account} upload_report{uploaded a report} archive_report{removed a report} caregiver_link_request{asked for caregiver access} caregiver_link_approved{approved caregiver access} caregiver_link_rejected{rejected a caregiver request} caregiver_link_removed{removed caregiver access} change_email{changed the login email} change_phone{changed the login phone number} set_account_email{set a new login email for the account} edit_caregiver{edited a caregiver account} deactivate_caregiver{deactivated a caregiver account} activate_caregiver{activated a caregiver account} other{did something}}'**
  String actionText(String action);

  /// No description provided for @visits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

  /// No description provided for @visitsCount.
  ///
  /// In en, this message translates to:
  /// **'Visits ({count})'**
  String visitsCount(int count);

  /// No description provided for @addVisit.
  ///
  /// In en, this message translates to:
  /// **'Add visit'**
  String get addVisit;

  /// No description provided for @noVisitsYet.
  ///
  /// In en, this message translates to:
  /// **'No visits recorded yet.'**
  String get noVisitsYet;

  /// No description provided for @addCorrection.
  ///
  /// In en, this message translates to:
  /// **'Add correction'**
  String get addCorrection;

  /// No description provided for @editVisit.
  ///
  /// In en, this message translates to:
  /// **'Edit visit'**
  String get editVisit;

  /// No description provided for @doctorFilter.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctorFilter;

  /// No description provided for @allDoctors.
  ///
  /// In en, this message translates to:
  /// **'All doctors'**
  String get allDoctors;

  /// No description provided for @searchDoctorHint.
  ///
  /// In en, this message translates to:
  /// **'Type a doctor\'s name'**
  String get searchDoctorHint;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get noResultsFound;

  /// No description provided for @editedOn.
  ///
  /// In en, this message translates to:
  /// **'Edited on {when}'**
  String editedOn(String when);

  /// No description provided for @earlierVersions.
  ///
  /// In en, this message translates to:
  /// **'Earlier versions ({count})'**
  String earlierVersions(int count);

  /// No description provided for @versionFrom.
  ///
  /// In en, this message translates to:
  /// **'Version saved on {when}'**
  String versionFrom(String when);

  /// No description provided for @addVisitHint.
  ///
  /// In en, this message translates to:
  /// **'You can add a visit on the day of a booked appointment with you. To change a saved visit, use Edit visit.'**
  String get addVisitHint;

  /// No description provided for @doctorWithSpec.
  ///
  /// In en, this message translates to:
  /// **'Dr. {name} · {specialization}'**
  String doctorWithSpec(String name, String specialization);

  /// No description provided for @correctionOf.
  ///
  /// In en, this message translates to:
  /// **'Correction of the visit on {when}'**
  String correctionOf(String when);

  /// No description provided for @correctedOn.
  ///
  /// In en, this message translates to:
  /// **'Corrected on {when}: see the newer entry'**
  String correctedOn(String when);

  /// No description provided for @diagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get diagnosis;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @prescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get prescription;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @rateThisVisit.
  ///
  /// In en, this message translates to:
  /// **'Rate this visit'**
  String get rateThisVisit;

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String durationDays(int days);

  /// No description provided for @rate1.
  ///
  /// In en, this message translates to:
  /// **'Very poor'**
  String get rate1;

  /// No description provided for @rate2.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get rate2;

  /// No description provided for @rate3.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get rate3;

  /// No description provided for @rate4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rate4;

  /// No description provided for @rate5.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get rate5;

  /// No description provided for @starOfFive.
  ///
  /// In en, this message translates to:
  /// **'{star} of 5: {word}'**
  String starOfFive(int star, String word);

  /// No description provided for @tapAStar.
  ///
  /// In en, this message translates to:
  /// **'Tap a star'**
  String get tapAStar;

  /// No description provided for @commentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get commentOptional;

  /// No description provided for @ratingOnceNote.
  ///
  /// In en, this message translates to:
  /// **'A visit can be rated only once. Your doctor does not see your rating; the hospital uses it to improve its service.'**
  String get ratingOnceNote;

  /// No description provided for @submitRating.
  ///
  /// In en, this message translates to:
  /// **'Submit rating'**
  String get submitRating;

  /// No description provided for @starsOutOfFive.
  ///
  /// In en, this message translates to:
  /// **'{stars} out of 5 stars'**
  String starsOutOfFive(int stars);

  /// No description provided for @todayAt.
  ///
  /// In en, this message translates to:
  /// **'today at {time}'**
  String todayAt(String time);

  /// No description provided for @tomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'tomorrow at {time}'**
  String tomorrowAt(String time);

  /// No description provided for @reminderText.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {patient} has an appointment {when} with Dr. {doctor}.'**
  String reminderText(String patient, String when, String doctor);

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment reminder'**
  String get reminderTitle;

  /// No description provided for @reminderChannelInfo.
  ///
  /// In en, this message translates to:
  /// **'Reminders 24 hours and 2 hours before an appointment'**
  String get reminderChannelInfo;

  /// No description provided for @findDoctor.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor'**
  String get findDoctor;

  /// No description provided for @findDoctorHint.
  ///
  /// In en, this message translates to:
  /// **'Name or specialization'**
  String get findDoctorHint;

  /// No description provided for @noDoctorsFound.
  ///
  /// In en, this message translates to:
  /// **'No doctors found.'**
  String get noDoctorsFound;

  /// No description provided for @onLeaveToday.
  ///
  /// In en, this message translates to:
  /// **'On leave today'**
  String get onLeaveToday;

  /// No description provided for @createProfileFirst.
  ///
  /// In en, this message translates to:
  /// **'Create your profile on the Records page first, then you can book appointments.'**
  String get createProfileFirst;

  /// No description provided for @appointmentBookedSeeTab.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked. See it in the Appointments tab.'**
  String get appointmentBookedSeeTab;

  /// No description provided for @licenceNo.
  ///
  /// In en, this message translates to:
  /// **'Licence no. {number}'**
  String licenceNo(String number);

  /// No description provided for @weeklySchedule.
  ///
  /// In en, this message translates to:
  /// **'Weekly schedule'**
  String get weeklySchedule;

  /// No description provided for @notWorking.
  ///
  /// In en, this message translates to:
  /// **'Not working'**
  String get notWorking;

  /// No description provided for @onLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get onLeave;

  /// No description provided for @noWorkingDaysSet.
  ///
  /// In en, this message translates to:
  /// **'No working days set'**
  String get noWorkingDaysSet;

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book appointment'**
  String get bookAppointment;

  /// No description provided for @daysDoctorWorks.
  ///
  /// In en, this message translates to:
  /// **'Days {name} works'**
  String daysDoctorWorks(String name);

  /// No description provided for @noDoctorsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No doctors are available.'**
  String get noDoctorsAvailable;

  /// No description provided for @doctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctor;

  /// No description provided for @reasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reasonOptional;

  /// No description provided for @reasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Follow-up, fever for 3 days'**
  String get reasonHint;

  /// No description provided for @chooseDoctor.
  ///
  /// In en, this message translates to:
  /// **'Choose a doctor'**
  String get chooseDoctor;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get chooseTime;

  /// No description provided for @bookAt.
  ///
  /// In en, this message translates to:
  /// **'Book {day}, {time}'**
  String bookAt(String day, String time);

  /// No description provided for @noWorkingDaysAhead.
  ///
  /// In en, this message translates to:
  /// **'{name} has no working days in the next {days} days. Choose another doctor.'**
  String noWorkingDaysAhead(String name, int days);

  /// No description provided for @previousWorkingDay.
  ///
  /// In en, this message translates to:
  /// **'Previous working day'**
  String get previousWorkingDay;

  /// No description provided for @nextWorkingDay.
  ///
  /// In en, this message translates to:
  /// **'Next working day'**
  String get nextWorkingDay;

  /// No description provided for @notWorkingThisDay.
  ///
  /// In en, this message translates to:
  /// **'Not working this day'**
  String get notWorkingThisDay;

  /// No description provided for @workingHoursSlots.
  ///
  /// In en, this message translates to:
  /// **'Working {range} · {minutes} minutes per appointment'**
  String workingHoursSlots(String range, int minutes);

  /// No description provided for @onLeaveThisDay.
  ///
  /// In en, this message translates to:
  /// **'{name} is on leave this day.'**
  String onLeaveThisDay(String name);

  /// No description provided for @noFreeTimes.
  ///
  /// In en, this message translates to:
  /// **'No free times on this day. Try another day.'**
  String get noFreeTimes;

  /// No description provided for @appointmentBooked.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked'**
  String get appointmentBooked;

  /// No description provided for @cancelAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this appointment?'**
  String get cancelAppointmentTitle;

  /// No description provided for @cancelAppointmentBody.
  ///
  /// In en, this message translates to:
  /// **'{day} at {time} with Dr. {doctor}. The time becomes free for other patients.'**
  String cancelAppointmentBody(String day, String time, String doctor);

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @cancelAppointment.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment'**
  String get cancelAppointment;

  /// No description provided for @appointmentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Appointment cancelled'**
  String get appointmentCancelled;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @noUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments.'**
  String get noUpcoming;

  /// No description provided for @pastAndCancelled.
  ///
  /// In en, this message translates to:
  /// **'Past and cancelled'**
  String get pastAndCancelled;

  /// No description provided for @reasonLine.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String reasonLine(String reason);

  /// No description provided for @bookedBy.
  ///
  /// In en, this message translates to:
  /// **'Booked by {name}'**
  String bookedBy(String name);

  /// No description provided for @cancelShort.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelShort;

  /// No description provided for @statusBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get statusBooked;

  /// No description provided for @statusNotAttended.
  ///
  /// In en, this message translates to:
  /// **'Not attended'**
  String get statusNotAttended;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get statusNoShow;

  /// No description provided for @caregiverBookHelp.
  ///
  /// In en, this message translates to:
  /// **'Once a patient approves your link request (Patients tab), you can book their appointments here.'**
  String get caregiverBookHelp;

  /// No description provided for @removeCaregiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeCaregiverTitle(String name);

  /// No description provided for @rejectRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this request?'**
  String get rejectRequestTitle;

  /// No description provided for @removeCaregiverBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be able to see or update your records. They can send a new request later.'**
  String removeCaregiverBody(String name);

  /// No description provided for @rejectRequestBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will not get access to your records.'**
  String rejectRequestBody(String name);

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @caregiverApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} can now manage your records'**
  String caregiverApproved(String name);

  /// No description provided for @requestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get requestRejected;

  /// No description provided for @caregiverRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} no longer has access'**
  String caregiverRemoved(String name);

  /// No description provided for @letFamilyHelp.
  ///
  /// In en, this message translates to:
  /// **'Let a family member help you'**
  String get letFamilyHelp;

  /// No description provided for @caregiverExplain.
  ///
  /// In en, this message translates to:
  /// **'A caregiver can view and update your records for you. Give them your Patient ID (on your Records page). They send a request, and you decide here.'**
  String get caregiverExplain;

  /// No description provided for @requestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Requests waiting for you'**
  String get requestsWaiting;

  /// No description provided for @noNewRequests.
  ///
  /// In en, this message translates to:
  /// **'No new requests.'**
  String get noNewRequests;

  /// No description provided for @requestedOn.
  ///
  /// In en, this message translates to:
  /// **'Requested on {date}'**
  String requestedOn(String date);

  /// No description provided for @caregiversWithAccess.
  ///
  /// In en, this message translates to:
  /// **'Caregivers with access'**
  String get caregiversWithAccess;

  /// No description provided for @nobodyElse.
  ///
  /// In en, this message translates to:
  /// **'Nobody else can see your records.'**
  String get nobodyElse;

  /// No description provided for @approvedOn.
  ///
  /// In en, this message translates to:
  /// **'Approved on {date}'**
  String approvedOn(String date);

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The patient needs to approve it.'**
  String get requestSent;

  /// No description provided for @cancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get cancelRequestTitle;

  /// No description provided for @stopManagingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop managing this patient?'**
  String get stopManagingTitle;

  /// No description provided for @requestWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Your request to {code} will be withdrawn.'**
  String requestWithdrawn(String code);

  /// No description provided for @stopManagingBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer be able to see or update the records of {name}. You can send a new request later.'**
  String stopManagingBody(String name);

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @stopManaging.
  ///
  /// In en, this message translates to:
  /// **'Stop managing'**
  String get stopManaging;

  /// No description provided for @linkPatient.
  ///
  /// In en, this message translates to:
  /// **'Link a patient'**
  String get linkPatient;

  /// No description provided for @noPatientsYet.
  ///
  /// In en, this message translates to:
  /// **'No patients yet'**
  String get noPatientsYet;

  /// No description provided for @askForPatientId.
  ///
  /// In en, this message translates to:
  /// **'Ask your family member for their Patient ID (for example PT-000005), then tap \"Link a patient\".'**
  String get askForPatientId;

  /// No description provided for @linkApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get linkApproved;

  /// No description provided for @linkPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get linkPending;

  /// No description provided for @linkRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get linkRejected;

  /// No description provided for @linkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Access removed'**
  String get linkRemoved;

  /// No description provided for @openRecords.
  ///
  /// In en, this message translates to:
  /// **'Open records'**
  String get openRecords;

  /// No description provided for @patientIdField.
  ///
  /// In en, this message translates to:
  /// **'Patient ID'**
  String get patientIdField;

  /// No description provided for @relationshipOptional.
  ///
  /// In en, this message translates to:
  /// **'Your relationship (optional)'**
  String get relationshipOptional;

  /// No description provided for @relationshipHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Son, Daughter, Nurse'**
  String get relationshipHint;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @srvAppointmentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Appointment not found'**
  String get srvAppointmentNotFound;

  /// No description provided for @srvDoctorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Doctor not found'**
  String get srvDoctorNotFound;

  /// No description provided for @srvEnterReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title for the report'**
  String get srvEnterReportTitle;

  /// No description provided for @srvEntryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Entry not found'**
  String get srvEntryNotFound;

  /// No description provided for @srvLinkNotFound.
  ///
  /// In en, this message translates to:
  /// **'Link not found'**
  String get srvLinkNotFound;

  /// No description provided for @srvNoPatientWithId.
  ///
  /// In en, this message translates to:
  /// **'No patient found with this ID'**
  String get srvNoPatientWithId;

  /// No description provided for @srvOnlyUpcomingCancel.
  ///
  /// In en, this message translates to:
  /// **'Only upcoming booked appointments can be cancelled'**
  String get srvOnlyUpcomingCancel;

  /// No description provided for @srvPatientNotFound.
  ///
  /// In en, this message translates to:
  /// **'Patient not found'**
  String get srvPatientNotFound;

  /// No description provided for @srvReportNotFound.
  ///
  /// In en, this message translates to:
  /// **'Report not found'**
  String get srvReportNotFound;

  /// No description provided for @srvSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'Sorry, this slot was just booked by someone else. Choose another.'**
  String get srvSlotTaken;

  /// No description provided for @srvFileEmpty.
  ///
  /// In en, this message translates to:
  /// **'The file is empty'**
  String get srvFileEmpty;

  /// No description provided for @srvPatientBusy.
  ///
  /// In en, this message translates to:
  /// **'The patient already has an appointment at this time'**
  String get srvPatientBusy;

  /// No description provided for @srvNoBookingToday.
  ///
  /// In en, this message translates to:
  /// **'There is no booked appointment today to add a visit for'**
  String get srvNoBookingToday;

  /// No description provided for @srvOnlyAuthorEdits.
  ///
  /// In en, this message translates to:
  /// **'Only the doctor who wrote this visit can edit it'**
  String get srvOnlyAuthorEdits;

  /// No description provided for @srvAlreadyEdited.
  ///
  /// In en, this message translates to:
  /// **'This visit was already edited. Reload and edit the latest version'**
  String get srvAlreadyEdited;

  /// No description provided for @srvSameDayDoctor.
  ///
  /// In en, this message translates to:
  /// **'The patient already has an appointment with this doctor on this day'**
  String get srvSameDayDoctor;

  /// No description provided for @srvRateOriginal.
  ///
  /// In en, this message translates to:
  /// **'This entry is a correction. Rate the original visit instead.'**
  String get srvRateOriginal;

  /// No description provided for @srvNotBookable.
  ///
  /// In en, this message translates to:
  /// **'This is not a bookable time slot'**
  String get srvNotBookable;

  /// No description provided for @srvLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid or has expired'**
  String get srvLinkInvalid;

  /// No description provided for @srvLinkChanged.
  ///
  /// In en, this message translates to:
  /// **'This link was changed meanwhile. Please reload.'**
  String get srvLinkChanged;

  /// No description provided for @srvPatientNoApp.
  ///
  /// In en, this message translates to:
  /// **'This patient does not use the app, so they cannot approve requests'**
  String get srvPatientNoApp;

  /// No description provided for @srvRecordArchived.
  ///
  /// In en, this message translates to:
  /// **'This record is archived. Restore it to make changes.'**
  String get srvRecordArchived;

  /// No description provided for @srvVisitNotFound.
  ///
  /// In en, this message translates to:
  /// **'Visit not found'**
  String get srvVisitNotFound;

  /// No description provided for @srvLinkExists.
  ///
  /// In en, this message translates to:
  /// **'You already have a pending or approved link with this patient'**
  String get srvLinkExists;

  /// No description provided for @srvNoAccessPatient.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this patient'**
  String get srvNoAccessPatient;

  /// No description provided for @srvAlreadyRated.
  ///
  /// In en, this message translates to:
  /// **'You have already rated this visit'**
  String get srvAlreadyRated;

  /// No description provided for @srvNoProfileYet.
  ///
  /// In en, this message translates to:
  /// **'You have not created your patient profile yet'**
  String get srvNoProfileYet;

  /// No description provided for @srvProfileExists.
  ///
  /// In en, this message translates to:
  /// **'Your profile already exists'**
  String get srvProfileExists;

  /// No description provided for @srvChooseDayAhead.
  ///
  /// In en, this message translates to:
  /// **'Choose a day between today and {days} days ahead'**
  String srvChooseDayAhead(int days);

  /// No description provided for @staffCreated.
  ///
  /// In en, this message translates to:
  /// **'{role} account created for {name}'**
  String staffCreated(String role, String name);

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// No description provided for @deactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {name}?'**
  String deactivateTitle(String name);

  /// No description provided for @activateTitle.
  ///
  /// In en, this message translates to:
  /// **'Activate {name}?'**
  String activateTitle(String name);

  /// No description provided for @deactivateBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be logged out and cannot log in. Nothing they entered is deleted, and you can activate the account again later.'**
  String deactivateBody(String name);

  /// No description provided for @deactivateDoctorAppointments.
  ///
  /// In en, this message translates to:
  /// **'This doctor has {count, plural, =1{1 upcoming appointment} other{{count} upcoming appointments}}. They will appear under Appointments, where you can cancel them or move them to another doctor.'**
  String deactivateDoctorAppointments(int count);

  /// No description provided for @activateBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to log in again.'**
  String activateBody(String name);

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @isDeactivated.
  ///
  /// In en, this message translates to:
  /// **'{name} is deactivated'**
  String isDeactivated(String name);

  /// No description provided for @isActiveAgain.
  ///
  /// In en, this message translates to:
  /// **'{name} is active again'**
  String isActiveAgain(String name);

  /// No description provided for @hoursSaved.
  ///
  /// In en, this message translates to:
  /// **'Working hours saved for {name}. Any bookings outside them appear under Appointments.'**
  String hoursSaved(String name);

  /// No description provided for @staffPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'New password set for {name}. Give it to them in person.'**
  String staffPasswordSet(String name);

  /// No description provided for @addStaff.
  ///
  /// In en, this message translates to:
  /// **'Add staff'**
  String get addStaff;

  /// No description provided for @searchStaff.
  ///
  /// In en, this message translates to:
  /// **'Search staff'**
  String get searchStaff;

  /// No description provided for @searchStaffHint.
  ///
  /// In en, this message translates to:
  /// **'Name, email or phone'**
  String get searchStaffHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @staffDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get staffDoctors;

  /// No description provided for @staffReceptionists.
  ///
  /// In en, this message translates to:
  /// **'Receptionists'**
  String get staffReceptionists;

  /// No description provided for @noStaffFound.
  ///
  /// In en, this message translates to:
  /// **'No staff accounts found.'**
  String get noStaffFound;

  /// No description provided for @upcomingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} upcoming'**
  String upcomingCount(int count);

  /// No description provided for @deactivatedTag.
  ///
  /// In en, this message translates to:
  /// **'DEACTIVATED'**
  String get deactivatedTag;

  /// No description provided for @workingHours.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get workingHours;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get setNewPassword;

  /// No description provided for @addStaffAccount.
  ///
  /// In en, this message translates to:
  /// **'Add staff account'**
  String get addStaffAccount;

  /// No description provided for @enterEmailOrPhoneStaff.
  ///
  /// In en, this message translates to:
  /// **'Enter an email or a phone number'**
  String get enterEmailOrPhoneStaff;

  /// No description provided for @specialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get specialization;

  /// No description provided for @specializationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. General physician, Cardiology'**
  String get specializationHint;

  /// No description provided for @enterSpecialization.
  ///
  /// In en, this message translates to:
  /// **'Enter the specialization'**
  String get enterSpecialization;

  /// No description provided for @licenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Licence number (PMDC)'**
  String get licenceNumber;

  /// No description provided for @enterLicence.
  ///
  /// In en, this message translates to:
  /// **'Enter the licence number'**
  String get enterLicence;

  /// No description provided for @firstPassword.
  ///
  /// In en, this message translates to:
  /// **'First password'**
  String get firstPassword;

  /// No description provided for @firstPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Give this to the person. At least 8 characters.'**
  String get firstPasswordHelp;

  /// No description provided for @newPasswordFor.
  ///
  /// In en, this message translates to:
  /// **'New password for {name}'**
  String newPasswordFor(String name);

  /// No description provided for @newPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters. Also unlocks the account.'**
  String get newPasswordHelp;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get setPassword;

  /// No description provided for @startsAt.
  ///
  /// In en, this message translates to:
  /// **'{day}: starts at'**
  String startsAt(String day);

  /// No description provided for @endsAt.
  ///
  /// In en, this message translates to:
  /// **'{day}: ends at'**
  String endsAt(String day);

  /// No description provided for @endAfterStart.
  ///
  /// In en, this message translates to:
  /// **'{day}: the end time must be after the start time.'**
  String endAfterStart(String day);

  /// No description provided for @workingHoursFor.
  ///
  /// In en, this message translates to:
  /// **'Working hours: {name}'**
  String workingHoursFor(String name);

  /// No description provided for @workingHoursHelp.
  ///
  /// In en, this message translates to:
  /// **'Patients can book 30-minute appointments inside these hours. Bookings already made are not changed; any outside the new hours appear under Appointments.'**
  String get workingHoursHelp;

  /// No description provided for @saveWorkingHours.
  ///
  /// In en, this message translates to:
  /// **'Save working hours'**
  String get saveWorkingHours;

  /// No description provided for @daysAway.
  ///
  /// In en, this message translates to:
  /// **'Days {name} is away'**
  String daysAway(String name);

  /// No description provided for @leaveAdded.
  ///
  /// In en, this message translates to:
  /// **'Leave added. Check Appointments for bookings on these days.'**
  String get leaveAdded;

  /// No description provided for @removeLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this leave?'**
  String get removeLeaveTitle;

  /// No description provided for @removeLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'{name} can be booked again on {dates}.'**
  String removeLeaveBody(String name, String dates);

  /// No description provided for @leaveRemoved.
  ///
  /// In en, this message translates to:
  /// **'Leave removed'**
  String get leaveRemoved;

  /// No description provided for @leaveFor.
  ///
  /// In en, this message translates to:
  /// **'Leave: {name}'**
  String leaveFor(String name);

  /// No description provided for @addLeave.
  ///
  /// In en, this message translates to:
  /// **'Add leave'**
  String get addLeave;

  /// No description provided for @noLeavePlanned.
  ///
  /// In en, this message translates to:
  /// **'No leave planned.'**
  String get noLeavePlanned;

  /// No description provided for @leaveReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sick, conference'**
  String get leaveReasonHint;

  /// No description provided for @leaveReasonHelp.
  ///
  /// In en, this message translates to:
  /// **'Only admins see the reason.'**
  String get leaveReasonHelp;

  /// No description provided for @adminPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'New password set for {name}. Give it to them only after checking who they are.'**
  String adminPasswordSet(String name);

  /// No description provided for @archiveRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}\'s record?'**
  String archiveRecordTitle(String name);

  /// No description provided for @archiveNothingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Nothing is deleted. The record is hidden from everyone except admins and can no longer be changed.'**
  String get archiveNothingDeleted;

  /// No description provided for @archiveNoLogin.
  ///
  /// In en, this message translates to:
  /// **'The patient will not be able to log in.'**
  String get archiveNoLogin;

  /// No description provided for @archiveCancelsAppointments.
  ///
  /// In en, this message translates to:
  /// **'Their {count, plural, =1{1 upcoming appointment} other{{count} upcoming appointments}} will be cancelled.'**
  String archiveCancelsAppointments(int count);

  /// No description provided for @archiveCanRestore.
  ///
  /// In en, this message translates to:
  /// **'You can restore the record later.'**
  String get archiveCanRestore;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @recordArchived.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s record was archived.'**
  String recordArchived(String name);

  /// No description provided for @recordArchivedCancelled.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s record was archived and {count, plural, =1{1 appointment was} other{{count} appointments were}} cancelled.'**
  String recordArchivedCancelled(String name, int count);

  /// No description provided for @recordRestored.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s record was restored. Cancelled appointments stay cancelled.'**
  String recordRestored(String name);

  /// No description provided for @recordRestoredLogin.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s record was restored and they can log in again. Cancelled appointments stay cancelled.'**
  String recordRestoredLogin(String name);

  /// No description provided for @searchCaregivers.
  ///
  /// In en, this message translates to:
  /// **'Search caregivers'**
  String get searchCaregivers;

  /// No description provided for @searchPatients.
  ///
  /// In en, this message translates to:
  /// **'Search patients'**
  String get searchPatients;

  /// No description provided for @searchPatientsHintAdmin.
  ///
  /// In en, this message translates to:
  /// **'Patient ID, name, phone or email'**
  String get searchPatientsHintAdmin;

  /// No description provided for @viewArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get viewArchived;

  /// No description provided for @noPatientsFound.
  ///
  /// In en, this message translates to:
  /// **'No patients found.'**
  String get noPatientsFound;

  /// No description provided for @noArchivedRecords.
  ///
  /// In en, this message translates to:
  /// **'No archived records.'**
  String get noArchivedRecords;

  /// No description provided for @noCaregiverAccounts.
  ///
  /// In en, this message translates to:
  /// **'No caregiver accounts found.'**
  String get noCaregiverAccounts;

  /// No description provided for @walkInNoApp.
  ///
  /// In en, this message translates to:
  /// **'Walk-in, no app account'**
  String get walkInNoApp;

  /// No description provided for @archivedTag.
  ///
  /// In en, this message translates to:
  /// **'ARCHIVED'**
  String get archivedTag;

  /// No description provided for @openRecord.
  ///
  /// In en, this message translates to:
  /// **'Open record'**
  String get openRecord;

  /// No description provided for @restoreRecord.
  ///
  /// In en, this message translates to:
  /// **'Restore record'**
  String get restoreRecord;

  /// No description provided for @archiveRecord.
  ///
  /// In en, this message translates to:
  /// **'Archive record'**
  String get archiveRecord;

  /// No description provided for @caregiverOf.
  ///
  /// In en, this message translates to:
  /// **'Caregiver of {count, plural, =1{1 patient} other{{count} patients}}'**
  String caregiverOf(int count);

  /// No description provided for @adminCancelBody.
  ///
  /// In en, this message translates to:
  /// **'{patient} ({code}) with Dr. {doctor}, {when}. The time becomes free, and the patient is told by email and can book again.'**
  String adminCancelBody(
    String patient,
    String code,
    String doctor,
    String when,
  );

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to Dr. {name}. The patient will be reminded with the new doctor.'**
  String movedTo(String name);

  /// No description provided for @needAttention.
  ///
  /// In en, this message translates to:
  /// **'Appointments that need attention'**
  String get needAttention;

  /// No description provided for @needAttentionHelp.
  ///
  /// In en, this message translates to:
  /// **'Upcoming bookings whose doctor is on leave, deactivated or no longer works at that time.'**
  String get needAttentionHelp;

  /// No description provided for @nothingToDo.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do: every booking can go ahead.'**
  String get nothingToDo;

  /// No description provided for @patientWithDoctor.
  ///
  /// In en, this message translates to:
  /// **'{patient} ({code}) with Dr. {doctor}'**
  String patientWithDoctor(String patient, String code, String doctor);

  /// No description provided for @moveToAnotherDoctor.
  ///
  /// In en, this message translates to:
  /// **'Move to another doctor'**
  String get moveToAnotherDoctor;

  /// No description provided for @moveDialogIntro.
  ///
  /// In en, this message translates to:
  /// **'{patient}, {day} at {time}. Same time, new doctor.'**
  String moveDialogIntro(String patient, String day, String time);

  /// No description provided for @noOtherDoctorFree.
  ///
  /// In en, this message translates to:
  /// **'No other doctor is free at that time. Cancel the appointment instead, so the patient can book another time.'**
  String get noOtherDoctorFree;

  /// No description provided for @sameAsBefore.
  ///
  /// In en, this message translates to:
  /// **'{specialization} (same as before)'**
  String sameAsBefore(String specialization);

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @avgPerDoctor.
  ///
  /// In en, this message translates to:
  /// **'Average rating per doctor'**
  String get avgPerDoctor;

  /// No description provided for @noDoctorsYet.
  ///
  /// In en, this message translates to:
  /// **'No doctors yet.'**
  String get noDoctorsYet;

  /// No description provided for @allRatings.
  ///
  /// In en, this message translates to:
  /// **'All ratings'**
  String get allRatings;

  /// No description provided for @ratingsFor.
  ///
  /// In en, this message translates to:
  /// **'Ratings for Dr. {name}'**
  String ratingsFor(String name);

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet.'**
  String get noRatingsYet;

  /// No description provided for @noRatings.
  ///
  /// In en, this message translates to:
  /// **'No ratings'**
  String get noRatings;

  /// No description provided for @ratingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rating} other{{count} ratings}}'**
  String ratingsCount(int count);

  /// No description provided for @feedbackVisitLine.
  ///
  /// In en, this message translates to:
  /// **'{patient} ({code}) · visit on {date} with Dr. {doctor}'**
  String feedbackVisitLine(
    String patient,
    String code,
    String date,
    String doctor,
  );

  /// No description provided for @srvDoctorDeactivated.
  ///
  /// In en, this message translates to:
  /// **'The doctor\'s account is deactivated'**
  String get srvDoctorDeactivated;

  /// No description provided for @srvDoctorOnLeave.
  ///
  /// In en, this message translates to:
  /// **'The doctor is on leave that day'**
  String get srvDoctorOnLeave;

  /// No description provided for @srvOutsideHours.
  ///
  /// In en, this message translates to:
  /// **'Outside the doctor\'s working hours'**
  String get srvOutsideHours;

  /// No description provided for @srvStaffNotFound.
  ///
  /// In en, this message translates to:
  /// **'Staff account not found'**
  String get srvStaffNotFound;

  /// No description provided for @srvAlreadyArchived.
  ///
  /// In en, this message translates to:
  /// **'This record is already archived'**
  String get srvAlreadyArchived;

  /// No description provided for @srvNotArchived.
  ///
  /// In en, this message translates to:
  /// **'This record is not archived'**
  String get srvNotArchived;

  /// No description provided for @srvDoctorNotWorking.
  ///
  /// In en, this message translates to:
  /// **'This doctor does not work at that time'**
  String get srvDoctorNotWorking;

  /// No description provided for @srvDoctorBusy.
  ///
  /// In en, this message translates to:
  /// **'This doctor already has an appointment at that time'**
  String get srvDoctorBusy;

  /// No description provided for @srvAlreadyDoctor.
  ///
  /// In en, this message translates to:
  /// **'This is already the doctor'**
  String get srvAlreadyDoctor;

  /// No description provided for @srvNoUpcomingBooking.
  ///
  /// In en, this message translates to:
  /// **'No upcoming booked appointment with this id'**
  String get srvNoUpcomingBooking;

  /// No description provided for @srvLeaveNotFound.
  ///
  /// In en, this message translates to:
  /// **'Leave not found'**
  String get srvLeaveNotFound;

  /// No description provided for @srvLeaveOver.
  ///
  /// In en, this message translates to:
  /// **'This leave is already over'**
  String get srvLeaveOver;

  /// No description provided for @srvLicenceTaken.
  ///
  /// In en, this message translates to:
  /// **'Another doctor already has this licence number'**
  String get srvLicenceTaken;

  /// No description provided for @srvDoctorNeedsDetails.
  ///
  /// In en, this message translates to:
  /// **'A doctor needs a specialization and a licence number'**
  String get srvDoctorNeedsDetails;

  /// No description provided for @srvCompleteDoctorFirst.
  ///
  /// In en, this message translates to:
  /// **'Complete this doctor\'s specialization and licence first (Edit).'**
  String get srvCompleteDoctorFirst;

  /// No description provided for @srvDayOnce.
  ///
  /// In en, this message translates to:
  /// **'Each day can appear only once'**
  String get srvDayOnce;

  /// No description provided for @srvAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Patient or caregiver account not found'**
  String get srvAccountNotFound;

  /// No description provided for @srvOnlyOwnWalkIns.
  ///
  /// In en, this message translates to:
  /// **'You can only edit walk-in patients you registered'**
  String get srvOnlyOwnWalkIns;

  /// No description provided for @srvDoctorProfileIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Your doctor profile is incomplete. Ask an admin to finish it.'**
  String get srvDoctorProfileIncomplete;

  /// No description provided for @srvCorrectedVisitMissing.
  ///
  /// In en, this message translates to:
  /// **'The visit to correct was not found for this patient'**
  String get srvCorrectedVisitMissing;

  /// No description provided for @srvConditionsNotPatients.
  ///
  /// In en, this message translates to:
  /// **'Some linked conditions do not belong to this patient'**
  String get srvConditionsNotPatients;

  /// No description provided for @srvMayBeRegistered.
  ///
  /// In en, this message translates to:
  /// **'This patient may already be registered'**
  String get srvMayBeRegistered;

  /// No description provided for @srvMedicineMatchesAllergy.
  ///
  /// In en, this message translates to:
  /// **'A prescribed medicine matches a recorded allergy'**
  String get srvMedicineMatchesAllergy;

  /// No description provided for @logUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get logUser;

  /// No description provided for @logUserHint.
  ///
  /// In en, this message translates to:
  /// **'Name or email'**
  String get logUserHint;

  /// No description provided for @logPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get logPatient;

  /// No description provided for @logPatientHint.
  ///
  /// In en, this message translates to:
  /// **'Patient ID or name'**
  String get logPatientHint;

  /// No description provided for @onlyRefused.
  ///
  /// In en, this message translates to:
  /// **'Only refused attempts'**
  String get onlyRefused;

  /// No description provided for @userChip.
  ///
  /// In en, this message translates to:
  /// **'User: {label}'**
  String userChip(String label);

  /// No description provided for @patientChip.
  ///
  /// In en, this message translates to:
  /// **'Patient: {label}'**
  String patientChip(String label);

  /// No description provided for @noLogMatch.
  ///
  /// In en, this message translates to:
  /// **'No log entries match.'**
  String get noLogMatch;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @endOfLog.
  ///
  /// In en, this message translates to:
  /// **'End of the log'**
  String get endOfLog;

  /// No description provided for @logWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get logWhen;

  /// No description provided for @logWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get logWho;

  /// No description provided for @logWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get logWhat;

  /// No description provided for @logDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get logDetails;

  /// No description provided for @logIp.
  ///
  /// In en, this message translates to:
  /// **'IP address'**
  String get logIp;

  /// No description provided for @logCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get logCode;

  /// No description provided for @onlyThisUser.
  ///
  /// In en, this message translates to:
  /// **'Only this user'**
  String get onlyThisUser;

  /// No description provided for @onlyThisPatient.
  ///
  /// In en, this message translates to:
  /// **'Only this patient'**
  String get onlyThisPatient;

  /// No description provided for @savedChangesFor.
  ///
  /// In en, this message translates to:
  /// **'Saved changes for {name}'**
  String savedChangesFor(String name);

  /// No description provided for @appointmentsFor.
  ///
  /// In en, this message translates to:
  /// **'Appointments: {name}'**
  String appointmentsFor(String name);

  /// No description provided for @patientRegistered.
  ///
  /// In en, this message translates to:
  /// **'Patient registered'**
  String get patientRegistered;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @patientIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Patient ID copied'**
  String get patientIdCopied;

  /// No description provided for @giveIdToPatient.
  ///
  /// In en, this message translates to:
  /// **'Give this ID to the patient for future visits.'**
  String get giveIdToPatient;

  /// No description provided for @dobLine.
  ///
  /// In en, this message translates to:
  /// **'Date of birth: {date} ({info})'**
  String dobLine(String date, String info);

  /// No description provided for @emailLine.
  ///
  /// In en, this message translates to:
  /// **'Email: {email}'**
  String emailLine(String email);

  /// No description provided for @addressLine.
  ///
  /// In en, this message translates to:
  /// **'Address: {address}'**
  String addressLine(String address);

  /// No description provided for @usesApp.
  ///
  /// In en, this message translates to:
  /// **'Uses the app'**
  String get usesApp;

  /// No description provided for @walkInPatientNoApp.
  ///
  /// In en, this message translates to:
  /// **'Walk-in patient (no app account)'**
  String get walkInPatientNoApp;

  /// No description provided for @registeredByOn.
  ///
  /// In en, this message translates to:
  /// **'Registered by {name} on {when}'**
  String registeredByOn(String name, String when);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @registerWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Register walk-in'**
  String get registerWalkIn;

  /// No description provided for @findPatientToBook.
  ///
  /// In en, this message translates to:
  /// **'Find the patient to book for'**
  String get findPatientToBook;

  /// No description provided for @searchPatientHintPhone.
  ///
  /// In en, this message translates to:
  /// **'Patient ID, name or phone number'**
  String get searchPatientHintPhone;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @noPatientsRegistered.
  ///
  /// In en, this message translates to:
  /// **'No patients registered yet.'**
  String get noPatientsRegistered;

  /// No description provided for @noPatientFoundWalkIn.
  ///
  /// In en, this message translates to:
  /// **'No patient found. Check the spelling, or register them as a walk-in.'**
  String get noPatientFoundWalkIn;

  /// No description provided for @recentlyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Recently registered'**
  String get recentlyRegistered;

  /// No description provided for @foundCount.
  ///
  /// In en, this message translates to:
  /// **'{count} found'**
  String foundCount(int count);

  /// No description provided for @walkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get walkIn;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @noAppointmentsDay.
  ///
  /// In en, this message translates to:
  /// **'No appointments on this day.'**
  String get noAppointmentsDay;

  /// No description provided for @searchMyPatients.
  ///
  /// In en, this message translates to:
  /// **'Search my patients'**
  String get searchMyPatients;

  /// No description provided for @noPatientsDoctor.
  ///
  /// In en, this message translates to:
  /// **'No patients yet. A patient appears here once they book an appointment with you.'**
  String get noPatientsDoctor;

  /// No description provided for @noPatientMatch.
  ///
  /// In en, this message translates to:
  /// **'None of your patients match this search.'**
  String get noPatientMatch;

  /// No description provided for @allergyWarning.
  ///
  /// In en, this message translates to:
  /// **'Allergy warning'**
  String get allergyWarning;

  /// No description provided for @matchesAllergy.
  ///
  /// In en, this message translates to:
  /// **'{medicine} matches allergy \"{allergen}\"'**
  String matchesAllergy(String medicine, String allergen);

  /// No description provided for @severityLine.
  ///
  /// In en, this message translates to:
  /// **'Severity: {severity}'**
  String severityLine(String severity);

  /// No description provided for @reactionLine.
  ///
  /// In en, this message translates to:
  /// **'Reaction: {reaction}'**
  String reactionLine(String reaction);

  /// No description provided for @allergyWarningHelp.
  ///
  /// In en, this message translates to:
  /// **'Go back to change the prescription, or save anyway if you are sure. Saving anyway is recorded in the activity history.'**
  String get allergyWarningHelp;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @visitField.
  ///
  /// In en, this message translates to:
  /// **'{key, select, medicine{medicine name} dosage{dosage} frequency{frequency} diagnosis{diagnosis} other{value}}'**
  String visitField(String key);

  /// No description provided for @medicineNumber.
  ///
  /// In en, this message translates to:
  /// **'Medicine {number}'**
  String medicineNumber(int number);

  /// No description provided for @removeMedicine.
  ///
  /// In en, this message translates to:
  /// **'Remove medicine'**
  String get removeMedicine;

  /// No description provided for @howOftenHint.
  ///
  /// In en, this message translates to:
  /// **'Twice a day'**
  String get howOftenHint;

  /// No description provided for @daysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get daysLabel;

  /// No description provided for @daysRange.
  ///
  /// In en, this message translates to:
  /// **'1 to 3650'**
  String get daysRange;

  /// No description provided for @instructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructionsLabel;

  /// No description provided for @instructionsHint.
  ///
  /// In en, this message translates to:
  /// **'After meals'**
  String get instructionsHint;

  /// No description provided for @newVisit.
  ///
  /// In en, this message translates to:
  /// **'New visit'**
  String get newVisit;

  /// No description provided for @correctVisit.
  ///
  /// In en, this message translates to:
  /// **'Correct visit'**
  String get correctVisit;

  /// No description provided for @noRecordedAllergies.
  ///
  /// In en, this message translates to:
  /// **'No recorded allergies'**
  String get noRecordedAllergies;

  /// No description provided for @correctingVisitOn.
  ///
  /// In en, this message translates to:
  /// **'Correcting the visit on {when}'**
  String correctingVisitOn(String when);

  /// No description provided for @correctingHelp.
  ///
  /// In en, this message translates to:
  /// **'The original visit is kept as it is. This new entry is saved next to it and marked as its correction.'**
  String get correctingHelp;

  /// No description provided for @relatedConditions.
  ///
  /// In en, this message translates to:
  /// **'Related conditions'**
  String get relatedConditions;

  /// No description provided for @noLongTermConditions.
  ///
  /// In en, this message translates to:
  /// **'The patient has no recorded long-term conditions.'**
  String get noLongTermConditions;

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get addMedicine;

  /// No description provided for @saveVisit.
  ///
  /// In en, this message translates to:
  /// **'Save visit'**
  String get saveVisit;

  /// No description provided for @visitsPermanent.
  ///
  /// In en, this message translates to:
  /// **'Saved visits cannot be edited or deleted. Mistakes are fixed by adding a correction.'**
  String get visitsPermanent;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @patientIdCaption.
  ///
  /// In en, this message translates to:
  /// **'PATIENT ID'**
  String get patientIdCaption;

  /// No description provided for @nextAppointmentCaption.
  ///
  /// In en, this message translates to:
  /// **'NEXT APPOINTMENT'**
  String get nextAppointmentCaption;

  /// No description provided for @healthSummary.
  ///
  /// In en, this message translates to:
  /// **'Health summary'**
  String get healthSummary;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @statConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get statConditions;

  /// No description provided for @statAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get statAllergies;

  /// No description provided for @statMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get statMedicines;

  /// No description provided for @allergicTo.
  ///
  /// In en, this message translates to:
  /// **'Allergic to: {list}'**
  String allergicTo(String list);

  /// No description provided for @noKnownAllergies.
  ///
  /// In en, this message translates to:
  /// **'No known allergies'**
  String get noKnownAllergies;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}. Enter it below. The code is valid for 10 minutes.'**
  String verifyEmailSubtitle(String email);

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds} s'**
  String resendCodeIn(int seconds);

  /// No description provided for @emailVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get emailVerifiedTitle;

  /// No description provided for @srvVerifyEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email first. Enter the code we sent to it.'**
  String get srvVerifyEmailFirst;

  /// No description provided for @srvEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email is verified. You can log in now.'**
  String get srvEmailVerified;

  /// No description provided for @srvVerifyCodeResent.
  ///
  /// In en, this message translates to:
  /// **'If this email is waiting for verification, we have sent a new 6-digit code to it. It is valid for 10 minutes.'**
  String get srvVerifyCodeResent;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get tabNeedsAttention;

  /// No description provided for @todaysAppointments.
  ///
  /// In en, this message translates to:
  /// **'Today\'s appointments'**
  String get todaysAppointments;

  /// No description provided for @todaysAppointmentsHelp.
  ///
  /// In en, this message translates to:
  /// **'Every appointment for today, in time order. Booked ones that are still to come can be cancelled.'**
  String get todaysAppointmentsHelp;

  /// No description provided for @noAppointmentsToday.
  ///
  /// In en, this message translates to:
  /// **'No appointments today.'**
  String get noAppointmentsToday;

  /// No description provided for @caregiverAccess.
  ///
  /// In en, this message translates to:
  /// **'Patients and access'**
  String get caregiverAccess;

  /// No description provided for @caregiverAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s patients'**
  String caregiverAccessTitle(String name);

  /// No description provided for @noCaregiverLinks.
  ///
  /// In en, this message translates to:
  /// **'This caregiver manages no patients and has no waiting requests.'**
  String get noCaregiverLinks;

  /// No description provided for @removeAccess.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get removeAccess;

  /// No description provided for @removeAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove caregiver access?'**
  String get removeAccessTitle;

  /// No description provided for @removeAccessBody.
  ///
  /// In en, this message translates to:
  /// **'{caregiver} will no longer be able to open the record of {patient} ({code}). Nothing is deleted, and the caregiver can send a new request later.'**
  String removeAccessBody(String caregiver, String patient, String code);

  /// No description provided for @accessRemoved.
  ///
  /// In en, this message translates to:
  /// **'Caregiver access removed'**
  String get accessRemoved;

  /// No description provided for @srvNoCaregiverLink.
  ///
  /// In en, this message translates to:
  /// **'This caregiver link is no longer active. Please reload.'**
  String get srvNoCaregiverLink;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @changeLoginEmail.
  ///
  /// In en, this message translates to:
  /// **'Change login email'**
  String get changeLoginEmail;

  /// No description provided for @changeLoginEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your new email and your current password. We will send a 6-digit code to the new email; your login changes only after you enter it.'**
  String get changeLoginEmailHelp;

  /// No description provided for @newEmail.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get newEmail;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @loginEmailChanged.
  ///
  /// In en, this message translates to:
  /// **'Your login email is now {email}'**
  String loginEmailChanged(String email);

  /// No description provided for @changeLoginPhone.
  ///
  /// In en, this message translates to:
  /// **'Change login phone'**
  String get changeLoginPhone;

  /// No description provided for @changeLoginPhoneHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your new phone number and your current password. You will log in with the new number from now on.'**
  String get changeLoginPhoneHelp;

  /// No description provided for @loginPhoneChanged.
  ///
  /// In en, this message translates to:
  /// **'Your login phone is now {phone}'**
  String loginPhoneChanged(String phone);

  /// No description provided for @adminChangeEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'A new login email for {name} (now: {current}). Use this only after checking who they are. The old address is told about the change.'**
  String adminChangeEmailHelp(String name, String current);

  /// No description provided for @adminEmailSet.
  ///
  /// In en, this message translates to:
  /// **'{name} now logs in with the new email'**
  String adminEmailSet(String name);

  /// No description provided for @loginEmailLockedHelp.
  ///
  /// In en, this message translates to:
  /// **'This is the login email. The patient changes it in Profile > Change (with a code), or an admin does.'**
  String get loginEmailLockedHelp;

  /// No description provided for @srvWrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Your current password is wrong.'**
  String get srvWrongCurrentPassword;

  /// No description provided for @srvAlreadyYourEmail.
  ///
  /// In en, this message translates to:
  /// **'This is already your email.'**
  String get srvAlreadyYourEmail;

  /// No description provided for @srvAlreadyYourPhone.
  ///
  /// In en, this message translates to:
  /// **'This is already your phone number.'**
  String get srvAlreadyYourPhone;

  /// No description provided for @srvWaitForNewCode.
  ///
  /// In en, this message translates to:
  /// **'Please wait a minute before asking for a new code.'**
  String get srvWaitForNewCode;

  /// No description provided for @srvChangeCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We have sent a 6-digit code to {email}. It is valid for 10 minutes.'**
  String srvChangeCodeSent(String email);

  /// No description provided for @caregiverSaved.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s details were saved'**
  String caregiverSaved(String name);

  /// No description provided for @caregiverDeactivateNote.
  ///
  /// In en, this message translates to:
  /// **'Their patient links stay, but cannot be used while the account is deactivated.'**
  String get caregiverDeactivateNote;

  /// No description provided for @srvNeedsPhone.
  ///
  /// In en, this message translates to:
  /// **'This account logs in with its phone, so it needs a phone number.'**
  String get srvNeedsPhone;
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
