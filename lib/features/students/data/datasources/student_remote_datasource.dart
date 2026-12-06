import 'package:dio/dio.dart';
import 'package:unitrack_students/core/config/developer_profile.dart';
import 'package:unitrack_students/core/errors/app_exception.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';

/// Remote datasource targeting the MockAPI `/users` endpoint.
class StudentRemoteDataSource {
  final Dio _dio;
  final String Function() _baseUrlProvider;

  StudentRemoteDataSource({
    Dio? dio,
    String Function()? baseUrlProvider,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
                sendTimeout: const Duration(seconds: 8),
              ),
            ),
        _baseUrlProvider =
            baseUrlProvider ?? (() => DeveloperProfile.defaultApiBaseUrl);

  String get _endpoint {
    final base = _baseUrlProvider().trim().replaceAll(RegExp(r'/+$'), '');
    return '$base/users';
  }

  Future<List<Student>> fetchUsers() async {
    try {
      final response = await _dio.get<List<dynamic>>(_endpoint);
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(Student.fromMockApiJson)
          .toList();
    } on DioException catch (e) {
      throw NetworkException(
        _formatDioError(e, 'Failed to fetch remote students'),
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      throw NetworkException('Unexpected remote fetch error: $e', cause: e);
    }
  }

  Future<Student> createUser(Student student) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _endpoint,
        data: student.toMockApiJson(),
      );
      final remoteId = response.data?['id']?.toString();
      if (remoteId == null || remoteId.isEmpty) {
        return student.copyWith(isSynced: true);
      }
      return student.copyWith(
        id: 'remote_$remoteId',
        isSynced: true,
      );
    } on DioException catch (e) {
      throw NetworkException(
        _formatDioError(e, 'Failed to push student to MockAPI'),
        statusCode: e.response?.statusCode,
        cause: e,
      );
    }
  }

  Future<void> updateUser(Student student) async {
    final remoteId = _extractRemoteId(student.id);
    if (remoteId == null) return;
    try {
      await _dio.put<Map<String, dynamic>>(
        '$_endpoint/$remoteId',
        data: student.toMockApiJson(),
      );
    } on DioException catch (e) {
      throw NetworkException(
        _formatDioError(e, 'Failed to update remote student'),
        statusCode: e.response?.statusCode,
        cause: e,
      );
    }
  }

  Future<void> deleteUser(String id) async {
    final remoteId = _extractRemoteId(id);
    if (remoteId == null) return;
    try {
      await _dio.delete<void>('$_endpoint/$remoteId');
    } on DioException catch (e) {
      throw NetworkException(
        _formatDioError(e, 'Failed to delete remote student'),
        statusCode: e.response?.statusCode,
        cause: e,
      );
    }
  }

  String? _extractRemoteId(String id) {
    if (id.startsWith('remote_')) {
      final raw = id.substring('remote_'.length);
      return raw.isEmpty ? null : raw;
    }
    return null;
  }

  String _formatDioError(DioException e, String fallback) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        'Connection timed out while contacting MockAPI',
      DioExceptionType.connectionError =>
        'No network connection to MockAPI',
      _ => '$fallback (${e.response?.statusCode ?? e.message ?? 'error'})',
    };
  }
}
