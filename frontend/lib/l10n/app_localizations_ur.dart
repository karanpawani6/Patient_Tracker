// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'مریض ٹریکر';

  @override
  String get loginSubtitle => 'جاری رکھنے کے لیے لاگ اِن کریں';

  @override
  String get emailOrPhone => 'ای میل یا فون نمبر';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get showPassword => 'پاس ورڈ دکھائیں';

  @override
  String get hidePassword => 'پاس ورڈ چھپائیں';

  @override
  String get enterEmailOrPhone => 'اپنا ای میل یا فون نمبر درج کریں';

  @override
  String get enterPassword => 'اپنا پاس ورڈ درج کریں';

  @override
  String get forgotPasswordLink => 'پاس ورڈ بھول گئے؟';

  @override
  String get logIn => 'لاگ اِن';

  @override
  String get newHereCreateAccount => 'نئے ہیں؟ اکاؤنٹ بنائیں';

  @override
  String get createAccountTitle => 'اکاؤنٹ بنائیں';

  @override
  String get registerSubtitle => 'مریضوں اور نگہداشت کرنے والوں کے لیے';

  @override
  String get fullName => 'پورا نام';

  @override
  String get loginWithThis => 'آپ اسی سے لاگ اِن کریں گے';

  @override
  String get phoneOptional => 'فون نمبر (اختیاری)';

  @override
  String get phoneOptionalHelp => 'ای میل کے ساتھ فون نمبر بھی شامل کریں';

  @override
  String get phoneAlreadyEntered =>
      'آپ اوپر فون نمبر درج کر چکے ہیں۔ اسے خالی چھوڑ دیں۔';

  @override
  String get passwordHelp => 'کم از کم 8 حروف';

  @override
  String get confirmPassword => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get passwordsDontMatch => 'دونوں پاس ورڈ ایک جیسے نہیں ہیں';

  @override
  String get createAccountButton => 'اکاؤنٹ بنائیں';

  @override
  String get haveAccountLogIn => 'پہلے سے اکاؤنٹ ہے؟ لاگ اِن کریں';

  @override
  String get passwordChangedTitle => 'پاس ورڈ تبدیل ہو گیا';

  @override
  String get passwordChangedSubtitle =>
      'اب آپ نئے پاس ورڈ سے لاگ اِن کر سکتے ہیں۔';

  @override
  String get backToLogIn => 'واپس لاگ اِن پر';

  @override
  String get forgotPasswordTitle => 'پاس ورڈ بھول گئے';

  @override
  String get forgotEnterCode =>
      'ای میل میں آیا ہوا 6 ہندسوں کا کوڈ درج کریں اور نیا پاس ورڈ منتخب کریں۔';

  @override
  String get forgotEnterEmail =>
      'اپنے اکاؤنٹ کا ای میل درج کریں۔ پاس ورڈ بدلنے کے لیے ہم آپ کو ایک کوڈ بھیجیں گے۔';

  @override
  String get email => 'ای میل';

  @override
  String get sixDigitCode => '6 ہندسوں کا کوڈ';

  @override
  String get enterSixDigits => 'ای میل میں آئے ہوئے 6 ہندسے درج کریں';

  @override
  String get newPassword => 'نیا پاس ورڈ';

  @override
  String get repeatNewPassword => 'نیا پاس ورڈ دوبارہ درج کریں';

  @override
  String get changePassword => 'پاس ورڈ تبدیل کریں';

  @override
  String get sendCode => 'کوڈ بھیجیں';

  @override
  String get sendNewCode => 'کوڈ نہیں ملا؟ نیا کوڈ بھیجیں';

  @override
  String get phoneOnlyAskAdmin =>
      'صرف فون نمبر سے رجسٹر ہوئے ہیں؟ پاس ورڈ بدلوانے کے لیے ہسپتال کے ایڈمن سے رابطہ کریں۔';

  @override
  String get valFullName => 'اپنا پورا نام درج کریں';

  @override
  String get valNameTooLong => 'نام بہت لمبا ہے';

  @override
  String get valEmail => 'درست ای میل ایڈریس درج کریں';

  @override
  String valPhone(int count) {
    return 'فون نمبر میں 11 سے 13 ہندسے ہونے چاہییں (آپ نے $count درج کیے)۔ مثال: 03001234567';
  }

  @override
  String get valPasswordShort => 'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے';

  @override
  String get valPasswordLong => 'پاس ورڈ بہت لمبا ہے';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get navToday => 'آج';

  @override
  String get navPatients => 'مریض';

  @override
  String get navAppointments => 'اپائنٹمنٹس';

  @override
  String get navStaff => 'عملہ';

  @override
  String get navFeedback => 'آراء';

  @override
  String get navLogs => 'لاگز';

  @override
  String get navRecords => 'ریکارڈ';

  @override
  String get navDoctors => 'ڈاکٹر';

  @override
  String get navCaregivers => 'نگہبان';

  @override
  String get logOut => 'لاگ آؤٹ';

  @override
  String get profileName => 'نام';

  @override
  String get profileRole => 'کردار';

  @override
  String get profilePhone => 'فون';

  @override
  String get notProvided => 'درج نہیں';

  @override
  String roleName(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'patient': 'مریض',
      'caregiver': 'نگہداشت کرنے والا',
      'doctor': 'ڈاکٹر',
      'receptionist': 'ریسپشنسٹ',
      'admin': 'ایڈمن',
      'other': 'صارف',
    });
    return '$_temp0';
  }

  @override
  String get language => 'زبان';

  @override
  String get textSize => 'تحریر کا سائز';

  @override
  String get sizeSmall => 'چھوٹا';

  @override
  String get sizeNormal => 'عام';

  @override
  String get sizeLarge => 'بڑا';

  @override
  String get sizeLarger => 'زیادہ بڑا';

  @override
  String get sizeLargest => 'سب سے بڑا';

  @override
  String get textPreview => 'نمونہ: آپ کی اگلی اپائنٹمنٹ پیر کو 10:30 بجے ہے۔';

  @override
  String savedOnDeviceOnly(String message) {
    return 'صرف اس ڈیوائس پر محفوظ ہوا۔ $message';
  }

  @override
  String get sessionExpired =>
      'آپ کا سیشن ختم ہو گیا ہے۔ براہِ کرم دوبارہ لاگ اِن کریں۔';

  @override
  String inactivityLogout(int minutes) {
    return '$minutes منٹ تک کوئی سرگرمی نہ ہونے پر آپ کو لاگ آؤٹ کر دیا گیا۔';
  }

  @override
  String get errNoServer =>
      'سرور سے رابطہ نہیں ہو سکا۔ اپنا انٹرنیٹ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get errWrongLogin => 'ای میل/فون نمبر یا پاس ورڈ غلط ہے';

  @override
  String get errDeactivated => 'یہ اکاؤنٹ غیر فعال کر دیا گیا ہے';

  @override
  String get errLockedTryLater =>
      'بہت زیادہ غلط کوششیں ہو چکی ہیں۔ براہِ کرم کچھ دیر بعد دوبارہ کوشش کریں۔';

  @override
  String errLockedMinutes(int minutes) {
    return 'بہت زیادہ غلط کوششیں ہو چکی ہیں۔ اکاؤنٹ $minutes منٹ کے لیے بند کر دیا گیا ہے۔';
  }

  @override
  String get errAccountExists =>
      'اس ای میل یا فون نمبر سے اکاؤنٹ پہلے سے موجود ہے';

  @override
  String get errCodeWrong =>
      'کوڈ غلط ہے یا اس کی میعاد ختم ہو چکی ہے۔ نیا کوڈ منگوائیں۔';

  @override
  String get errNoPermission => 'آپ کو اس کی اجازت نہیں ہے';

  @override
  String get errSessionInvalid =>
      'آپ کا سیشن اب درست نہیں رہا۔ براہِ کرم دوبارہ لاگ اِن کریں۔';

  @override
  String get msgCodeSent =>
      'اگر اس ای میل سے کوئی اکاؤنٹ موجود ہے تو ہم نے اس پر 6 ہندسوں کا کوڈ بھیج دیا ہے۔ یہ 15 منٹ تک کارآمد ہے۔';

  @override
  String get msgPasswordChanged =>
      'آپ کا پاس ورڈ تبدیل ہو گیا ہے۔ اب آپ لاگ اِن کر سکتے ہیں۔';

  @override
  String get errFieldPhone => 'فون نمبر 11 سے 13 ہندسوں کا ہونا چاہیے۔';

  @override
  String get errFieldEmail => 'درست ای میل ایڈریس درج کریں۔';

  @override
  String get errFieldPassword => 'پاس ورڈ 8 سے 128 حروف کا ہونا چاہیے۔';

  @override
  String get errFieldFullName => 'اپنا پورا نام درج کریں (2 سے 100 حروف)۔';

  @override
  String get errFieldDob => 'درست تاریخِ پیدائش درج کریں۔';

  @override
  String get errFieldGender => 'جنس منتخب کریں۔';

  @override
  String get errFieldBloodGroup => 'بلڈ گروپ منتخب کریں۔';

  @override
  String get errFieldPatientCode => 'مریض کی آئی ڈی درج کریں، جیسے PT-000005۔';

  @override
  String get errFieldDiagnosis => 'تشخیص درج کریں۔';

  @override
  String get errFieldPrescription =>
      'ہر نسخے میں دوا، خوراک اور دن میں کتنی بار لینی ہے، سب درج کریں۔';

  @override
  String get errFileTooBig => 'فائل 5 MB سے بڑی ہے۔';

  @override
  String get errFileType => 'صرف JPG، PNG اور PDF فائلیں قبول کی جاتی ہیں۔';

  @override
  String get errInvalidForm =>
      'کچھ معلومات درست نہیں ہیں۔ براہِ کرم فارم چیک کریں۔';

  @override
  String errGeneric(String status) {
    return 'کچھ غلط ہو گیا (خرابی $status)۔ براہِ کرم دوبارہ کوشش کریں۔';
  }

  @override
  String get cancel => 'رہنے دیں';

  @override
  String get remove => 'ہٹائیں';

  @override
  String get edit => 'ترمیم کریں';

  @override
  String get options => 'مزید';

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get open => 'کھولیں';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String doctorName(String name) {
    return 'ڈاکٹر $name';
  }

  @override
  String dateRange(String from, String to) {
    return '$from سے $to تک';
  }

  @override
  String removeItemTitle(String item) {
    return 'یہ $item ہٹا دیں؟';
  }

  @override
  String archivedNotDeleted(String title) {
    return '\"$title\" ریکارڈ میں نظر نہیں آئے گا۔ اسے مٹایا نہیں جاتا بلکہ آرکائیو کیا جاتا ہے، اس لیے ضرورت پڑنے پر واپس لایا جا سکتا ہے۔';
  }

  @override
  String removedItem(String title) {
    return '\"$title\" ہٹا دیا گیا';
  }

  @override
  String get reportOpenFailed =>
      'رپورٹ نہیں کھل سکی۔ اگر براؤزر نے پاپ اَپ روک دیا ہے تو اس سائٹ کے لیے پاپ اَپ کی اجازت دے کر دوبارہ کوشش کریں۔';

  @override
  String get removeReportTitle => 'یہ رپورٹ ہٹا دیں؟';

  @override
  String get recordArchivedTitle => 'یہ ریکارڈ آرکائیو ہو چکا ہے';

  @override
  String get recordArchivedBody =>
      'اسے صرف ایڈمن دیکھ سکتے ہیں اور اس میں کوئی تبدیلی نہیں ہو سکتی۔ تبدیلی کے لیے اسے \"مریض\" ٹیب سے بحال کریں۔';

  @override
  String patientIdLabel(String code) {
    return 'مریض آئی ڈی: $code';
  }

  @override
  String get activityHistory => 'سرگرمی کی تاریخ';

  @override
  String get editDetails => 'تفصیلات میں ترمیم';

  @override
  String get dateOfBirth => 'تاریخِ پیدائش';

  @override
  String dobWithAge(String date, int age) {
    return '$date (عمر $age سال)';
  }

  @override
  String get gender => 'جنس';

  @override
  String genderName(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'male': 'مرد',
      'female': 'عورت',
      'other': 'دیگر',
    });
    return '$_temp0';
  }

  @override
  String get bloodGroup => 'بلڈ گروپ';

  @override
  String get notKnown => 'معلوم نہیں';

  @override
  String get address => 'پتہ';

  @override
  String createdByOn(String name, String when) {
    return '$name نے $when کو بنایا';
  }

  @override
  String updatedByOn(String name, String when) {
    return 'آخری تبدیلی $name نے $when کو کی';
  }

  @override
  String addedByOn(String name, String when) {
    return '$name نے $when کو شامل کیا';
  }

  @override
  String editedByOn(String name, String when) {
    return '$name نے $when کو ترمیم کی';
  }

  @override
  String get unknownPerson => 'نامعلوم';

  @override
  String get secConditions => 'طبی تاریخ';

  @override
  String get secAllergies => 'الرجیاں';

  @override
  String get secMedications => 'موجودہ ادویات';

  @override
  String get itemCondition => 'بیماری';

  @override
  String get itemAllergy => 'الرجی';

  @override
  String get itemMedication => 'دوا';

  @override
  String addItem(String item) {
    return '$item شامل کریں';
  }

  @override
  String editItem(String item) {
    return '$item میں ترمیم';
  }

  @override
  String get nothingAddedYet => 'ابھی کچھ شامل نہیں کیا گیا۔';

  @override
  String fieldLabel(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'condition_name': 'بیماری',
      'diagnosed_on': 'تشخیص کی تاریخ',
      'notes': 'نوٹس',
      'allergen': 'کس چیز سے الرجی',
      'reaction': 'ردِعمل',
      'severity': 'شدت',
      'name': 'دوا',
      'dosage': 'خوراک',
      'frequency': 'کتنی بار',
      'start_date': 'شروع کی تاریخ',
      'end_date': 'ختم ہونے کی تاریخ',
      'other': 'قدر',
    });
    return '$_temp0';
  }

  @override
  String severityName(String severity) {
    String _temp0 = intl.Intl.selectLogic(severity, {
      'mild': 'ہلکی',
      'moderate': 'درمیانی',
      'severe': 'شدید',
      'other': 'نامعلوم',
    });
    return '$_temp0';
  }

  @override
  String enterField(String field) {
    return '$field درج کریں';
  }

  @override
  String chooseField(String field) {
    return '$field منتخب کریں';
  }

  @override
  String get chooseDate => 'تاریخ منتخب کریں';

  @override
  String get notBeforeStart => 'شروع کی تاریخ سے پہلے نہیں ہو سکتی';

  @override
  String get clearDate => 'تاریخ ہٹائیں';

  @override
  String get reports => 'رپورٹس';

  @override
  String get uploadReport => 'رپورٹ اپ لوڈ کریں';

  @override
  String get noReportsYet => 'ابھی کوئی رپورٹ اپ لوڈ نہیں ہوئی۔';

  @override
  String uploadedByOn(String name, String when) {
    return '$name نے $when کو اپ لوڈ کی';
  }

  @override
  String get welcome => 'خوش آمدید!';

  @override
  String get welcomeBody =>
      'اپنی ذاتی معلومات شامل کریں تاکہ معائنے سے پہلے آپ کے ڈاکٹر کے پاس آپ کی مکمل معلومات ہوں۔';

  @override
  String get createMyProfile => 'میری پروفائل بنائیں';

  @override
  String get thanksFeedback => 'آپ کی رائے کا شکریہ';

  @override
  String get duplicateWarning =>
      'یہ پہلے سے موجود مریض ملتے جلتے لگتے ہیں۔ اگر ان میں سے کوئی یہی شخص ہے تو واپس جا کر اس کی مریض آئی ڈی استعمال کریں، دوبارہ رجسٹر نہ کریں۔';

  @override
  String matches(String reasons) {
    return 'مماثلت: $reasons';
  }

  @override
  String get goBack => 'واپس جائیں';

  @override
  String get registerAnyway => 'پھر بھی رجسٹر کریں';

  @override
  String get registerWalkInTitle => 'آنے والے مریض کو رجسٹر کریں';

  @override
  String get createYourProfile => 'اپنی پروفائل بنائیں';

  @override
  String get walkInHelp =>
      'اُن مریضوں کے لیے جو ایپ استعمال نہیں کرتے۔ انہیں مریض آئی ڈی ملتی ہے مگر لاگ اِن نہیں۔ * والے خانے لازمی ہیں۔';

  @override
  String get profileHelp =>
      '* والے خانے لازمی ہیں۔ معائنے سے پہلے آپ کا ڈاکٹر یہ تفصیلات دیکھے گا۔';

  @override
  String get enterDob => 'اپنی تاریخِ پیدائش درج کریں';

  @override
  String get chooseGender => 'جنس منتخب کریں';

  @override
  String get chooseBloodGroup => 'بلڈ گروپ منتخب کریں';

  @override
  String get bloodGroupHelp => 'اگر یقین نہیں تو \"معلوم نہیں\" منتخب کریں';

  @override
  String get phoneNumber => 'فون نمبر';

  @override
  String get registerPatient => 'مریض رجسٹر کریں';

  @override
  String get createProfile => 'پروفائل بنائیں';

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get fileOpenFailed => 'یہ فائل نہیں کھل سکی۔ کوئی دوسری فائل آزمائیں۔';

  @override
  String get chooseFileFirst => 'پہلے فائل منتخب کریں۔';

  @override
  String get uploadHelp =>
      'پرانی رپورٹس، لیب کے نتائج یا نسخے اپ لوڈ کریں تاکہ آپ کا ڈاکٹر انہیں دیکھ سکے۔ JPG، PNG یا PDF، زیادہ سے زیادہ 5 MB۔';

  @override
  String get chooseFile => 'فائل منتخب کریں';

  @override
  String fileTapToChange(String name, String size) {
    return '$name ($size) · بدلنے کے لیے ٹیپ کریں';
  }

  @override
  String get titleField => 'عنوان';

  @override
  String get titleHint => 'مثلاً خون کا ٹیسٹ، مارچ 2025';

  @override
  String get enterTitle => 'عنوان درج کریں';

  @override
  String uploadingPercent(int percent) {
    return 'اپ لوڈ ہو رہی ہے… $percent%';
  }

  @override
  String get upload => 'اپ لوڈ کریں';

  @override
  String activityTitle(String name) {
    return 'سرگرمی: $name';
  }

  @override
  String get noActivityYet => 'ابھی کوئی سرگرمی نہیں۔';

  @override
  String get deniedAccess => 'کو ریکارڈ تک رسائی نہیں دی گئی';

  @override
  String actionText(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'create_profile': 'نے مریض کی پروفائل بنائی',
      'register_walk_in': 'نے ریسپشن پر مریض کو رجسٹر کیا',
      'update_profile': 'نے پروفائل اپ ڈیٹ کی',
      'add_conditions': 'نے ایک بیماری شامل کی',
      'edit_conditions': 'نے ایک بیماری میں ترمیم کی',
      'archive_conditions': 'نے ایک بیماری ہٹائی',
      'add_allergies': 'نے ایک الرجی شامل کی',
      'edit_allergies': 'نے ایک الرجی میں ترمیم کی',
      'archive_allergies': 'نے ایک الرجی ہٹائی',
      'add_medications': 'نے ایک دوا شامل کی',
      'edit_medications': 'نے ایک دوا میں ترمیم کی',
      'archive_medications': 'نے ایک دوا ہٹائی',
      'add_visit': 'نے ایک معائنہ شامل کیا',
      'book_appointment': 'نے اپائنٹمنٹ بک کی',
      'cancel_appointment': 'نے اپائنٹمنٹ منسوخ کی',
      'rate_visit': 'نے معائنے کو ریٹ کیا',
      'assign_doctor': 'نے مریض کو ایک ڈاکٹر کے سپرد کیا',
      'view_record': 'نے ریکارڈ کھولا',
      'view_visits': 'نے معائنوں کی تاریخ دیکھی',
      'view_activity': 'نے سرگرمی کی تاریخ دیکھی',
      'view_report': 'نے ایک رپورٹ کھولی',
      'view_appointments': 'نے اپائنٹمنٹس دیکھیں',
      'search_patients': 'نے مریض تلاش کیے',
      'password_reset': 'نے ای میل کوڈ سے اپنا پاس ورڈ بدلا',
      'create_staff': 'نے عملے کا اکاؤنٹ بنایا',
      'edit_staff': 'نے عملے کے اکاؤنٹ میں ترمیم کی',
      'deactivate_staff': 'نے عملے کا اکاؤنٹ غیر فعال کیا',
      'activate_staff': 'نے عملے کا اکاؤنٹ فعال کیا',
      'set_staff_password': 'نے عملے کے اکاؤنٹ کا نیا پاس ورڈ رکھا',
      'set_doctor_hours': 'نے ڈاکٹر کے کام کے اوقات بدلے',
      'add_doctor_leave': 'نے ڈاکٹر کی چھٹی شامل کی',
      'remove_doctor_leave': 'نے ڈاکٹر کی چھٹی ہٹائی',
      'move_appointment': 'نے اپائنٹمنٹ دوسرے ڈاکٹر کو منتقل کی',
      'archive_patient': 'نے پورا ریکارڈ آرکائیو کیا',
      'restore_patient': 'نے آرکائیو شدہ ریکارڈ بحال کیا',
      'set_account_password': 'نے اکاؤنٹ کا نیا پاس ورڈ رکھا',
      'upload_report': 'نے ایک رپورٹ اپ لوڈ کی',
      'archive_report': 'نے ایک رپورٹ ہٹائی',
      'caregiver_link_request': 'نے نگہداشت کی رسائی مانگی',
      'caregiver_link_approved': 'نے نگہداشت کی رسائی منظور کی',
      'caregiver_link_rejected': 'نے نگہداشت کی درخواست مسترد کی',
      'caregiver_link_removed': 'نے نگہداشت کی رسائی ختم کی',
      'change_email': 'نے لاگ اِن ای میل تبدیل کی',
      'change_phone': 'نے لاگ اِن فون نمبر تبدیل کیا',
      'set_account_email': 'نے اکاؤنٹ کے لیے نئی لاگ اِن ای میل مقرر کی',
      'edit_caregiver': 'نے نگہبان کے اکاؤنٹ میں ترمیم کی',
      'deactivate_caregiver': 'نے نگہبان کا اکاؤنٹ غیر فعال کیا',
      'activate_caregiver': 'نے نگہبان کا اکاؤنٹ فعال کیا',
      'other': 'نے کچھ کیا',
    });
    return '$_temp0';
  }

  @override
  String get visits => 'معائنے';

  @override
  String visitsCount(int count) {
    return 'معائنے ($count)';
  }

  @override
  String get addVisit => 'معائنہ شامل کریں';

  @override
  String get noVisitsYet => 'ابھی کوئی معائنہ درج نہیں۔';

  @override
  String get addCorrection => 'تصحیح شامل کریں';

  @override
  String get editVisit => 'معائنے میں ترمیم';

  @override
  String get doctorFilter => 'ڈاکٹر';

  @override
  String get allDoctors => 'تمام ڈاکٹر';

  @override
  String get searchDoctorHint => 'ڈاکٹر کا نام لکھیں';

  @override
  String get noResultsFound => 'کوئی نتیجہ نہیں ملا۔';

  @override
  String editedOn(String when) {
    return '$when کو ترمیم کی گئی';
  }

  @override
  String earlierVersions(int count) {
    return 'پچھلے نسخے ($count)';
  }

  @override
  String versionFrom(String when) {
    return '$when کو محفوظ کیا گیا نسخہ';
  }

  @override
  String get addVisitHint =>
      'آپ کے ساتھ بک شدہ اپائنٹمنٹ کے دن معائنہ شامل کیا جا سکتا ہے۔ محفوظ معائنہ بدلنے کے لیے \"معائنے میں ترمیم\" استعمال کریں۔';

  @override
  String doctorWithSpec(String name, String specialization) {
    return 'ڈاکٹر $name · $specialization';
  }

  @override
  String correctionOf(String when) {
    return '$when کے معائنے کی تصحیح';
  }

  @override
  String correctedOn(String when) {
    return '$when کو تصحیح کی گئی: نیا اندراج دیکھیں';
  }

  @override
  String get diagnosis => 'تشخیص';

  @override
  String get notes => 'نوٹس';

  @override
  String get prescription => 'نسخہ';

  @override
  String get rating => 'ریٹنگ';

  @override
  String get rateThisVisit => 'اس معائنے کو ریٹ کریں';

  @override
  String durationDays(int days) {
    return '$days دن';
  }

  @override
  String get rate1 => 'بہت خراب';

  @override
  String get rate2 => 'خراب';

  @override
  String get rate3 => 'ٹھیک';

  @override
  String get rate4 => 'اچھا';

  @override
  String get rate5 => 'بہترین';

  @override
  String starOfFive(int star, String word) {
    return '5 میں سے $star: $word';
  }

  @override
  String get tapAStar => 'کسی ستارے پر ٹیپ کریں';

  @override
  String get commentOptional => 'تبصرہ (اختیاری)';

  @override
  String get ratingOnceNote =>
      'ہر معائنے کو صرف ایک بار ریٹ کیا جا سکتا ہے۔ آپ کا ڈاکٹر آپ کی ریٹنگ نہیں دیکھتا؛ ہسپتال اسے اپنی سروس بہتر بنانے کے لیے استعمال کرتا ہے۔';

  @override
  String get submitRating => 'ریٹنگ بھیجیں';

  @override
  String starsOutOfFive(int stars) {
    return '5 میں سے $stars ستارے';
  }

  @override
  String todayAt(String time) {
    return 'آج $time بجے';
  }

  @override
  String tomorrowAt(String time) {
    return 'کل $time بجے';
  }

  @override
  String reminderText(String patient, String when, String doctor) {
    return 'یاد دہانی: $patient کی ڈاکٹر $doctor کے ساتھ $when اپائنٹمنٹ ہے۔';
  }

  @override
  String get reminderTitle => 'اپائنٹمنٹ کی یاد دہانی';

  @override
  String get reminderChannelInfo =>
      'اپائنٹمنٹ سے 24 گھنٹے اور 2 گھنٹے پہلے یاد دہانی';

  @override
  String get findDoctor => 'ڈاکٹر تلاش کریں';

  @override
  String get findDoctorHint => 'نام یا مہارت';

  @override
  String get noDoctorsFound => 'کوئی ڈاکٹر نہیں ملا۔';

  @override
  String get onLeaveToday => 'آج چھٹی پر';

  @override
  String get createProfileFirst =>
      'پہلے \"ریکارڈ\" صفحے پر اپنی پروفائل بنائیں، پھر آپ اپائنٹمنٹ بک کر سکتے ہیں۔';

  @override
  String get appointmentBookedSeeTab =>
      'اپائنٹمنٹ بک ہو گئی۔ اسے \"اپائنٹمنٹس\" ٹیب میں دیکھیں۔';

  @override
  String licenceNo(String number) {
    return 'لائسنس نمبر $number';
  }

  @override
  String get weeklySchedule => 'ہفتہ وار اوقات';

  @override
  String get notWorking => 'چھٹی';

  @override
  String get onLeave => 'چھٹی';

  @override
  String get noWorkingDaysSet => 'کام کے دن مقرر نہیں';

  @override
  String get bookAppointment => 'اپائنٹمنٹ بک کریں';

  @override
  String daysDoctorWorks(String name) {
    return '$name کے کام کے دن';
  }

  @override
  String get noDoctorsAvailable => 'کوئی ڈاکٹر دستیاب نہیں۔';

  @override
  String get doctor => 'ڈاکٹر';

  @override
  String get reasonOptional => 'وجہ (اختیاری)';

  @override
  String get reasonHint => 'مثلاً دوبارہ معائنہ، 3 دن سے بخار';

  @override
  String get chooseDoctor => 'ڈاکٹر منتخب کریں';

  @override
  String get chooseTime => 'وقت منتخب کریں';

  @override
  String bookAt(String day, String time) {
    return '$day، $time بک کریں';
  }

  @override
  String noWorkingDaysAhead(String name, int days) {
    return 'اگلے $days دنوں میں $name کا کوئی کام کا دن نہیں۔ کوئی اور ڈاکٹر منتخب کریں۔';
  }

  @override
  String get previousWorkingDay => 'پچھلا کام کا دن';

  @override
  String get nextWorkingDay => 'اگلا کام کا دن';

  @override
  String get notWorkingThisDay => 'اس دن چھٹی ہے';

  @override
  String workingHoursSlots(String range, int minutes) {
    return 'اوقات $range · ہر اپائنٹمنٹ $minutes منٹ';
  }

  @override
  String onLeaveThisDay(String name) {
    return '$name اس دن چھٹی پر ہیں۔';
  }

  @override
  String get noFreeTimes => 'اس دن کوئی وقت خالی نہیں۔ کوئی اور دن آزمائیں۔';

  @override
  String get appointmentBooked => 'اپائنٹمنٹ بک ہو گئی';

  @override
  String get cancelAppointmentTitle => 'یہ اپائنٹمنٹ منسوخ کریں؟';

  @override
  String cancelAppointmentBody(String day, String time, String doctor) {
    return '$day، $time بجے، ڈاکٹر $doctor کے ساتھ۔ یہ وقت دوسرے مریضوں کے لیے خالی ہو جائے گا۔';
  }

  @override
  String get keepIt => 'رہنے دیں';

  @override
  String get cancelAppointment => 'اپائنٹمنٹ منسوخ کریں';

  @override
  String get appointmentCancelled => 'اپائنٹمنٹ منسوخ ہو گئی';

  @override
  String get upcoming => 'آنے والی';

  @override
  String get noUpcoming => 'کوئی آنے والی اپائنٹمنٹ نہیں۔';

  @override
  String get pastAndCancelled => 'گزشتہ اور منسوخ شدہ';

  @override
  String reasonLine(String reason) {
    return 'وجہ: $reason';
  }

  @override
  String bookedBy(String name) {
    return '$name نے بک کی';
  }

  @override
  String get cancelShort => 'منسوخ کریں';

  @override
  String get statusBooked => 'بک شدہ';

  @override
  String get statusNotAttended => 'حاضر نہیں ہوئے';

  @override
  String get statusCompleted => 'مکمل';

  @override
  String get statusCancelled => 'منسوخ';

  @override
  String get statusNoShow => 'غیر حاضر';

  @override
  String get caregiverBookHelp =>
      'جب کوئی مریض آپ کی درخواست منظور کر لے (\"مریض\" ٹیب)، تو آپ یہاں ان کی اپائنٹمنٹ بک کر سکتے ہیں۔';

  @override
  String removeCaregiverTitle(String name) {
    return '$name کو ہٹا دیں؟';
  }

  @override
  String get rejectRequestTitle => 'یہ درخواست مسترد کریں؟';

  @override
  String removeCaregiverBody(String name) {
    return '$name اب آپ کا ریکارڈ نہ دیکھ سکیں گے نہ بدل سکیں گے۔ وہ بعد میں نئی درخواست بھیج سکتے ہیں۔';
  }

  @override
  String rejectRequestBody(String name) {
    return '$name کو آپ کے ریکارڈ تک رسائی نہیں ملے گی۔';
  }

  @override
  String get reject => 'مسترد کریں';

  @override
  String get approve => 'منظور کریں';

  @override
  String caregiverApproved(String name) {
    return 'اب $name آپ کا ریکارڈ سنبھال سکتے ہیں';
  }

  @override
  String get requestRejected => 'درخواست مسترد کر دی گئی';

  @override
  String caregiverRemoved(String name) {
    return '$name کی رسائی ختم کر دی گئی';
  }

  @override
  String get letFamilyHelp => 'گھر کے کسی فرد کو اپنی مدد کرنے دیں';

  @override
  String get caregiverExplain =>
      'نگہداشت کرنے والا آپ کی جگہ آپ کا ریکارڈ دیکھ اور اپ ڈیٹ کر سکتا ہے۔ انہیں اپنی مریض آئی ڈی دیں (جو آپ کے \"ریکارڈ\" صفحے پر ہے)۔ وہ درخواست بھیجیں گے اور آپ یہاں فیصلہ کریں گے۔';

  @override
  String get requestsWaiting => 'آپ کے جواب کی منتظر درخواستیں';

  @override
  String get noNewRequests => 'کوئی نئی درخواست نہیں۔';

  @override
  String requestedOn(String date) {
    return 'درخواست کی تاریخ: $date';
  }

  @override
  String get caregiversWithAccess => 'رسائی رکھنے والے نگہداشت کنندگان';

  @override
  String get nobodyElse => 'آپ کے علاوہ کوئی آپ کا ریکارڈ نہیں دیکھ سکتا۔';

  @override
  String approvedOn(String date) {
    return 'منظوری کی تاریخ: $date';
  }

  @override
  String get requestSent => 'درخواست بھیج دی گئی۔ مریض کو اسے منظور کرنا ہوگا۔';

  @override
  String get cancelRequestTitle => 'یہ درخواست واپس لیں؟';

  @override
  String get stopManagingTitle => 'اس مریض کی دیکھ بھال بند کریں؟';

  @override
  String requestWithdrawn(String code) {
    return '$code کو بھیجی گئی آپ کی درخواست واپس لے لی جائے گی۔';
  }

  @override
  String stopManagingBody(String name) {
    return 'آپ $name کا ریکارڈ نہ دیکھ سکیں گے نہ بدل سکیں گے۔ آپ بعد میں نئی درخواست بھیج سکتے ہیں۔';
  }

  @override
  String get keep => 'رہنے دیں';

  @override
  String get cancelRequest => 'درخواست واپس لیں';

  @override
  String get stopManaging => 'دیکھ بھال بند کریں';

  @override
  String get linkPatient => 'مریض سے منسلک ہوں';

  @override
  String get noPatientsYet => 'ابھی کوئی مریض نہیں';

  @override
  String get askForPatientId =>
      'گھر کے فرد سے ان کی مریض آئی ڈی لیں (مثلاً PT-000005)، پھر \"مریض سے منسلک ہوں\" پر ٹیپ کریں۔';

  @override
  String get linkApproved => 'منظور شدہ';

  @override
  String get linkPending => 'منظوری کا انتظار';

  @override
  String get linkRejected => 'مسترد';

  @override
  String get linkRemoved => 'رسائی ختم';

  @override
  String get openRecords => 'ریکارڈ کھولیں';

  @override
  String get patientIdField => 'مریض آئی ڈی';

  @override
  String get relationshipOptional => 'آپ کا رشتہ (اختیاری)';

  @override
  String get relationshipHint => 'مثلاً بیٹا، بیٹی، نرس';

  @override
  String get sendRequest => 'درخواست بھیجیں';

  @override
  String get srvAppointmentNotFound => 'اپائنٹمنٹ نہیں ملی';

  @override
  String get srvDoctorNotFound => 'ڈاکٹر نہیں ملا';

  @override
  String get srvEnterReportTitle => 'رپورٹ کا عنوان درج کریں';

  @override
  String get srvEntryNotFound => 'اندراج نہیں ملا';

  @override
  String get srvLinkNotFound => 'درخواست نہیں ملی';

  @override
  String get srvNoPatientWithId => 'اس آئی ڈی کا کوئی مریض نہیں ملا';

  @override
  String get srvOnlyUpcomingCancel =>
      'صرف آنے والی بک شدہ اپائنٹمنٹ ہی منسوخ ہو سکتی ہے';

  @override
  String get srvPatientNotFound => 'مریض نہیں ملا';

  @override
  String get srvReportNotFound => 'رپورٹ نہیں ملی';

  @override
  String get srvSlotTaken =>
      'معذرت، یہ وقت ابھی کسی اور نے بک کر لیا۔ کوئی دوسرا وقت منتخب کریں۔';

  @override
  String get srvFileEmpty => 'فائل خالی ہے';

  @override
  String get srvPatientBusy => 'اس وقت مریض کی پہلے سے ایک اپائنٹمنٹ ہے';

  @override
  String get srvNoBookingToday =>
      'آج کوئی بک شدہ اپائنٹمنٹ نہیں جس کا معائنہ شامل کیا جائے';

  @override
  String get srvOnlyAuthorEdits =>
      'صرف وہی ڈاکٹر اس معائنے میں ترمیم کر سکتا ہے جس نے اسے لکھا';

  @override
  String get srvAlreadyEdited =>
      'اس معائنے میں پہلے ہی ترمیم ہو چکی ہے۔ صفحہ دوبارہ کھولیں اور تازہ نسخے میں ترمیم کریں';

  @override
  String get srvSameDayDoctor =>
      'اس دن اس ڈاکٹر کے ساتھ مریض کی پہلے سے ایک اپائنٹمنٹ ہے';

  @override
  String get srvRateOriginal =>
      'یہ اندراج ایک تصحیح ہے۔ اصل معائنے کو ریٹ کریں۔';

  @override
  String get srvNotBookable => 'یہ وقت بکنگ کے لیے دستیاب نہیں';

  @override
  String get srvLinkInvalid => 'یہ لنک درست نہیں یا اس کی میعاد ختم ہو چکی ہے';

  @override
  String get srvLinkChanged =>
      'اس دوران یہ درخواست بدل چکی ہے۔ براہِ کرم صفحہ دوبارہ لوڈ کریں۔';

  @override
  String get srvPatientNoApp =>
      'یہ مریض ایپ استعمال نہیں کرتا، اس لیے درخواست منظور نہیں کر سکتا';

  @override
  String get srvRecordArchived =>
      'یہ ریکارڈ آرکائیو ہو چکا ہے۔ تبدیلی کے لیے اسے بحال کریں۔';

  @override
  String get srvVisitNotFound => 'معائنہ نہیں ملا';

  @override
  String get srvLinkExists =>
      'اس مریض کے ساتھ آپ کی درخواست پہلے سے زیرِ غور یا منظور شدہ ہے';

  @override
  String get srvNoAccessPatient => 'آپ کو اس مریض تک رسائی نہیں ہے';

  @override
  String get srvAlreadyRated => 'آپ اس معائنے کو پہلے ہی ریٹ کر چکے ہیں';

  @override
  String get srvNoProfileYet => 'آپ نے ابھی اپنی پروفائل نہیں بنائی';

  @override
  String get srvProfileExists => 'آپ کی پروفائل پہلے سے موجود ہے';

  @override
  String srvChooseDayAhead(int days) {
    return 'آج سے اگلے $days دنوں کے اندر کوئی دن منتخب کریں';
  }

  @override
  String staffCreated(String role, String name) {
    return '$name کے لیے $role کا اکاؤنٹ بن گیا';
  }

  @override
  String get changesSaved => 'تبدیلیاں محفوظ ہو گئیں';

  @override
  String deactivateTitle(String name) {
    return '$name کو غیر فعال کریں؟';
  }

  @override
  String activateTitle(String name) {
    return '$name کو فعال کریں؟';
  }

  @override
  String deactivateBody(String name) {
    return '$name لاگ آؤٹ ہو جائیں گے اور لاگ اِن نہیں کر سکیں گے۔ ان کا درج کیا ہوا کچھ بھی حذف نہیں ہوگا، اور آپ بعد میں اکاؤنٹ دوبارہ فعال کر سکتے ہیں۔';
  }

  @override
  String deactivateDoctorAppointments(int count) {
    return 'اس ڈاکٹر کی $count آنے والی اپائنٹمنٹس ہیں۔ یہ اپائنٹمنٹس کے حصے میں نظر آئیں گی، جہاں آپ انہیں منسوخ کر سکتے ہیں یا کسی اور ڈاکٹر کو دے سکتے ہیں۔';
  }

  @override
  String activateBody(String name) {
    return '$name دوبارہ لاگ اِن کر سکیں گے۔';
  }

  @override
  String get deactivate => 'غیر فعال کریں';

  @override
  String get activate => 'فعال کریں';

  @override
  String isDeactivated(String name) {
    return '$name غیر فعال ہو گئے';
  }

  @override
  String isActiveAgain(String name) {
    return '$name دوبارہ فعال ہو گئے';
  }

  @override
  String hoursSaved(String name) {
    return '$name کے کام کے اوقات محفوظ ہو گئے۔ ان سے باہر کی بکنگز اپائنٹمنٹس کے حصے میں نظر آئیں گی۔';
  }

  @override
  String staffPasswordSet(String name) {
    return '$name کے لیے نیا پاس ورڈ سیٹ ہو گیا۔ یہ انہیں خود دیں۔';
  }

  @override
  String get addStaff => 'عملہ شامل کریں';

  @override
  String get searchStaff => 'عملہ تلاش کریں';

  @override
  String get searchStaffHint => 'نام، ای میل یا فون';

  @override
  String get filterAll => 'سب';

  @override
  String get staffDoctors => 'ڈاکٹرز';

  @override
  String get staffReceptionists => 'ریسپشنسٹ';

  @override
  String get noStaffFound => 'عملے کا کوئی اکاؤنٹ نہیں ملا۔';

  @override
  String upcomingCount(int count) {
    return '$count آنے والی';
  }

  @override
  String get deactivatedTag => 'غیر فعال';

  @override
  String get workingHours => 'کام کے اوقات';

  @override
  String get leave => 'چھٹی';

  @override
  String get setNewPassword => 'نیا پاس ورڈ سیٹ کریں';

  @override
  String get addStaffAccount => 'عملے کا اکاؤنٹ بنائیں';

  @override
  String get enterEmailOrPhoneStaff => 'ای میل یا فون نمبر درج کریں';

  @override
  String get specialization => 'شعبہ (اسپیشلائزیشن)';

  @override
  String get specializationHint => 'مثلاً جنرل فزیشن، امراضِ قلب';

  @override
  String get enterSpecialization => 'شعبہ درج کریں';

  @override
  String get licenceNumber => 'لائسنس نمبر (PMDC)';

  @override
  String get enterLicence => 'لائسنس نمبر درج کریں';

  @override
  String get firstPassword => 'پہلا پاس ورڈ';

  @override
  String get firstPasswordHelp => 'یہ متعلقہ شخص کو دیں۔ کم از کم 8 حروف۔';

  @override
  String newPasswordFor(String name) {
    return '$name کے لیے نیا پاس ورڈ';
  }

  @override
  String get newPasswordHelp =>
      'کم از کم 8 حروف۔ اس سے اکاؤنٹ کا لاک بھی کھل جاتا ہے۔';

  @override
  String get setPassword => 'پاس ورڈ سیٹ کریں';

  @override
  String startsAt(String day) {
    return '$day: شروع ہونے کا وقت';
  }

  @override
  String endsAt(String day) {
    return '$day: ختم ہونے کا وقت';
  }

  @override
  String endAfterStart(String day) {
    return '$day: ختم ہونے کا وقت شروع ہونے کے وقت کے بعد ہونا چاہیے۔';
  }

  @override
  String workingHoursFor(String name) {
    return 'کام کے اوقات: $name';
  }

  @override
  String get workingHoursHelp =>
      'مریض ان اوقات میں 30 منٹ کی اپائنٹمنٹ بک کر سکتے ہیں۔ پہلے سے کی گئی بکنگز تبدیل نہیں ہوتیں؛ نئے اوقات سے باہر والی بکنگز اپائنٹمنٹس کے حصے میں نظر آئیں گی۔';

  @override
  String get saveWorkingHours => 'کام کے اوقات محفوظ کریں';

  @override
  String daysAway(String name) {
    return '$name کی غیر حاضری کے دن';
  }

  @override
  String get leaveAdded =>
      'چھٹی شامل ہو گئی۔ ان دنوں کی بکنگز کے لیے اپائنٹمنٹس دیکھیں۔';

  @override
  String get removeLeaveTitle => 'یہ چھٹی ختم کریں؟';

  @override
  String removeLeaveBody(String name, String dates) {
    return '$dates کو $name دوبارہ بک کیے جا سکیں گے۔';
  }

  @override
  String get leaveRemoved => 'چھٹی ختم کر دی گئی';

  @override
  String leaveFor(String name) {
    return 'چھٹی: $name';
  }

  @override
  String get addLeave => 'چھٹی شامل کریں';

  @override
  String get noLeavePlanned => 'کوئی چھٹی طے نہیں۔';

  @override
  String get leaveReasonHint => 'مثلاً بیماری، کانفرنس';

  @override
  String get leaveReasonHelp => 'وجہ صرف ایڈمن دیکھ سکتے ہیں۔';

  @override
  String adminPasswordSet(String name) {
    return '$name کے لیے نیا پاس ورڈ سیٹ ہو گیا۔ یہ انہیں صرف شناخت کی تصدیق کے بعد دیں۔';
  }

  @override
  String archiveRecordTitle(String name) {
    return '$name کا ریکارڈ آرکائیو کریں؟';
  }

  @override
  String get archiveNothingDeleted =>
      'کچھ بھی حذف نہیں ہوگا۔ ریکارڈ ایڈمن کے سوا سب سے چھپ جائے گا اور اس میں تبدیلی نہیں ہو سکے گی۔';

  @override
  String get archiveNoLogin => 'مریض لاگ اِن نہیں کر سکے گا۔';

  @override
  String archiveCancelsAppointments(int count) {
    return 'ان کی $count آنے والی اپائنٹمنٹس منسوخ ہو جائیں گی۔';
  }

  @override
  String get archiveCanRestore => 'آپ بعد میں ریکارڈ بحال کر سکتے ہیں۔';

  @override
  String get archive => 'آرکائیو کریں';

  @override
  String recordArchived(String name) {
    return '$name کا ریکارڈ آرکائیو ہو گیا۔';
  }

  @override
  String recordArchivedCancelled(String name, int count) {
    return '$name کا ریکارڈ آرکائیو ہو گیا اور $count اپائنٹمنٹس منسوخ ہو گئیں۔';
  }

  @override
  String recordRestored(String name) {
    return '$name کا ریکارڈ بحال ہو گیا۔ منسوخ شدہ اپائنٹمنٹس منسوخ ہی رہیں گی۔';
  }

  @override
  String recordRestoredLogin(String name) {
    return '$name کا ریکارڈ بحال ہو گیا اور وہ دوبارہ لاگ اِن کر سکتے ہیں۔ منسوخ شدہ اپائنٹمنٹس منسوخ ہی رہیں گی۔';
  }

  @override
  String get searchCaregivers => 'نگہداشت کرنے والے تلاش کریں';

  @override
  String get searchPatients => 'مریض تلاش کریں';

  @override
  String get searchPatientsHintAdmin => 'مریض آئی ڈی، نام، فون یا ای میل';

  @override
  String get viewArchived => 'آرکائیو شدہ';

  @override
  String get noPatientsFound => 'کوئی مریض نہیں ملا۔';

  @override
  String get noArchivedRecords => 'کوئی آرکائیو شدہ ریکارڈ نہیں۔';

  @override
  String get noCaregiverAccounts =>
      'نگہداشت کرنے والوں کا کوئی اکاؤنٹ نہیں ملا۔';

  @override
  String get walkInNoApp => 'واک اِن، ایپ اکاؤنٹ نہیں';

  @override
  String get archivedTag => 'آرکائیو شدہ';

  @override
  String get openRecord => 'ریکارڈ کھولیں';

  @override
  String get restoreRecord => 'ریکارڈ بحال کریں';

  @override
  String get archiveRecord => 'ریکارڈ آرکائیو کریں';

  @override
  String caregiverOf(int count) {
    return '$count مریضوں کی نگہداشت';
  }

  @override
  String adminCancelBody(
    String patient,
    String code,
    String doctor,
    String when,
  ) {
    return '$patient ($code)، ڈاکٹر $doctor کے ساتھ، $when۔ یہ وقت خالی ہو جائے گا، مریض کو ای میل سے اطلاع دی جائے گی اور وہ دوبارہ بک کر سکتا ہے۔';
  }

  @override
  String movedTo(String name) {
    return 'ڈاکٹر $name کو منتقل کر دی گئی۔ مریض کو نئے ڈاکٹر کے نام سے یاد دہانی ملے گی۔';
  }

  @override
  String get needAttention => 'توجہ طلب اپائنٹمنٹس';

  @override
  String get needAttentionHelp =>
      'آنے والی بکنگز جن کا ڈاکٹر چھٹی پر ہے، غیر فعال ہے یا اب اس وقت کام نہیں کرتا۔';

  @override
  String get nothingToDo =>
      'کچھ کرنے کی ضرورت نہیں: ہر بکنگ برقرار رہ سکتی ہے۔';

  @override
  String patientWithDoctor(String patient, String code, String doctor) {
    return '$patient ($code)، ڈاکٹر $doctor کے ساتھ';
  }

  @override
  String get moveToAnotherDoctor => 'دوسرے ڈاکٹر کو منتقل کریں';

  @override
  String moveDialogIntro(String patient, String day, String time) {
    return '$patient، $day کو $time بجے۔ وقت وہی، ڈاکٹر نیا۔';
  }

  @override
  String get noOtherDoctorFree =>
      'اس وقت کوئی اور ڈاکٹر فارغ نہیں۔ اس کے بجائے اپائنٹمنٹ منسوخ کریں تاکہ مریض کوئی اور وقت بک کر سکے۔';

  @override
  String sameAsBefore(String specialization) {
    return '$specialization (پہلے والا شعبہ)';
  }

  @override
  String get move => 'منتقل کریں';

  @override
  String get avgPerDoctor => 'ہر ڈاکٹر کی اوسط ریٹنگ';

  @override
  String get noDoctorsYet => 'ابھی کوئی ڈاکٹر نہیں۔';

  @override
  String get allRatings => 'تمام ریٹنگز';

  @override
  String ratingsFor(String name) {
    return 'ڈاکٹر $name کی ریٹنگز';
  }

  @override
  String get showAll => 'سب دکھائیں';

  @override
  String get noRatingsYet => 'ابھی کوئی ریٹنگ نہیں۔';

  @override
  String get noRatings => 'کوئی ریٹنگ نہیں';

  @override
  String ratingsCount(int count) {
    return '$count ریٹنگز';
  }

  @override
  String feedbackVisitLine(
    String patient,
    String code,
    String date,
    String doctor,
  ) {
    return '$patient ($code) · $date کو ڈاکٹر $doctor سے معائنہ';
  }

  @override
  String get srvDoctorDeactivated => 'ڈاکٹر کا اکاؤنٹ غیر فعال ہے';

  @override
  String get srvDoctorOnLeave => 'ڈاکٹر اس دن چھٹی پر ہیں';

  @override
  String get srvOutsideHours => 'ڈاکٹر کے کام کے اوقات سے باہر';

  @override
  String get srvStaffNotFound => 'عملے کا اکاؤنٹ نہیں ملا';

  @override
  String get srvAlreadyArchived => 'یہ ریکارڈ پہلے ہی آرکائیو ہو چکا ہے';

  @override
  String get srvNotArchived => 'یہ ریکارڈ آرکائیو نہیں ہے';

  @override
  String get srvDoctorNotWorking => 'یہ ڈاکٹر اس وقت کام نہیں کرتے';

  @override
  String get srvDoctorBusy => 'اس ڈاکٹر کی اس وقت پہلے سے اپائنٹمنٹ ہے';

  @override
  String get srvAlreadyDoctor => 'یہی پہلے سے ڈاکٹر ہیں';

  @override
  String get srvNoUpcomingBooking =>
      'اس آئی ڈی کی کوئی آنے والی اپائنٹمنٹ نہیں';

  @override
  String get srvLeaveNotFound => 'چھٹی نہیں ملی';

  @override
  String get srvLeaveOver => 'یہ چھٹی پہلے ہی ختم ہو چکی ہے';

  @override
  String get srvLicenceTaken => 'یہ لائسنس نمبر پہلے ہی کسی اور ڈاکٹر کا ہے';

  @override
  String get srvDoctorNeedsDetails =>
      'ڈاکٹر کے لیے شعبہ اور لائسنس نمبر ضروری ہیں';

  @override
  String get srvCompleteDoctorFirst =>
      'پہلے اس ڈاکٹر کا شعبہ اور لائسنس مکمل کریں (ترمیم)۔';

  @override
  String get srvDayOnce => 'ہر دن صرف ایک بار آ سکتا ہے';

  @override
  String get srvAccountNotFound =>
      'مریض یا نگہداشت کرنے والے کا اکاؤنٹ نہیں ملا';

  @override
  String get srvOnlyOwnWalkIns =>
      'آپ صرف اپنے رجسٹر کیے ہوئے واک اِن مریضوں میں ترمیم کر سکتے ہیں';

  @override
  String get srvDoctorProfileIncomplete =>
      'آپ کی ڈاکٹر پروفائل نامکمل ہے۔ ایڈمن سے مکمل کروائیں۔';

  @override
  String get srvCorrectedVisitMissing =>
      'اس مریض کا وہ معائنہ نہیں ملا جس کی درستی کرنی ہے';

  @override
  String get srvConditionsNotPatients =>
      'منسلک کی گئی کچھ بیماریاں اس مریض کی نہیں ہیں';

  @override
  String get srvMayBeRegistered => 'ہو سکتا ہے یہ مریض پہلے سے رجسٹرڈ ہو';

  @override
  String get srvMedicineMatchesAllergy =>
      'تجویز کردہ دوا ایک درج شدہ الرجی سے ملتی ہے';

  @override
  String get logUser => 'صارف';

  @override
  String get logUserHint => 'نام یا ای میل';

  @override
  String get logPatient => 'مریض';

  @override
  String get logPatientHint => 'مریض آئی ڈی یا نام';

  @override
  String get onlyRefused => 'صرف رد شدہ کوششیں';

  @override
  String userChip(String label) {
    return 'صارف: $label';
  }

  @override
  String patientChip(String label) {
    return 'مریض: $label';
  }

  @override
  String get noLogMatch => 'کوئی لاگ اندراج نہیں ملا۔';

  @override
  String get loadMore => 'مزید دکھائیں';

  @override
  String get endOfLog => 'لاگ ختم';

  @override
  String get logWhen => 'کب';

  @override
  String get logWho => 'کون';

  @override
  String get logWhat => 'کیا';

  @override
  String get logDetails => 'تفصیل';

  @override
  String get logIp => 'آئی پی ایڈریس';

  @override
  String get logCode => 'کوڈ';

  @override
  String get onlyThisUser => 'صرف یہ صارف';

  @override
  String get onlyThisPatient => 'صرف یہ مریض';

  @override
  String savedChangesFor(String name) {
    return '$name کی تبدیلیاں محفوظ ہو گئیں';
  }

  @override
  String appointmentsFor(String name) {
    return 'اپائنٹمنٹس: $name';
  }

  @override
  String get patientRegistered => 'مریض رجسٹر ہو گیا';

  @override
  String get copy => 'کاپی کریں';

  @override
  String get patientIdCopied => 'مریض آئی ڈی کاپی ہو گئی';

  @override
  String get giveIdToPatient => 'یہ آئی ڈی مریض کو آئندہ آنے کے لیے دیں۔';

  @override
  String dobLine(String date, String info) {
    return 'تاریخِ پیدائش: $date ($info)';
  }

  @override
  String emailLine(String email) {
    return 'ای میل: $email';
  }

  @override
  String addressLine(String address) {
    return 'پتہ: $address';
  }

  @override
  String get usesApp => 'ایپ استعمال کرتے ہیں';

  @override
  String get walkInPatientNoApp => 'واک اِن مریض (ایپ اکاؤنٹ نہیں)';

  @override
  String registeredByOn(String name, String when) {
    return '$when کو $name نے رجسٹر کیا';
  }

  @override
  String get close => 'بند کریں';

  @override
  String get registerWalkIn => 'واک اِن رجسٹر کریں';

  @override
  String get findPatientToBook => 'جس مریض کے لیے بک کرنا ہے اسے تلاش کریں';

  @override
  String get searchPatientHintPhone => 'مریض آئی ڈی، نام یا فون نمبر';

  @override
  String get clear => 'صاف کریں';

  @override
  String get noPatientsRegistered => 'ابھی کوئی مریض رجسٹر نہیں۔';

  @override
  String get noPatientFoundWalkIn =>
      'کوئی مریض نہیں ملا۔ ہجے چیک کریں، یا انہیں واک اِن کے طور پر رجسٹر کریں۔';

  @override
  String get recentlyRegistered => 'حال ہی میں رجسٹر ہوئے';

  @override
  String foundCount(int count) {
    return '$count ملے';
  }

  @override
  String get walkIn => 'واک اِن';

  @override
  String get previousDay => 'پچھلا دن';

  @override
  String get nextDay => 'اگلا دن';

  @override
  String get noAppointmentsDay => 'اس دن کوئی اپائنٹمنٹ نہیں۔';

  @override
  String get searchMyPatients => 'اپنے مریض تلاش کریں';

  @override
  String get noPatientsDoctor =>
      'ابھی کوئی مریض نہیں۔ مریض یہاں اس وقت نظر آئے گا جب وہ آپ کے ساتھ اپائنٹمنٹ بک کرے گا۔';

  @override
  String get noPatientMatch => 'آپ کا کوئی مریض اس تلاش سے نہیں ملتا۔';

  @override
  String get allergyWarning => 'الرجی کی وارننگ';

  @override
  String matchesAllergy(String medicine, String allergen) {
    return '$medicine درج شدہ الرجی \"$allergen\" سے ملتی ہے';
  }

  @override
  String severityLine(String severity) {
    return 'شدت: $severity';
  }

  @override
  String reactionLine(String reaction) {
    return 'ردِعمل: $reaction';
  }

  @override
  String get allergyWarningHelp =>
      'نسخہ بدلنے کے لیے واپس جائیں، یا اگر آپ کو یقین ہے تو پھر بھی محفوظ کریں۔ اس طرح محفوظ کرنا سرگرمی کی تاریخ میں درج ہوتا ہے۔';

  @override
  String get saveAnyway => 'پھر بھی محفوظ کریں';

  @override
  String visitField(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'medicine': 'دوا کا نام',
      'dosage': 'خوراک',
      'frequency': 'کتنی بار',
      'diagnosis': 'تشخیص',
      'other': 'قدر',
    });
    return '$_temp0';
  }

  @override
  String medicineNumber(int number) {
    return 'دوا $number';
  }

  @override
  String get removeMedicine => 'دوا ہٹائیں';

  @override
  String get howOftenHint => 'دن میں دو بار';

  @override
  String get daysLabel => 'دن';

  @override
  String get daysRange => '1 سے 3650';

  @override
  String get instructionsLabel => 'ہدایات';

  @override
  String get instructionsHint => 'کھانے کے بعد';

  @override
  String get newVisit => 'نیا معائنہ';

  @override
  String get correctVisit => 'معائنے کی درستی';

  @override
  String get noRecordedAllergies => 'کوئی الرجی درج نہیں';

  @override
  String correctingVisitOn(String when) {
    return '$when کے معائنے کی درستی';
  }

  @override
  String get correctingHelp =>
      'اصل معائنہ جوں کا توں رہتا ہے۔ یہ نیا اندراج اس کے ساتھ محفوظ ہوتا ہے اور اس کی درستی کے طور پر نشان زد ہوتا ہے۔';

  @override
  String get relatedConditions => 'متعلقہ بیماریاں';

  @override
  String get noLongTermConditions => 'مریض کی کوئی طویل مدتی بیماری درج نہیں۔';

  @override
  String get addMedicine => 'دوا شامل کریں';

  @override
  String get saveVisit => 'معائنہ محفوظ کریں';

  @override
  String get visitsPermanent =>
      'محفوظ شدہ معائنوں میں نہ ترمیم ہو سکتی ہے نہ انہیں حذف کیا جا سکتا ہے۔ غلطیاں درستی شامل کر کے ٹھیک کی جاتی ہیں۔';

  @override
  String greetingMorning(String name) {
    return 'صبح بخیر، $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'سہ پہر بخیر، $name';
  }

  @override
  String greetingEvening(String name) {
    return 'شام بخیر، $name';
  }

  @override
  String get patientIdCaption => 'مریض آئی ڈی';

  @override
  String get nextAppointmentCaption => 'اگلی اپائنٹمنٹ';

  @override
  String get healthSummary => 'صحت کا خلاصہ';

  @override
  String get personalDetails => 'ذاتی تفصیلات';

  @override
  String get statConditions => 'بیماریاں';

  @override
  String get statAllergies => 'الرجیاں';

  @override
  String get statMedicines => 'ادویات';

  @override
  String allergicTo(String list) {
    return 'الرجی: $list';
  }

  @override
  String get noKnownAllergies => 'کوئی معلوم الرجی نہیں';

  @override
  String get verifyEmailTitle => 'اپنی ای میل کی تصدیق کریں';

  @override
  String verifyEmailSubtitle(String email) {
    return 'ہم نے $email پر 6 ہندسوں کا کوڈ بھیجا ہے۔ اسے نیچے درج کریں۔ یہ کوڈ 10 منٹ تک کارآمد ہے۔';
  }

  @override
  String get verifyButton => 'تصدیق کریں';

  @override
  String get resendCode => 'کوڈ دوبارہ بھیجیں';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds سیکنڈ بعد کوڈ دوبارہ بھیجیں';
  }

  @override
  String get emailVerifiedTitle => 'ای میل کی تصدیق ہو گئی';

  @override
  String get srvVerifyEmailFirst =>
      'پہلے اپنی ای میل کی تصدیق کریں۔ ہمارا بھیجا ہوا کوڈ درج کریں۔';

  @override
  String get srvEmailVerified =>
      'آپ کی ای میل کی تصدیق ہو گئی۔ اب آپ لاگ اِن کر سکتے ہیں۔';

  @override
  String get srvVerifyCodeResent =>
      'اگر یہ ای میل تصدیق کی منتظر ہے تو ہم نے اس پر 6 ہندسوں کا نیا کوڈ بھیج دیا ہے۔ یہ 10 منٹ تک کارآمد ہے۔';

  @override
  String get tabToday => 'آج';

  @override
  String get tabNeedsAttention => 'توجہ طلب';

  @override
  String get todaysAppointments => 'آج کی اپائنٹمنٹس';

  @override
  String get todaysAppointmentsHelp =>
      'آج کی تمام اپائنٹمنٹس، وقت کی ترتیب سے۔ آنے والی بک شدہ اپائنٹمنٹس منسوخ کی جا سکتی ہیں۔';

  @override
  String get noAppointmentsToday => 'آج کوئی اپائنٹمنٹ نہیں۔';

  @override
  String get caregiverAccess => 'مریض اور رسائی';

  @override
  String caregiverAccessTitle(String name) {
    return '$name کے مریض';
  }

  @override
  String get noCaregiverLinks =>
      'یہ نگہبان کسی مریض کو نہیں سنبھالتا اور اس کی کوئی زیرِ التوا درخواست نہیں۔';

  @override
  String get removeAccess => 'رسائی ختم کریں';

  @override
  String get removeAccessTitle => 'نگہبان کی رسائی ختم کریں؟';

  @override
  String removeAccessBody(String caregiver, String patient, String code) {
    return '$caregiver اب $patient ($code) کا ریکارڈ نہیں کھول سکے گا۔ کچھ بھی حذف نہیں ہوگا، اور نگہبان بعد میں نئی درخواست بھیج سکتا ہے۔';
  }

  @override
  String get accessRemoved => 'نگہبان کی رسائی ختم کر دی گئی';

  @override
  String get srvNoCaregiverLink =>
      'یہ نگہبان لنک اب فعال نہیں۔ براہِ کرم دوبارہ لوڈ کریں۔';

  @override
  String get change => 'تبدیل کریں';

  @override
  String get changeLoginEmail => 'لاگ اِن ای میل تبدیل کریں';

  @override
  String get changeLoginEmailHelp =>
      'اپنی نئی ای میل اور موجودہ پاس ورڈ درج کریں۔ ہم نئی ای میل پر 6 ہندسوں کا کوڈ بھیجیں گے؛ آپ کا لاگ اِن صرف کوڈ درج کرنے کے بعد تبدیل ہوگا۔';

  @override
  String get newEmail => 'نئی ای میل';

  @override
  String get currentPassword => 'موجودہ پاس ورڈ';

  @override
  String loginEmailChanged(String email) {
    return 'آپ کی لاگ اِن ای میل اب $email ہے';
  }

  @override
  String get changeLoginPhone => 'لاگ اِن فون تبدیل کریں';

  @override
  String get changeLoginPhoneHelp =>
      'اپنا نیا فون نمبر اور موجودہ پاس ورڈ درج کریں۔ اب سے آپ نئے نمبر سے لاگ اِن کریں گے۔';

  @override
  String loginPhoneChanged(String phone) {
    return 'آپ کا لاگ اِن فون اب $phone ہے';
  }

  @override
  String adminChangeEmailHelp(String name, String current) {
    return '$name کے لیے نئی لاگ اِن ای میل (ابھی: $current)۔ یہ صرف ان کی شناخت کی تصدیق کے بعد کریں۔ پرانی ای میل پر تبدیلی کی اطلاع بھیجی جائے گی۔';
  }

  @override
  String adminEmailSet(String name) {
    return '$name اب نئی ای میل سے لاگ اِن کریں گے';
  }

  @override
  String get loginEmailLockedHelp =>
      'یہ لاگ اِن ای میل ہے۔ مریض اسے پروفائل > تبدیل کریں (کوڈ کے ساتھ) سے بدلتا ہے، یا ایڈمن بدلتا ہے۔';

  @override
  String get srvWrongCurrentPassword => 'آپ کا موجودہ پاس ورڈ غلط ہے۔';

  @override
  String get srvAlreadyYourEmail => 'یہ پہلے سے آپ کی ای میل ہے۔';

  @override
  String get srvAlreadyYourPhone => 'یہ پہلے سے آپ کا فون نمبر ہے۔';

  @override
  String get srvWaitForNewCode => 'نیا کوڈ مانگنے سے پہلے ایک منٹ انتظار کریں۔';

  @override
  String srvChangeCodeSent(String email) {
    return 'ہم نے $email پر 6 ہندسوں کا کوڈ بھیج دیا ہے۔ یہ 10 منٹ تک کارآمد ہے۔';
  }

  @override
  String caregiverSaved(String name) {
    return '$name کی تفصیلات محفوظ ہو گئیں';
  }

  @override
  String get caregiverDeactivateNote =>
      'ان کے مریضوں سے لنک باقی رہیں گے، لیکن اکاؤنٹ غیر فعال ہونے تک استعمال نہیں ہو سکیں گے۔';

  @override
  String get srvNeedsPhone =>
      'یہ اکاؤنٹ فون سے لاگ اِن ہوتا ہے، اس لیے اسے فون نمبر کی ضرورت ہے۔';
}
