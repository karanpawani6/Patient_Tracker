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

  @override
  String get cancel => 'Cancel';

  @override
  String get remove => 'Remove';

  @override
  String get edit => 'Edit';

  @override
  String get options => 'Options';

  @override
  String get tryAgain => 'Try again';

  @override
  String get save => 'Save';

  @override
  String get open => 'Open';

  @override
  String get ok => 'OK';

  @override
  String doctorName(String name) {
    return 'Dr. $name';
  }

  @override
  String dateRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String removeItemTitle(String item) {
    return 'Remove this $item?';
  }

  @override
  String archivedNotDeleted(String title) {
    return '\"$title\" will no longer appear in the record. It is archived, not deleted, so it can be recovered if needed.';
  }

  @override
  String removedItem(String title) {
    return 'Removed \"$title\"';
  }

  @override
  String get reportOpenFailed =>
      'Could not open the report. If your browser blocked a pop-up, allow pop-ups for this site and try again.';

  @override
  String get removeReportTitle => 'Remove this report?';

  @override
  String get recordArchivedTitle => 'This record is archived';

  @override
  String get recordArchivedBody =>
      'Only admins can see it, and nothing can be changed. Restore it from the Patients tab to make changes.';

  @override
  String patientIdLabel(String code) {
    return 'Patient ID: $code';
  }

  @override
  String get activityHistory => 'Activity history';

  @override
  String get editDetails => 'Edit details';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String dobWithAge(String date, int age) {
    return '$date (age $age)';
  }

  @override
  String get gender => 'Gender';

  @override
  String genderName(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'male': 'Male',
      'female': 'Female',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get bloodGroup => 'Blood group';

  @override
  String get notKnown => 'Not known';

  @override
  String get address => 'Address';

  @override
  String createdByOn(String name, String when) {
    return 'Created by $name on $when';
  }

  @override
  String updatedByOn(String name, String when) {
    return 'Last updated by $name on $when';
  }

  @override
  String addedByOn(String name, String when) {
    return 'Added by $name on $when';
  }

  @override
  String editedByOn(String name, String when) {
    return 'Edited by $name on $when';
  }

  @override
  String get unknownPerson => 'unknown';

  @override
  String get secConditions => 'Medical history';

  @override
  String get secAllergies => 'Allergies';

  @override
  String get secMedications => 'Current medications';

  @override
  String get itemCondition => 'condition';

  @override
  String get itemAllergy => 'allergy';

  @override
  String get itemMedication => 'medication';

  @override
  String addItem(String item) {
    return 'Add $item';
  }

  @override
  String editItem(String item) {
    return 'Edit $item';
  }

  @override
  String get nothingAddedYet => 'Nothing added yet.';

  @override
  String fieldLabel(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'condition_name': 'Condition',
      'diagnosed_on': 'Diagnosed on',
      'notes': 'Notes',
      'allergen': 'Allergic to',
      'reaction': 'Reaction',
      'severity': 'Severity',
      'name': 'Medicine',
      'dosage': 'Dosage',
      'frequency': 'How often',
      'start_date': 'Started on',
      'end_date': 'Ends on',
      'other': 'Value',
    });
    return '$_temp0';
  }

  @override
  String severityName(String severity) {
    String _temp0 = intl.Intl.selectLogic(severity, {
      'mild': 'Mild',
      'moderate': 'Moderate',
      'severe': 'Severe',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String enterField(String field) {
    return 'Enter the $field';
  }

  @override
  String chooseField(String field) {
    return 'Choose the $field';
  }

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get notBeforeStart => 'Cannot be before the start date';

  @override
  String get clearDate => 'Clear date';

  @override
  String get reports => 'Reports';

  @override
  String get uploadReport => 'Upload report';

  @override
  String get noReportsYet => 'No reports uploaded yet.';

  @override
  String uploadedByOn(String name, String when) {
    return 'Uploaded by $name on $when';
  }

  @override
  String get welcome => 'Welcome!';

  @override
  String get welcomeBody =>
      'Add your personal details so your doctor has your complete information before your visit.';

  @override
  String get createMyProfile => 'Create my profile';

  @override
  String get thanksFeedback => 'Thank you for your feedback';

  @override
  String get duplicateWarning =>
      'These existing patients look similar. If one of them is this person, go back and use their Patient ID instead of registering them again.';

  @override
  String matches(String reasons) {
    return 'Matches: $reasons';
  }

  @override
  String get goBack => 'Go back';

  @override
  String get registerAnyway => 'Register anyway';

  @override
  String get registerWalkInTitle => 'Register walk-in patient';

  @override
  String get createYourProfile => 'Create your profile';

  @override
  String get walkInHelp =>
      'For patients who do not use the app. They get a Patient ID but no login. Fields marked * are required.';

  @override
  String get profileHelp =>
      'Fields marked * are required. Your doctor will see these details before your visit.';

  @override
  String get enterDob => 'Enter your date of birth';

  @override
  String get chooseGender => 'Choose a gender';

  @override
  String get chooseBloodGroup => 'Choose a blood group';

  @override
  String get bloodGroupHelp => 'Choose \"Not known\" if you are not sure';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get registerPatient => 'Register patient';

  @override
  String get createProfile => 'Create profile';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get fileOpenFailed => 'Could not open that file. Please try another.';

  @override
  String get chooseFileFirst => 'Choose a file first.';

  @override
  String get uploadHelp =>
      'Upload old reports, lab results or prescriptions so your doctor can see them. JPG, PNG or PDF, up to 5 MB.';

  @override
  String get chooseFile => 'Choose file';

  @override
  String fileTapToChange(String name, String size) {
    return '$name ($size) · tap to change';
  }

  @override
  String get titleField => 'Title';

  @override
  String get titleHint => 'e.g. Blood test, March 2025';

  @override
  String get enterTitle => 'Enter a title';

  @override
  String uploadingPercent(int percent) {
    return 'Uploading… $percent%';
  }

  @override
  String get upload => 'Upload';

  @override
  String activityTitle(String name) {
    return 'Activity: $name';
  }

  @override
  String get noActivityYet => 'No activity yet.';

  @override
  String get deniedAccess => 'was refused access to the record';

  @override
  String actionText(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'create_profile': 'created the patient profile',
      'register_walk_in': 'registered the patient at reception',
      'update_profile': 'updated the profile',
      'add_conditions': 'added a medical condition',
      'edit_conditions': 'edited a medical condition',
      'archive_conditions': 'removed a medical condition',
      'add_allergies': 'added an allergy',
      'edit_allergies': 'edited an allergy',
      'archive_allergies': 'removed an allergy',
      'add_medications': 'added a medication',
      'edit_medications': 'edited a medication',
      'archive_medications': 'removed a medication',
      'add_visit': 'added a visit',
      'book_appointment': 'booked an appointment',
      'cancel_appointment': 'cancelled an appointment',
      'rate_visit': 'rated a visit',
      'assign_doctor': 'assigned the patient to a doctor',
      'view_record': 'opened the record',
      'view_visits': 'viewed the visit history',
      'view_activity': 'viewed the activity history',
      'view_report': 'opened a report',
      'view_appointments': 'viewed the appointments',
      'search_patients': 'searched for patients',
      'password_reset': 'reset their password with an email code',
      'create_staff': 'created a staff account',
      'edit_staff': 'edited a staff account',
      'deactivate_staff': 'deactivated a staff account',
      'activate_staff': 'activated a staff account',
      'set_staff_password': 'set a new password for a staff account',
      'set_doctor_hours': 'changed a doctor\'s working hours',
      'add_doctor_leave': 'added leave for a doctor',
      'remove_doctor_leave': 'removed a doctor\'s leave',
      'move_appointment': 'moved an appointment to another doctor',
      'archive_patient': 'archived the whole record',
      'restore_patient': 'restored the archived record',
      'set_account_password': 'set a new password for the account',
      'upload_report': 'uploaded a report',
      'archive_report': 'removed a report',
      'caregiver_link_request': 'asked for caregiver access',
      'caregiver_link_approved': 'approved caregiver access',
      'caregiver_link_rejected': 'rejected a caregiver request',
      'caregiver_link_removed': 'removed caregiver access',
      'change_email': 'changed the login email',
      'change_phone': 'changed the login phone number',
      'set_account_email': 'set a new login email for the account',
      'edit_caregiver': 'edited a caregiver account',
      'deactivate_caregiver': 'deactivated a caregiver account',
      'activate_caregiver': 'activated a caregiver account',
      'other': 'did something',
    });
    return '$_temp0';
  }

  @override
  String get visits => 'Visits';

  @override
  String visitsCount(int count) {
    return 'Visits ($count)';
  }

  @override
  String get addVisit => 'Add visit';

  @override
  String get noVisitsYet => 'No visits recorded yet.';

  @override
  String get addCorrection => 'Add correction';

  @override
  String get editVisit => 'Edit visit';

  @override
  String get doctorFilter => 'Doctor';

  @override
  String get allDoctors => 'All doctors';

  @override
  String get searchDoctorHint => 'Type a doctor\'s name';

  @override
  String get noResultsFound => 'No results found.';

  @override
  String editedOn(String when) {
    return 'Edited on $when';
  }

  @override
  String earlierVersions(int count) {
    return 'Earlier versions ($count)';
  }

  @override
  String versionFrom(String when) {
    return 'Version saved on $when';
  }

  @override
  String get addVisitHint =>
      'You can add a visit on the day of a booked appointment with you. To change a saved visit, use Edit visit.';

  @override
  String doctorWithSpec(String name, String specialization) {
    return 'Dr. $name · $specialization';
  }

  @override
  String correctionOf(String when) {
    return 'Correction of the visit on $when';
  }

  @override
  String correctedOn(String when) {
    return 'Corrected on $when: see the newer entry';
  }

  @override
  String get diagnosis => 'Diagnosis';

  @override
  String get notes => 'Notes';

  @override
  String get prescription => 'Prescription';

  @override
  String get rating => 'Rating';

  @override
  String get rateThisVisit => 'Rate this visit';

  @override
  String durationDays(int days) {
    return '$days days';
  }

  @override
  String get rate1 => 'Very poor';

  @override
  String get rate2 => 'Poor';

  @override
  String get rate3 => 'Okay';

  @override
  String get rate4 => 'Good';

  @override
  String get rate5 => 'Excellent';

  @override
  String starOfFive(int star, String word) {
    return '$star of 5: $word';
  }

  @override
  String get tapAStar => 'Tap a star';

  @override
  String get commentOptional => 'Comment (optional)';

  @override
  String get ratingOnceNote =>
      'A visit can be rated only once. Your doctor does not see your rating; the hospital uses it to improve its service.';

  @override
  String get submitRating => 'Submit rating';

  @override
  String starsOutOfFive(int stars) {
    return '$stars out of 5 stars';
  }

  @override
  String todayAt(String time) {
    return 'today at $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'tomorrow at $time';
  }

  @override
  String reminderText(String patient, String when, String doctor) {
    return 'Reminder: $patient has an appointment $when with Dr. $doctor.';
  }

  @override
  String get reminderTitle => 'Appointment reminder';

  @override
  String get reminderChannelInfo =>
      'Reminders 24 hours and 2 hours before an appointment';

  @override
  String get findDoctor => 'Find a doctor';

  @override
  String get findDoctorHint => 'Name or specialization';

  @override
  String get noDoctorsFound => 'No doctors found.';

  @override
  String get onLeaveToday => 'On leave today';

  @override
  String get createProfileFirst =>
      'Create your profile on the Records page first, then you can book appointments.';

  @override
  String get appointmentBookedSeeTab =>
      'Appointment booked. See it in the Appointments tab.';

  @override
  String licenceNo(String number) {
    return 'Licence no. $number';
  }

  @override
  String get weeklySchedule => 'Weekly schedule';

  @override
  String get notWorking => 'Not working';

  @override
  String get onLeave => 'On leave';

  @override
  String get noWorkingDaysSet => 'No working days set';

  @override
  String get bookAppointment => 'Book appointment';

  @override
  String daysDoctorWorks(String name) {
    return 'Days $name works';
  }

  @override
  String get noDoctorsAvailable => 'No doctors are available.';

  @override
  String get doctor => 'Doctor';

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String get reasonHint => 'e.g. Follow-up, fever for 3 days';

  @override
  String get chooseDoctor => 'Choose a doctor';

  @override
  String get chooseTime => 'Choose a time';

  @override
  String bookAt(String day, String time) {
    return 'Book $day, $time';
  }

  @override
  String noWorkingDaysAhead(String name, int days) {
    return '$name has no working days in the next $days days. Choose another doctor.';
  }

  @override
  String get previousWorkingDay => 'Previous working day';

  @override
  String get nextWorkingDay => 'Next working day';

  @override
  String get notWorkingThisDay => 'Not working this day';

  @override
  String workingHoursSlots(String range, int minutes) {
    return 'Working $range · $minutes minutes per appointment';
  }

  @override
  String onLeaveThisDay(String name) {
    return '$name is on leave this day.';
  }

  @override
  String get noFreeTimes => 'No free times on this day. Try another day.';

  @override
  String get appointmentBooked => 'Appointment booked';

  @override
  String get cancelAppointmentTitle => 'Cancel this appointment?';

  @override
  String cancelAppointmentBody(String day, String time, String doctor) {
    return '$day at $time with Dr. $doctor. The time becomes free for other patients.';
  }

  @override
  String get keepIt => 'Keep it';

  @override
  String get cancelAppointment => 'Cancel appointment';

  @override
  String get appointmentCancelled => 'Appointment cancelled';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get noUpcoming => 'No upcoming appointments.';

  @override
  String get pastAndCancelled => 'Past and cancelled';

  @override
  String reasonLine(String reason) {
    return 'Reason: $reason';
  }

  @override
  String bookedBy(String name) {
    return 'Booked by $name';
  }

  @override
  String get cancelShort => 'Cancel';

  @override
  String get statusBooked => 'Booked';

  @override
  String get statusNotAttended => 'Not attended';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusNoShow => 'No-show';

  @override
  String get caregiverBookHelp =>
      'Once a patient approves your link request (Patients tab), you can book their appointments here.';

  @override
  String removeCaregiverTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get rejectRequestTitle => 'Reject this request?';

  @override
  String removeCaregiverBody(String name) {
    return '$name will no longer be able to see or update your records. They can send a new request later.';
  }

  @override
  String rejectRequestBody(String name) {
    return '$name will not get access to your records.';
  }

  @override
  String get reject => 'Reject';

  @override
  String get approve => 'Approve';

  @override
  String caregiverApproved(String name) {
    return '$name can now manage your records';
  }

  @override
  String get requestRejected => 'Request rejected';

  @override
  String caregiverRemoved(String name) {
    return '$name no longer has access';
  }

  @override
  String get letFamilyHelp => 'Let a family member help you';

  @override
  String get caregiverExplain =>
      'A caregiver can view and update your records for you. Give them your Patient ID (on your Records page). They send a request, and you decide here.';

  @override
  String get requestsWaiting => 'Requests waiting for you';

  @override
  String get noNewRequests => 'No new requests.';

  @override
  String requestedOn(String date) {
    return 'Requested on $date';
  }

  @override
  String get caregiversWithAccess => 'Caregivers with access';

  @override
  String get nobodyElse => 'Nobody else can see your records.';

  @override
  String approvedOn(String date) {
    return 'Approved on $date';
  }

  @override
  String get requestSent => 'Request sent. The patient needs to approve it.';

  @override
  String get cancelRequestTitle => 'Cancel this request?';

  @override
  String get stopManagingTitle => 'Stop managing this patient?';

  @override
  String requestWithdrawn(String code) {
    return 'Your request to $code will be withdrawn.';
  }

  @override
  String stopManagingBody(String name) {
    return 'You will no longer be able to see or update the records of $name. You can send a new request later.';
  }

  @override
  String get keep => 'Keep';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get stopManaging => 'Stop managing';

  @override
  String get linkPatient => 'Link a patient';

  @override
  String get noPatientsYet => 'No patients yet';

  @override
  String get askForPatientId =>
      'Ask your family member for their Patient ID (for example PT-000005), then tap \"Link a patient\".';

  @override
  String get linkApproved => 'Approved';

  @override
  String get linkPending => 'Waiting for approval';

  @override
  String get linkRejected => 'Rejected';

  @override
  String get linkRemoved => 'Access removed';

  @override
  String get openRecords => 'Open records';

  @override
  String get patientIdField => 'Patient ID';

  @override
  String get relationshipOptional => 'Your relationship (optional)';

  @override
  String get relationshipHint => 'e.g. Son, Daughter, Nurse';

  @override
  String get sendRequest => 'Send request';

  @override
  String get srvAppointmentNotFound => 'Appointment not found';

  @override
  String get srvDoctorNotFound => 'Doctor not found';

  @override
  String get srvEnterReportTitle => 'Enter a title for the report';

  @override
  String get srvEntryNotFound => 'Entry not found';

  @override
  String get srvLinkNotFound => 'Link not found';

  @override
  String get srvNoPatientWithId => 'No patient found with this ID';

  @override
  String get srvOnlyUpcomingCancel =>
      'Only upcoming booked appointments can be cancelled';

  @override
  String get srvPatientNotFound => 'Patient not found';

  @override
  String get srvReportNotFound => 'Report not found';

  @override
  String get srvSlotTaken =>
      'Sorry, this slot was just booked by someone else. Choose another.';

  @override
  String get srvFileEmpty => 'The file is empty';

  @override
  String get srvPatientBusy =>
      'The patient already has an appointment at this time';

  @override
  String get srvNoBookingToday =>
      'There is no booked appointment today to add a visit for';

  @override
  String get srvOnlyAuthorEdits =>
      'Only the doctor who wrote this visit can edit it';

  @override
  String get srvAlreadyEdited =>
      'This visit was already edited. Reload and edit the latest version';

  @override
  String get srvSameDayDoctor =>
      'The patient already has an appointment with this doctor on this day';

  @override
  String get srvRateOriginal =>
      'This entry is a correction. Rate the original visit instead.';

  @override
  String get srvNotBookable => 'This is not a bookable time slot';

  @override
  String get srvLinkInvalid => 'This link is invalid or has expired';

  @override
  String get srvLinkChanged =>
      'This link was changed meanwhile. Please reload.';

  @override
  String get srvPatientNoApp =>
      'This patient does not use the app, so they cannot approve requests';

  @override
  String get srvRecordArchived =>
      'This record is archived. Restore it to make changes.';

  @override
  String get srvVisitNotFound => 'Visit not found';

  @override
  String get srvLinkExists =>
      'You already have a pending or approved link with this patient';

  @override
  String get srvNoAccessPatient => 'You do not have access to this patient';

  @override
  String get srvAlreadyRated => 'You have already rated this visit';

  @override
  String get srvNoProfileYet => 'You have not created your patient profile yet';

  @override
  String get srvProfileExists => 'Your profile already exists';

  @override
  String srvChooseDayAhead(int days) {
    return 'Choose a day between today and $days days ahead';
  }

  @override
  String staffCreated(String role, String name) {
    return '$role account created for $name';
  }

  @override
  String get changesSaved => 'Changes saved';

  @override
  String deactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String activateTitle(String name) {
    return 'Activate $name?';
  }

  @override
  String deactivateBody(String name) {
    return '$name will be logged out and cannot log in. Nothing they entered is deleted, and you can activate the account again later.';
  }

  @override
  String deactivateDoctorAppointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming appointments',
      one: '1 upcoming appointment',
    );
    return 'This doctor has $_temp0. They will appear under Appointments, where you can cancel them or move them to another doctor.';
  }

  @override
  String activateBody(String name) {
    return '$name will be able to log in again.';
  }

  @override
  String get deactivate => 'Deactivate';

  @override
  String get activate => 'Activate';

  @override
  String isDeactivated(String name) {
    return '$name is deactivated';
  }

  @override
  String isActiveAgain(String name) {
    return '$name is active again';
  }

  @override
  String hoursSaved(String name) {
    return 'Working hours saved for $name. Any bookings outside them appear under Appointments.';
  }

  @override
  String staffPasswordSet(String name) {
    return 'New password set for $name. Give it to them in person.';
  }

  @override
  String get addStaff => 'Add staff';

  @override
  String get searchStaff => 'Search staff';

  @override
  String get searchStaffHint => 'Name, email or phone';

  @override
  String get filterAll => 'All';

  @override
  String get staffDoctors => 'Doctors';

  @override
  String get staffReceptionists => 'Receptionists';

  @override
  String get noStaffFound => 'No staff accounts found.';

  @override
  String upcomingCount(int count) {
    return '$count upcoming';
  }

  @override
  String get deactivatedTag => 'DEACTIVATED';

  @override
  String get workingHours => 'Working hours';

  @override
  String get leave => 'Leave';

  @override
  String get setNewPassword => 'Set new password';

  @override
  String get addStaffAccount => 'Add staff account';

  @override
  String get enterEmailOrPhoneStaff => 'Enter an email or a phone number';

  @override
  String get specialization => 'Specialization';

  @override
  String get specializationHint => 'e.g. General physician, Cardiology';

  @override
  String get enterSpecialization => 'Enter the specialization';

  @override
  String get licenceNumber => 'Licence number (PMDC)';

  @override
  String get enterLicence => 'Enter the licence number';

  @override
  String get firstPassword => 'First password';

  @override
  String get firstPasswordHelp =>
      'Give this to the person. At least 8 characters.';

  @override
  String newPasswordFor(String name) {
    return 'New password for $name';
  }

  @override
  String get newPasswordHelp =>
      'At least 8 characters. Also unlocks the account.';

  @override
  String get setPassword => 'Set password';

  @override
  String startsAt(String day) {
    return '$day: starts at';
  }

  @override
  String endsAt(String day) {
    return '$day: ends at';
  }

  @override
  String endAfterStart(String day) {
    return '$day: the end time must be after the start time.';
  }

  @override
  String workingHoursFor(String name) {
    return 'Working hours: $name';
  }

  @override
  String get workingHoursHelp =>
      'Patients can book 30-minute appointments inside these hours. Bookings already made are not changed; any outside the new hours appear under Appointments.';

  @override
  String get saveWorkingHours => 'Save working hours';

  @override
  String daysAway(String name) {
    return 'Days $name is away';
  }

  @override
  String get leaveAdded =>
      'Leave added. Check Appointments for bookings on these days.';

  @override
  String get removeLeaveTitle => 'Remove this leave?';

  @override
  String removeLeaveBody(String name, String dates) {
    return '$name can be booked again on $dates.';
  }

  @override
  String get leaveRemoved => 'Leave removed';

  @override
  String leaveFor(String name) {
    return 'Leave: $name';
  }

  @override
  String get addLeave => 'Add leave';

  @override
  String get noLeavePlanned => 'No leave planned.';

  @override
  String get leaveReasonHint => 'e.g. Sick, conference';

  @override
  String get leaveReasonHelp => 'Only admins see the reason.';

  @override
  String adminPasswordSet(String name) {
    return 'New password set for $name. Give it to them only after checking who they are.';
  }

  @override
  String archiveRecordTitle(String name) {
    return 'Archive $name\'s record?';
  }

  @override
  String get archiveNothingDeleted =>
      'Nothing is deleted. The record is hidden from everyone except admins and can no longer be changed.';

  @override
  String get archiveNoLogin => 'The patient will not be able to log in.';

  @override
  String archiveCancelsAppointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming appointments',
      one: '1 upcoming appointment',
    );
    return 'Their $_temp0 will be cancelled.';
  }

  @override
  String get archiveCanRestore => 'You can restore the record later.';

  @override
  String get archive => 'Archive';

  @override
  String recordArchived(String name) {
    return '$name\'s record was archived.';
  }

  @override
  String recordArchivedCancelled(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appointments were',
      one: '1 appointment was',
    );
    return '$name\'s record was archived and $_temp0 cancelled.';
  }

  @override
  String recordRestored(String name) {
    return '$name\'s record was restored. Cancelled appointments stay cancelled.';
  }

  @override
  String recordRestoredLogin(String name) {
    return '$name\'s record was restored and they can log in again. Cancelled appointments stay cancelled.';
  }

  @override
  String get searchCaregivers => 'Search caregivers';

  @override
  String get searchPatients => 'Search patients';

  @override
  String get searchPatientsHintAdmin => 'Patient ID, name, phone or email';

  @override
  String get viewArchived => 'Archived';

  @override
  String get noPatientsFound => 'No patients found.';

  @override
  String get noArchivedRecords => 'No archived records.';

  @override
  String get noCaregiverAccounts => 'No caregiver accounts found.';

  @override
  String get walkInNoApp => 'Walk-in, no app account';

  @override
  String get archivedTag => 'ARCHIVED';

  @override
  String get openRecord => 'Open record';

  @override
  String get restoreRecord => 'Restore record';

  @override
  String get archiveRecord => 'Archive record';

  @override
  String caregiverOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count patients',
      one: '1 patient',
    );
    return 'Caregiver of $_temp0';
  }

  @override
  String adminCancelBody(
    String patient,
    String code,
    String doctor,
    String when,
  ) {
    return '$patient ($code) with Dr. $doctor, $when. The time becomes free, and the patient is told by email and can book again.';
  }

  @override
  String movedTo(String name) {
    return 'Moved to Dr. $name. The patient will be reminded with the new doctor.';
  }

  @override
  String get needAttention => 'Appointments that need attention';

  @override
  String get needAttentionHelp =>
      'Upcoming bookings whose doctor is on leave, deactivated or no longer works at that time.';

  @override
  String get nothingToDo => 'Nothing to do: every booking can go ahead.';

  @override
  String patientWithDoctor(String patient, String code, String doctor) {
    return '$patient ($code) with Dr. $doctor';
  }

  @override
  String get moveToAnotherDoctor => 'Move to another doctor';

  @override
  String moveDialogIntro(String patient, String day, String time) {
    return '$patient, $day at $time. Same time, new doctor.';
  }

  @override
  String get noOtherDoctorFree =>
      'No other doctor is free at that time. Cancel the appointment instead, so the patient can book another time.';

  @override
  String sameAsBefore(String specialization) {
    return '$specialization (same as before)';
  }

  @override
  String get move => 'Move';

  @override
  String get avgPerDoctor => 'Average rating per doctor';

  @override
  String get noDoctorsYet => 'No doctors yet.';

  @override
  String get allRatings => 'All ratings';

  @override
  String ratingsFor(String name) {
    return 'Ratings for Dr. $name';
  }

  @override
  String get showAll => 'Show all';

  @override
  String get noRatingsYet => 'No ratings yet.';

  @override
  String get noRatings => 'No ratings';

  @override
  String ratingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
    );
    return '$_temp0';
  }

  @override
  String feedbackVisitLine(
    String patient,
    String code,
    String date,
    String doctor,
  ) {
    return '$patient ($code) · visit on $date with Dr. $doctor';
  }

  @override
  String get srvDoctorDeactivated => 'The doctor\'s account is deactivated';

  @override
  String get srvDoctorOnLeave => 'The doctor is on leave that day';

  @override
  String get srvOutsideHours => 'Outside the doctor\'s working hours';

  @override
  String get srvStaffNotFound => 'Staff account not found';

  @override
  String get srvAlreadyArchived => 'This record is already archived';

  @override
  String get srvNotArchived => 'This record is not archived';

  @override
  String get srvDoctorNotWorking => 'This doctor does not work at that time';

  @override
  String get srvDoctorBusy =>
      'This doctor already has an appointment at that time';

  @override
  String get srvAlreadyDoctor => 'This is already the doctor';

  @override
  String get srvNoUpcomingBooking =>
      'No upcoming booked appointment with this id';

  @override
  String get srvLeaveNotFound => 'Leave not found';

  @override
  String get srvLeaveOver => 'This leave is already over';

  @override
  String get srvLicenceTaken =>
      'Another doctor already has this licence number';

  @override
  String get srvDoctorNeedsDetails =>
      'A doctor needs a specialization and a licence number';

  @override
  String get srvCompleteDoctorFirst =>
      'Complete this doctor\'s specialization and licence first (Edit).';

  @override
  String get srvDayOnce => 'Each day can appear only once';

  @override
  String get srvAccountNotFound => 'Patient or caregiver account not found';

  @override
  String get srvOnlyOwnWalkIns =>
      'You can only edit walk-in patients you registered';

  @override
  String get srvDoctorProfileIncomplete =>
      'Your doctor profile is incomplete. Ask an admin to finish it.';

  @override
  String get srvCorrectedVisitMissing =>
      'The visit to correct was not found for this patient';

  @override
  String get srvConditionsNotPatients =>
      'Some linked conditions do not belong to this patient';

  @override
  String get srvMayBeRegistered => 'This patient may already be registered';

  @override
  String get srvMedicineMatchesAllergy =>
      'A prescribed medicine matches a recorded allergy';

  @override
  String get logUser => 'User';

  @override
  String get logUserHint => 'Name or email';

  @override
  String get logPatient => 'Patient';

  @override
  String get logPatientHint => 'Patient ID or name';

  @override
  String get onlyRefused => 'Only refused attempts';

  @override
  String userChip(String label) {
    return 'User: $label';
  }

  @override
  String patientChip(String label) {
    return 'Patient: $label';
  }

  @override
  String get noLogMatch => 'No log entries match.';

  @override
  String get loadMore => 'Load more';

  @override
  String get endOfLog => 'End of the log';

  @override
  String get logWhen => 'When';

  @override
  String get logWho => 'Who';

  @override
  String get logWhat => 'What';

  @override
  String get logDetails => 'Details';

  @override
  String get logIp => 'IP address';

  @override
  String get logCode => 'Code';

  @override
  String get onlyThisUser => 'Only this user';

  @override
  String get onlyThisPatient => 'Only this patient';

  @override
  String savedChangesFor(String name) {
    return 'Saved changes for $name';
  }

  @override
  String appointmentsFor(String name) {
    return 'Appointments: $name';
  }

  @override
  String get patientRegistered => 'Patient registered';

  @override
  String get copy => 'Copy';

  @override
  String get patientIdCopied => 'Patient ID copied';

  @override
  String get giveIdToPatient =>
      'Give this ID to the patient for future visits.';

  @override
  String dobLine(String date, String info) {
    return 'Date of birth: $date ($info)';
  }

  @override
  String emailLine(String email) {
    return 'Email: $email';
  }

  @override
  String addressLine(String address) {
    return 'Address: $address';
  }

  @override
  String get usesApp => 'Uses the app';

  @override
  String get walkInPatientNoApp => 'Walk-in patient (no app account)';

  @override
  String registeredByOn(String name, String when) {
    return 'Registered by $name on $when';
  }

  @override
  String get close => 'Close';

  @override
  String get registerWalkIn => 'Register walk-in';

  @override
  String get findPatientToBook => 'Find the patient to book for';

  @override
  String get searchPatientHintPhone => 'Patient ID, name or phone number';

  @override
  String get clear => 'Clear';

  @override
  String get noPatientsRegistered => 'No patients registered yet.';

  @override
  String get noPatientFoundWalkIn =>
      'No patient found. Check the spelling, or register them as a walk-in.';

  @override
  String get recentlyRegistered => 'Recently registered';

  @override
  String foundCount(int count) {
    return '$count found';
  }

  @override
  String get walkIn => 'Walk-in';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get noAppointmentsDay => 'No appointments on this day.';

  @override
  String get searchMyPatients => 'Search my patients';

  @override
  String get noPatientsDoctor =>
      'No patients yet. A patient appears here once they book an appointment with you.';

  @override
  String get noPatientMatch => 'None of your patients match this search.';

  @override
  String get allergyWarning => 'Allergy warning';

  @override
  String matchesAllergy(String medicine, String allergen) {
    return '$medicine matches allergy \"$allergen\"';
  }

  @override
  String severityLine(String severity) {
    return 'Severity: $severity';
  }

  @override
  String reactionLine(String reaction) {
    return 'Reaction: $reaction';
  }

  @override
  String get allergyWarningHelp =>
      'Go back to change the prescription, or save anyway if you are sure. Saving anyway is recorded in the activity history.';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String visitField(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'medicine': 'medicine name',
      'dosage': 'dosage',
      'frequency': 'frequency',
      'diagnosis': 'diagnosis',
      'other': 'value',
    });
    return '$_temp0';
  }

  @override
  String medicineNumber(int number) {
    return 'Medicine $number';
  }

  @override
  String get removeMedicine => 'Remove medicine';

  @override
  String get howOftenHint => 'Twice a day';

  @override
  String get daysLabel => 'Days';

  @override
  String get daysRange => '1 to 3650';

  @override
  String get instructionsLabel => 'Instructions';

  @override
  String get instructionsHint => 'After meals';

  @override
  String get newVisit => 'New visit';

  @override
  String get correctVisit => 'Correct visit';

  @override
  String get noRecordedAllergies => 'No recorded allergies';

  @override
  String correctingVisitOn(String when) {
    return 'Correcting the visit on $when';
  }

  @override
  String get correctingHelp =>
      'The original visit is kept as it is. This new entry is saved next to it and marked as its correction.';

  @override
  String get relatedConditions => 'Related conditions';

  @override
  String get noLongTermConditions =>
      'The patient has no recorded long-term conditions.';

  @override
  String get addMedicine => 'Add medicine';

  @override
  String get saveVisit => 'Save visit';

  @override
  String get visitsPermanent =>
      'Saved visits cannot be edited or deleted. Mistakes are fixed by adding a correction.';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get patientIdCaption => 'PATIENT ID';

  @override
  String get nextAppointmentCaption => 'NEXT APPOINTMENT';

  @override
  String get healthSummary => 'Health summary';

  @override
  String get personalDetails => 'Personal details';

  @override
  String get statConditions => 'Conditions';

  @override
  String get statAllergies => 'Allergies';

  @override
  String get statMedicines => 'Medicines';

  @override
  String allergicTo(String list) {
    return 'Allergic to: $list';
  }

  @override
  String get noKnownAllergies => 'No known allergies';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailSubtitle(String email) {
    return 'We sent a 6-digit code to $email. Enter it below. The code is valid for 10 minutes.';
  }

  @override
  String get verifyButton => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in $seconds s';
  }

  @override
  String get emailVerifiedTitle => 'Email verified';

  @override
  String get srvVerifyEmailFirst =>
      'Please verify your email first. Enter the code we sent to it.';

  @override
  String get srvEmailVerified => 'Your email is verified. You can log in now.';

  @override
  String get srvVerifyCodeResent =>
      'If this email is waiting for verification, we have sent a new 6-digit code to it. It is valid for 10 minutes.';

  @override
  String get tabToday => 'Today';

  @override
  String get tabNeedsAttention => 'Needs attention';

  @override
  String get todaysAppointments => 'Today\'s appointments';

  @override
  String get todaysAppointmentsHelp =>
      'Every appointment for today, in time order. Booked ones that are still to come can be cancelled.';

  @override
  String get noAppointmentsToday => 'No appointments today.';

  @override
  String get caregiverAccess => 'Patients and access';

  @override
  String caregiverAccessTitle(String name) {
    return '$name\'s patients';
  }

  @override
  String get noCaregiverLinks =>
      'This caregiver manages no patients and has no waiting requests.';

  @override
  String get removeAccess => 'Remove access';

  @override
  String get removeAccessTitle => 'Remove caregiver access?';

  @override
  String removeAccessBody(String caregiver, String patient, String code) {
    return '$caregiver will no longer be able to open the record of $patient ($code). Nothing is deleted, and the caregiver can send a new request later.';
  }

  @override
  String get accessRemoved => 'Caregiver access removed';

  @override
  String get srvNoCaregiverLink =>
      'This caregiver link is no longer active. Please reload.';

  @override
  String get change => 'Change';

  @override
  String get changeLoginEmail => 'Change login email';

  @override
  String get changeLoginEmailHelp =>
      'Enter your new email and your current password. We will send a 6-digit code to the new email; your login changes only after you enter it.';

  @override
  String get newEmail => 'New email';

  @override
  String get currentPassword => 'Current password';

  @override
  String loginEmailChanged(String email) {
    return 'Your login email is now $email';
  }

  @override
  String get changeLoginPhone => 'Change login phone';

  @override
  String get changeLoginPhoneHelp =>
      'Enter your new phone number and your current password. You will log in with the new number from now on.';

  @override
  String loginPhoneChanged(String phone) {
    return 'Your login phone is now $phone';
  }

  @override
  String adminChangeEmailHelp(String name, String current) {
    return 'A new login email for $name (now: $current). Use this only after checking who they are. The old address is told about the change.';
  }

  @override
  String adminEmailSet(String name) {
    return '$name now logs in with the new email';
  }

  @override
  String get loginEmailLockedHelp =>
      'This is the login email. The patient changes it in Profile > Change (with a code), or an admin does.';

  @override
  String get srvWrongCurrentPassword => 'Your current password is wrong.';

  @override
  String get srvAlreadyYourEmail => 'This is already your email.';

  @override
  String get srvAlreadyYourPhone => 'This is already your phone number.';

  @override
  String get srvWaitForNewCode =>
      'Please wait a minute before asking for a new code.';

  @override
  String srvChangeCodeSent(String email) {
    return 'We have sent a 6-digit code to $email. It is valid for 10 minutes.';
  }

  @override
  String caregiverSaved(String name) {
    return '$name\'s details were saved';
  }

  @override
  String get caregiverDeactivateNote =>
      'Their patient links stay, but cannot be used while the account is deactivated.';

  @override
  String get srvNeedsPhone =>
      'This account logs in with its phone, so it needs a phone number.';
}
