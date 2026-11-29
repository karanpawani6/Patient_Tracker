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
  /// **'{action, select, create_profile{created the patient profile} register_walk_in{registered the patient at reception} update_profile{updated the profile} add_conditions{added a medical condition} edit_conditions{edited a medical condition} archive_conditions{removed a medical condition} add_allergies{added an allergy} edit_allergies{edited an allergy} archive_allergies{removed an allergy} add_medications{added a medication} edit_medications{edited a medication} archive_medications{removed a medication} add_visit{added a visit} book_appointment{booked an appointment} cancel_appointment{cancelled an appointment} rate_visit{rated a visit} assign_doctor{assigned the patient to a doctor} view_record{opened the record} view_visits{viewed the visit history} view_activity{viewed the activity history} view_report{opened a report} view_appointments{viewed the appointments} search_patients{searched for patients} password_reset{reset their password with an email code} create_staff{created a staff account} edit_staff{edited a staff account} deactivate_staff{deactivated a staff account} activate_staff{activated a staff account} set_staff_password{set a new password for a staff account} set_doctor_hours{changed a doctor\'s working hours} add_doctor_leave{added leave for a doctor} remove_doctor_leave{removed a doctor\'s leave} move_appointment{moved an appointment to another doctor} archive_patient{archived the whole record} restore_patient{restored the archived record} set_account_password{set a new password for the account} upload_report{uploaded a report} archive_report{removed a report} caregiver_link_request{asked for caregiver access} caregiver_link_approved{approved caregiver access} caregiver_link_rejected{rejected a caregiver request} caregiver_link_removed{removed caregiver access} other{did something}}'**
  String actionText(String action);

  /// No description provided for @visits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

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
