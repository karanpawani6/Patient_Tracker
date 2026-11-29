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
  String get navCaregivers => 'نگہداشت کرنے والے';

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
}
