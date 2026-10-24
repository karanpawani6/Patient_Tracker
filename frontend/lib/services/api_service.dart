import 'package:dio/dio.dart';
import '../config.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  Future<String> checkHealth() async {
    try {
      final response = await _dio.get('/health');
      return 'Connected: ${response.data['status']}';
    } on DioException catch (e) {
      return 'Could not connect: ${e.message}';
    }
  }
}