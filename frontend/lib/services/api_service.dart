import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../config.dart';
import '../l10n/l10n.dart';
import '../models/activity.dart';
import '../models/admin_accounts.dart';
import '../models/appointment.dart';
import '../models/caregiver_link.dart';
import '../models/doctor.dart';
import '../models/log_entry.dart';
import '../models/feedback.dart';
import '../models/patient.dart';
import '../models/patient_summary.dart';
import '../models/report.dart';
import '../models/staff.dart';
import '../models/user.dart';
import '../models/visit.dart';
import '../utils/dates.dart';

/// An error from the API, already turned into a message we can show the user.
class ApiException implements Exception {
  /// HTTP status code (401, 409, ...). Null when the server was not reached.
  final int? statusCode;
  final String message;

  /// The server's own English text, untranslated, for code that has to
  /// recognise one particular answer (e.g. [ApiService.emailNotVerified]).
  final String? serverDetail;

  const ApiException(this.message, {this.statusCode, this.serverDetail});

  @override
  String toString() => message;
}

/// POST /patients answered "this patient may already be registered"
/// (FR-10). Nothing was saved; [matches] are the existing patients.
class DuplicatePatientException implements Exception {
  final String message;
  final List<PatientSummary> matches;
  const DuplicatePatientException(this.message, this.matches);
}

/// POST /patients/{id}/visits answered "a medicine matches an allergy"
/// (FR-16). Nothing was saved; send again with the warning acknowledged.
class AllergyWarningException implements Exception {
  final String message;
  final List<AllergyWarning> warnings;
  const AllergyWarningException(this.message, this.warnings);
}

/// What a successful login gives back: the token and the user.
class LoginResult {
  final String token;
  final User user;
  const LoginResult(this.token, this.user);
}

/// The only place in the app that talks to the backend.
/// Screens never use Dio directly; they call methods here.
class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  /// The current login token, kept in memory while the app runs.
  String? _token;

  /// Called when the server rejects our token (401). AuthProvider sets this
  /// so it can log the user out.
  void Function()? onUnauthorized;

  ApiService() {
    // An interceptor runs for every request and every error, so we write
    // this logic once instead of in each method.
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Attach "Authorization: Bearer <token>" when we are logged in.
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          // 401 on a request that carried a token means the token expired or
          // the account was deactivated. (A 401 from /auth/login carries no
          // token: that is just a wrong password, not a logout.)
          final sentToken = error.requestOptions.headers.containsKey(
            'Authorization',
          );
          if (error.response?.statusCode == 401 && sentToken) {
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  void setToken(String? token) => _token = token;

  /// GET /health: used to check the backend is reachable.
  Future<bool> checkHealth() async {
    try {
      final response = await _dio.get('/health');
      return response.data['status'] == 'ok';
    } on DioException {
      return false;
    }
  }

  /// POST /auth/register (FR-01). Returns the new user.
  Future<User> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'password': password,
          'role': role,
        },
      );
      return User.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// POST /auth/login (FR-02). Returns the token and the user.
  Future<LoginResult> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'identifier': identifier, 'password': password},
      );
      final data = response.data as Map<String, dynamic>;
      return LoginResult(
        data['access_token'] as String,
        User.fromJson(data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// PUT /auth/me/preferences: the user's language ('en' or 'ur') and
  /// text size (NFR-13, NFR-14).
  Future<User> updatePreferences({
    required String language,
    required double textScale,
  }) async {
    final data = await _send('PUT', '/auth/me/preferences', {
      'preferred_language': language,
      'text_scale': textScale,
    });
    return User.fromJson(data as Map<String, dynamic>);
  }

  /// GET /auth/me: who does the current token belong to?
  Future<User> getMe() async {
    try {
      final response = await _dio.get('/auth/me');
      return User.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// What /auth/login answers (403) for an account whose email code was
  /// never entered. The login screen then opens the code screen.
  static const emailNotVerified =
      'Please verify your email first. Enter the code we sent to it';

  /// POST /auth/verify-email: the 6-digit code emailed at signup.
  Future<String> verifyEmail({
    required String email,
    required String code,
  }) async {
    final data = await _send('POST', '/auth/verify-email', {
      'email': email,
      'code': code,
    });
    return (data as Map)['message'] as String;
  }

  /// POST /auth/resend-verification: a new signup code (at most one a
  /// minute). The reply is the same whether or not the email is known.
  Future<String> resendVerification(String email) async {
    final data = await _send('POST', '/auth/resend-verification', {
      'email': email,
    });
    return (data as Map)['message'] as String;
  }

  /// POST /auth/me/change-email: checks the password and emails a code to
  /// the new address. Returns the server's message.
  Future<String> requestEmailChange({
    required String newEmail,
    required String password,
  }) async {
    final data = await _send('POST', '/auth/me/change-email', {
      'new_email': newEmail,
      'password': password,
    });
    return (data as Map)['message'] as String;
  }

  /// POST /auth/me/confirm-email: the code from the new address. Returns
  /// the user with the new login email.
  Future<User> confirmEmailChange(String code) async {
    final data = await _send('POST', '/auth/me/confirm-email', {'code': code});
    return User.fromJson(data as Map<String, dynamic>);
  }

  /// POST /auth/me/change-phone: a new login phone, with the password.
  Future<User> changePhone({
    required String newPhone,
    required String password,
  }) async {
    final data = await _send('POST', '/auth/me/change-phone', {
      'new_phone': newPhone,
      'password': password,
    });
    return User.fromJson(data as Map<String, dynamic>);
  }

  /// POST /admin/accounts/{id}/email: the admin sets a new login email.
  Future<void> setAccountEmail(int userId, String email) =>
      _send('POST', '/admin/accounts/$userId/email', {'email': email});

  /// POST /auth/forgot-password: email a 6-digit code. The reply is the
  /// same whether or not the email has an account.
  Future<String> forgotPassword(String email) async {
    final data = await _send('POST', '/auth/forgot-password', {'email': email});
    return (data as Map)['message'] as String;
  }

  /// POST /auth/reset-password: the code from the email and a new password.
  Future<String> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final data = await _send('POST', '/auth/reset-password', {
      'email': email,
      'code': code,
      'new_password': newPassword,
    });
    return (data as Map)['message'] as String;
  }

  // ---------------- patient records (Step 5) ----------------

  /// GET /patients/me: the logged-in patient's own record.
  /// Returns null when they have not created their profile yet.
  Future<PatientRecord?> getMyRecord() async {
    try {
      final response = await _dio.get('/patients/me');
      return PatientRecord.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw _toApiException(e);
    }
  }

  /// GET /patients/{id}: any record the user may open (NFR-03).
  Future<PatientRecord> getRecord(int patientId) async {
    final data = await _send('GET', '/patients/$patientId');
    return PatientRecord.fromJson(data as Map<String, dynamic>);
  }

  /// POST /patients/me (FR-05, FR-09): a patient creates their profile once.
  Future<PatientProfile> createMyProfile(Map<String, dynamic> profile) async {
    final data = await _send('POST', '/patients/me', profile);
    return PatientProfile.fromJson(data as Map<String, dynamic>);
  }

  /// PUT /patients/{id}: update the profile fields.
  Future<PatientProfile> updateProfile(
    int patientId,
    Map<String, dynamic> profile,
  ) async {
    final data = await _send('PUT', '/patients/$patientId', profile);
    return PatientProfile.fromJson(data as Map<String, dynamic>);
  }

  /// POST /patients/{id}/{section}: add a condition, allergy or medication.
  Future<void> addEntry(
    int patientId,
    RecordSection section,
    Map<String, dynamic> values,
  ) => _send('POST', '/patients/$patientId/${section.name}', values);

  /// PUT /patients/{id}/{section}/{entryId}: edit an entry.
  Future<void> editEntry(
    int patientId,
    RecordSection section,
    int entryId,
    Map<String, dynamic> values,
  ) => _send('PUT', '/patients/$patientId/${section.name}/$entryId', values);

  /// DELETE /patients/{id}/{section}/{entryId}: archive an entry. The
  /// backend keeps the row and only hides it (FR-27).
  Future<void> archiveEntry(
    int patientId,
    RecordSection section,
    int entryId,
  ) => _send('DELETE', '/patients/$patientId/${section.name}/$entryId');

  // ---------------- reports (Step 5C, FR-07) ----------------

  /// POST /patients/{id}/reports: upload a JPG, PNG or PDF (max 5 MB).
  ///
  /// The file goes as "multipart/form-data", the format browsers use for
  /// file uploads, with two parts: `title` and `file`. We send the bytes
  /// because on the web a picked file has no path on disk.
  /// [onProgress] gets a value from 0.0 to 1.0 while the file is sent.
  Future<Report> uploadReport(
    int patientId, {
    required String title,
    required Uint8List bytes,
    required String fileName,
    void Function(double)? onProgress,
  }) async {
    try {
      final form = FormData.fromMap({
        'title': title,
        'file': MultipartFile.fromBytes(bytes, filename: fileName),
      });
      final response = await _dio.post(
        '/patients/$patientId/reports',
        data: form,
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      );
      return Report.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// POST /patients/{id}/reports/{reportId}/link: a link that opens the
  /// file in the browser for the next 2 minutes. The backend checks access
  /// and logs it (NFR-03, FR-25) before giving the link.
  Future<String> getReportLink(int patientId, int reportId) async {
    final data = await _send(
      'POST',
      '/patients/$patientId/reports/$reportId/link',
    );
    return (data as Map<String, dynamic>)['url'] as String;
  }

  /// DELETE /patients/{id}/reports/{reportId}: archive, never delete (FR-27).
  Future<void> archiveReport(int patientId, int reportId) =>
      _send('DELETE', '/patients/$patientId/reports/$reportId');

  // ---------------- caregiver links (Step 5C, FR-04) ----------------

  /// POST /caregiver-links: a caregiver asks to manage a patient, by the
  /// patient ID the patient gave them (e.g. "PT-000005").
  Future<CaregiverLink> requestCaregiverLink(
    String patientCode, {
    String? relationship,
  }) async {
    final data = await _send('POST', '/caregiver-links', {
      'patient_code': patientCode,
      'relationship': relationship,
    });
    return CaregiverLink.fromJson(data as Map<String, dynamic>);
  }

  /// GET /caregiver-links: for a patient, requests and caregivers with
  /// access; for a caregiver, the latest link to each patient.
  Future<List<CaregiverLink>> getCaregiverLinks() async {
    final data = await _send('GET', '/caregiver-links');
    return [
      for (final item in data as List)
        CaregiverLink.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// PATCH /caregiver-links/{id}: 'approved', 'rejected' or 'removed'.
  /// The backend decides which changes each role may make.
  Future<void> changeCaregiverLink(int linkId, String status) =>
      _send('PATCH', '/caregiver-links/$linkId', {'status': status});

  // ---------------- activity history ----------------

  /// GET /patients/{id}/activity: every change to this record, newest
  /// first, with who made it and when.
  Future<List<Activity>> getActivity(int patientId) async {
    final data = await _send('GET', '/patients/$patientId/activity');
    return [
      for (final item in data as List)
        Activity.fromJson(item as Map<String, dynamic>),
    ];
  }

  // ---------------- reception (Step 5C, US-12, FR-09, FR-10) ----------------

  /// POST /patients: register a walk-in patient without an app account.
  /// Throws [DuplicatePatientException] when similar patients exist; call
  /// again with [confirmDuplicate] true to register anyway.
  Future<PatientSummary> registerWalkIn(
    Map<String, dynamic> profile, {
    bool confirmDuplicate = false,
  }) async {
    try {
      final response = await _dio.post(
        '/patients',
        data: {...profile, 'confirm_duplicate': confirmDuplicate},
      );
      return PatientSummary.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final detail = e.response?.data is Map
          ? e.response!.data['detail']
          : null;
      if (e.response?.statusCode == 409 && detail is Map) {
        throw DuplicatePatientException(detail['message'] as String, [
          for (final m in detail['matches'] as List)
            PatientSummary.fromJson(m as Map<String, dynamic>),
        ]);
      }
      throw _toApiException(e);
    }
  }

  /// PUT /patients/{id}/details: a receptionist corrects a walk-in they
  /// registered (name, phone, ...). Never medical data.
  Future<PatientSummary> updateWalkIn(
    int patientId,
    Map<String, dynamic> profile,
  ) async {
    final data = await _send('PUT', '/patients/$patientId/details', profile);
    return PatientSummary.fromJson(data as Map<String, dynamic>);
  }

  /// GET /patients?q=: find patients by ID, name or phone. Empty [query]
  /// gives the most recently registered.
  Future<List<PatientSummary>> searchPatients(String query) async {
    try {
      final response = await _dio.get(
        '/patients',
        queryParameters: {'q': query},
      );
      return [
        for (final item in response.data as List)
          PatientSummary.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  // ---------------- doctor and visits (Step 6, E3) ----------------

  /// GET /doctor/patients?q=: patients who booked this doctor (FR-12).
  Future<List<PatientSummary>> searchMyPatients(String query) async {
    try {
      final response = await _dio.get(
        '/doctor/patients',
        queryParameters: {'q': query},
      );
      return [
        for (final item in response.data as List)
          PatientSummary.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// GET /patients/{id}/visits: every visit, newest first (FR-13, FR-17).
  Future<List<Visit>> getVisits(int patientId) async {
    final data = await _send('GET', '/patients/$patientId/visits');
    return [
      for (final item in data as List)
        Visit.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// GET /patients/{id}/visits/open-appointment (doctors): true when the
  /// patient has a booked appointment with this doctor today that has no
  /// visit yet. Only then may a new visit be added (one visit per booking).
  Future<bool> canAddVisit(int patientId) async {
    final data = await _send(
      'GET',
      '/patients/$patientId/visits/open-appointment',
    );
    return (data as Map<String, dynamic>)['appointment_id'] != null;
  }

  /// POST /patients/{id}/visits: the doctor adds a visit (FR-14). Throws
  /// [AllergyWarningException] if a medicine matches an allergy (FR-16);
  /// call again with [acknowledgeAllergyWarning] true to save anyway.
  Future<Visit> addVisit(
    int patientId,
    Map<String, dynamic> visit, {
    bool acknowledgeAllergyWarning = false,
  }) async {
    try {
      final response = await _dio.post(
        '/patients/$patientId/visits',
        data: {
          ...visit,
          'acknowledge_allergy_warning': acknowledgeAllergyWarning,
        },
      );
      return Visit.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final detail = e.response?.data is Map
          ? e.response!.data['detail']
          : null;
      if (e.response?.statusCode == 409 && detail is Map) {
        throw AllergyWarningException(detail['message'] as String, [
          for (final w in detail['warnings'] as List)
            AllergyWarning.fromJson(w as Map<String, dynamic>),
        ]);
      }
      throw _toApiException(e);
    }
  }

  // ---------------- appointments (Step 7, E4) ----------------

  /// GET /doctors: every active doctor with hours and coming leave (8D).
  Future<List<DoctorProfile>> getDoctors() async {
    final data = await _send('GET', '/doctors');
    return [
      for (final item in data as List)
        DoctorProfile.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// GET /doctors/{id}/slots?day=: one doctor's free slots that day.
  Future<Slots> getDoctorSlots(int doctorId, DateTime day) async {
    try {
      final response = await _dio.get(
        '/doctors/$doctorId/slots',
        queryParameters: {'day': Dates.toApi(day)},
      );
      return Slots.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// GET /patients/{id}/appointments: newest first.
  Future<List<Appointment>> getAppointments(int patientId) async {
    final data = await _send('GET', '/patients/$patientId/appointments');
    return [
      for (final item in data as List)
        Appointment.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// POST /patients/{id}/appointments (FR-18) with the chosen doctor.
  /// [start] is one of the free slots, sent with its time zone so the
  /// server knows the exact moment.
  Future<Appointment> bookAppointment(
    int patientId,
    int doctorId,
    DateTime start, {
    String? reason,
  }) async {
    final data = await _send('POST', '/patients/$patientId/appointments', {
      'doctor_id': doctorId,
      'start_time': start.toUtc().toIso8601String(),
      'reason': reason,
    });
    return Appointment.fromJson(data as Map<String, dynamic>);
  }

  /// POST /appointments/{id}/cancel (FR-18).
  Future<void> cancelAppointment(int appointmentId) =>
      _send('POST', '/appointments/$appointmentId/cancel');

  /// GET /doctor/appointments?day=: the doctor's day in time order (FR-19).
  Future<List<Appointment>> getDoctorDay(DateTime day) async {
    try {
      final response = await _dio.get(
        '/doctor/appointments',
        queryParameters: {'day': Dates.toApi(day)},
      );
      return [
        for (final item in response.data as List)
          Appointment.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// GET /reminders: the patient's (or a caregiver's patients') booked
  /// appointments in the next [withinHours] hours, soonest first (FR-20).
  /// The banner uses 24; phone notifications look further ahead.
  Future<List<Appointment>> getReminders({int withinHours = 24}) async {
    final data = await _send('GET', '/reminders?within_hours=$withinHours');
    return [
      for (final item in data as List)
        Appointment.fromJson(item as Map<String, dynamic>),
    ];
  }

  // ---------------- feedback (Step 7, FR-21, FR-22) ----------------

  /// POST /visits/{id}/feedback: the patient rates a visit once (FR-21).
  Future<VisitFeedback> rateVisit(
    int visitId,
    int rating, {
    String? comment,
  }) async {
    final data = await _send('POST', '/visits/$visitId/feedback', {
      'rating': rating,
      'comment': comment,
    });
    return VisitFeedback.fromJson(data as Map<String, dynamic>);
  }

  /// GET /admin/feedback: averages per doctor and the ratings (FR-22).
  Future<FeedbackOverview> getFeedbackOverview({int? doctorId}) async {
    try {
      final response = await _dio.get(
        '/admin/feedback',
        queryParameters: {'doctor_id': ?doctorId},
      );
      return FeedbackOverview.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  // ---------------- administration (Step 8, FR-23) ----------------

  /// GET /admin/staff: doctors and receptionists. [role] is 'doctor',
  /// 'receptionist' or null for both; [query] searches name, email, phone.
  Future<List<Staff>> getStaff({String? role, String query = ''}) async {
    try {
      final response = await _dio.get(
        '/admin/staff',
        queryParameters: {'role': ?role, 'q': query},
      );
      return [
        for (final item in response.data as List)
          Staff.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// POST /admin/staff: [values] holds full_name, email, phone, role,
  /// password and, for a doctor, specialization and license_number.
  Future<Staff> createStaff(Map<String, dynamic> values) async {
    final data = await _send('POST', '/admin/staff', values);
    return Staff.fromJson(data as Map<String, dynamic>);
  }

  /// PUT /admin/staff/{id}: name, contact and doctor details.
  Future<Staff> updateStaff(int id, Map<String, dynamic> values) async {
    final data = await _send('PUT', '/admin/staff/$id', values);
    return Staff.fromJson(data as Map<String, dynamic>);
  }

  /// POST /admin/staff/{id}/activate or /deactivate.
  Future<Staff> setStaffActive(int id, bool active) async {
    final data = await _send(
      'POST',
      '/admin/staff/$id/${active ? 'activate' : 'deactivate'}',
    );
    return Staff.fromJson(data as Map<String, dynamic>);
  }

  /// POST /admin/staff/{id}/password: a new password; also unlocks.
  Future<void> setStaffPassword(int id, String newPassword) =>
      _send('POST', '/admin/staff/$id/password', {'new_password': newPassword});

  // ---------------- doctors' hours and leave (Step 8D) ----------------

  /// GET /admin/staff/{id}/hours.
  Future<List<WorkingHours>> getDoctorHours(int doctorId) async {
    final data = await _send('GET', '/admin/staff/$doctorId/hours');
    return [
      for (final h in data as List)
        WorkingHours.fromJson(h as Map<String, dynamic>),
    ];
  }

  /// PUT /admin/staff/{id}/hours: the whole week; a missing day is a day off.
  Future<void> setDoctorHours(int doctorId, List<WorkingHours> hours) => _send(
    'PUT',
    '/admin/staff/$doctorId/hours',
    [for (final h in hours) h.toJson()],
  );

  /// GET /admin/staff/{id}/leaves: leave that has not ended yet.
  Future<List<Leave>> getLeaves(int doctorId) async {
    final data = await _send('GET', '/admin/staff/$doctorId/leaves');
    return [
      for (final l in data as List) Leave.fromJson(l as Map<String, dynamic>),
    ];
  }

  /// POST /admin/staff/{id}/leaves.
  Future<void> addLeave(
    int doctorId,
    DateTime start,
    DateTime end, {
    String? reason,
  }) => _send('POST', '/admin/staff/$doctorId/leaves', {
    'start_date': Dates.toApi(start),
    'end_date': Dates.toApi(end),
    'reason': reason,
  });

  /// POST /admin/leaves/{id}/remove (archived, not deleted).
  Future<void> removeLeave(int leaveId) =>
      _send('POST', '/admin/leaves/$leaveId/remove');

  // ---------------- affected appointments (Step 8D) ----------------

  /// GET /admin/appointments/affected: bookings the doctor cannot keep.
  /// GET /admin/appointments/today: every appointment today, time order.
  Future<List<Appointment>> getTodaysAppointments() async {
    final data = await _send('GET', '/admin/appointments/today');
    return [
      for (final a in data as List)
        Appointment.fromJson(a as Map<String, dynamic>),
    ];
  }

  Future<List<AffectedAppointment>> getAffectedAppointments() async {
    final data = await _send('GET', '/admin/appointments/affected');
    return [
      for (final a in data as List)
        AffectedAppointment.fromJson(a as Map<String, dynamic>),
    ];
  }

  /// GET /admin/appointments/{id}/alternatives: doctors free at that time.
  Future<List<DoctorChoice>> getAlternativeDoctors(int appointmentId) async {
    final data = await _send(
      'GET',
      '/admin/appointments/$appointmentId/alternatives',
    );
    return [
      for (final d in data as List)
        DoctorChoice.fromJson(d as Map<String, dynamic>),
    ];
  }

  /// POST /admin/appointments/{id}/move: same time, another doctor.
  Future<void> moveAppointment(int appointmentId, int doctorId) => _send(
    'POST',
    '/admin/appointments/$appointmentId/move',
    {'doctor_id': doctorId},
  );

  // ---------------- patient and caregiver accounts (Step 8E) ----------------

  /// GET /admin/patients: patients by ID, name, phone or email.
  /// [archived] true lists only archived records (FR-27).
  Future<List<AdminPatient>> getAdminPatients({
    String query = '',
    bool archived = false,
  }) async {
    try {
      final response = await _dio.get(
        '/admin/patients',
        queryParameters: {'q': query, 'archived': archived},
      );
      return [
        for (final item in response.data as List)
          AdminPatient.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// POST /admin/patients/{id}/archive (FR-27). Returns how many upcoming
  /// appointments were cancelled.
  Future<int> archivePatient(int patientId) async {
    final data = await _send('POST', '/admin/patients/$patientId/archive');
    return (data as Map<String, dynamic>)['cancelled_appointments'] as int;
  }

  /// POST /admin/patients/{id}/restore.
  Future<void> restorePatient(int patientId) =>
      _send('POST', '/admin/patients/$patientId/restore');

  /// GET /admin/caregivers/{id}/links: a caregiver's approved and pending
  /// links (the patients they manage or asked to manage).
  Future<List<CaregiverLink>> getCaregiverLinksForAdmin(int caregiverId) async {
    final data = await _send('GET', '/admin/caregivers/$caregiverId/links');
    return [
      for (final l in data as List)
        CaregiverLink.fromJson(l as Map<String, dynamic>),
    ];
  }

  /// POST /admin/caregiver-links/{id}/remove: the admin takes the access away.
  Future<void> removeCaregiverLinkAsAdmin(int linkId) =>
      _send('POST', '/admin/caregiver-links/$linkId/remove');

  /// PUT /admin/caregivers/{id}: the admin corrects name and phone.
  Future<void> updateCaregiver(
    int caregiverId, {
    required String fullName,
    String? phone,
  }) => _send('PUT', '/admin/caregivers/$caregiverId', {
    'full_name': fullName,
    'phone': phone,
  });

  /// POST /admin/caregivers/{id}/deactivate or /activate.
  Future<void> setCaregiverActive(int caregiverId, bool active) => _send(
    'POST',
    '/admin/caregivers/$caregiverId/${active ? 'activate' : 'deactivate'}',
  );

  /// GET /admin/caregivers: caregiver accounts.
  Future<List<CaregiverAccount>> getCaregiverAccounts({
    String query = '',
  }) async {
    try {
      final response = await _dio.get(
        '/admin/caregivers',
        queryParameters: {'q': query},
      );
      return [
        for (final item in response.data as List)
          CaregiverAccount.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// POST /admin/accounts/{id}/password: a new password for a patient or
  /// caregiver account (also unlocks it).
  Future<void> setAccountPassword(int userId, String newPassword) => _send(
    'POST',
    '/admin/accounts/$userId/password',
    {'new_password': newPassword},
  );

  // ---------------- access log viewer (Step 8, FR-26) ----------------

  /// GET /admin/logs: newest first, [limit] rows. [beforeId] is the id of
  /// the last row already shown, to load the next (older) rows.
  Future<List<LogEntry>> getLogs(
    LogFilter filter, {
    int? beforeId,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get(
        '/admin/logs',
        queryParameters: {
          ...filter.toQuery(),
          'before_id': ?beforeId,
          'limit': limit,
        },
      );
      return [
        for (final item in response.data as List)
          LogEntry.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// One request with the usual error handling. Returns the response body.
  Future<dynamic> _send(String method, String path, [Object? body]) async {
    try {
      final response = await _dio.request(
        path,
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// Turns a Dio error into a message a user can understand.
  ApiException _toApiException(DioException e) {
    final response = e.response;

    // No response at all: the server is off, or there is no network.
    if (response == null) {
      return ApiException(L10n.current.errNoServer);
    }

    final status = response.statusCode;
    final body = response.data;
    final detail = body is Map ? body['detail'] : null;

    // FastAPI sends our own errors as {"detail": "some text"}.
    // L10n.server shows the known ones in Urdu when Urdu is chosen.
    if (detail is String && detail.isNotEmpty) {
      return ApiException(
        L10n.server(detail),
        statusCode: status,
        serverDetail: detail,
      );
    }

    // Validation errors (422) come as a list:
    // {"detail": [{"loc": ["body", "phone"], "msg": "..."}]}
    if (detail is List && detail.isNotEmpty && detail.first is Map) {
      final first = detail.first as Map;
      final loc = first['loc'];
      final field = (loc is List && loc.isNotEmpty) ? loc.last.toString() : '';
      var msg = (first['msg'] ?? 'Invalid value').toString();
      msg = msg.replaceFirst('Value error, ', '');
      final t = L10n.current;
      final text = switch (field) {
        'phone' => t.errFieldPhone,
        'email' => t.errFieldEmail,
        'password' => t.errFieldPassword,
        'full_name' => t.errFieldFullName,
        'date_of_birth' => t.errFieldDob,
        'gender' => t.errFieldGender,
        'blood_group' => t.errFieldBloodGroup,
        'patient_code' => t.errFieldPatientCode,
        'diagnosis' => t.errFieldDiagnosis,
        'medicine_name' || 'dosage' || 'frequency' => t.errFieldPrescription,
        _ => L10n.server(msg),
      };
      return ApiException(text, statusCode: status);
    }

    // Fallback messages when the server gave no detail.
    final t = L10n.current;
    final fallback = switch (status) {
      401 => t.errWrongLogin,
      403 => t.errDeactivated,
      409 => t.errAccountExists,
      413 => t.errFileTooBig,
      415 => t.errFileType,
      422 => t.errInvalidForm,
      423 => t.errLockedTryLater,
      _ => t.errGeneric('$status'),
    };
    return ApiException(fallback, statusCode: status);
  }
}
