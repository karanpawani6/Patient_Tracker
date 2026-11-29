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
      'other': 'did something',
    });
    return '$_temp0';
  }

  @override
  String get visits => 'Visits';

  @override
  String get addVisit => 'Add visit';

  @override
  String get noVisitsYet => 'No visits recorded yet.';

  @override
  String get addCorrection => 'Add correction';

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
}
