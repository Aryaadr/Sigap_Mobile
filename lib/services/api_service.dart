
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000/v1';

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // =========================
  // LOGIN
  // =========================

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = Map<String, dynamic>.from(response.data);
      final token = data['access_token'];
      final user = Map<String, dynamic>.from(data['user']);

      if (token == null || user['role'] == null) {
        throw Exception('Respons login dari server tidak lengkap.');
      }

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('sigap_token', token.toString());
      await prefs.setString('sigap_user', user.toString());

      return data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Email atau password salah.');
      }

      if (e.response?.statusCode == 400) {
        throw Exception('Data login tidak valid.');
      }

      if (e.response == null) {
        throw Exception(
          'Tidak dapat terhubung ke server. Periksa koneksi backend.',
        );
      }

      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // TOKEN
  // =========================

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('sigap_token');
  }

  // =========================
  // HEADER AUTENTIKASI
  // =========================

  static Future<Options> _authOptions() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    return Options(
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  // =========================
  // MENGAMBIL LAPORAN MAHASISWA
  // =========================

  static Future<Map<String, dynamic>> getMobileReports({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
  }) async {
    try {
      final response = await _dio.get(
        '/reports/mobile',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null && status != 'SEMUA')
            'status': status,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
        options: await _authOptions(),
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // MENGAMBIL SELURUH LAPORAN ADMIN/PETUGAS
  // =========================

  static Future<List<Map<String, dynamic>>> getWebReports() async {
    try {
      final response = await _dio.get(
        '/reports/web',
        options: await _authOptions(),
      );

      final data = response.data;

      if (data is! List) {
        throw Exception(
          'Format data laporan dari server tidak sesuai.',
        );
      }

      return data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // DETAIL LAPORAN
  // =========================

  static Future<Map<String, dynamic>> getReportDetail(
    String reportId,
  ) async {
    try {
      final response = await _dio.get(
        '/reports/$reportId',
        options: await _authOptions(),
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // MEMPERBARUI STATUS LAPORAN
  // =========================

  static Future<Map<String, dynamic>> updateReportStatus({
    required String reportId,
    required String status,
    String? note,
  }) async {
    try {
      final response = await _dio.patch(
        '/reports/$reportId/status',
        data: {
          'status': status,
          if (note != null && note.trim().isNotEmpty)
            'note': note.trim(),
        },
        options: await _authOptions(),
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // MENGAMBIL SELURUH PENGGUNA ADMIN
  // =========================

  static Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      final response = await _dio.get(
        '/users',
        options: await _authOptions(),
      );

      final data = response.data;

      if (data is! List) {
        throw Exception(
          'Format data pengguna dari server tidak sesuai.',
        );
      }

      return data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // DETAIL PENGGUNA
  // =========================

  static Future<Map<String, dynamic>> getUserDetail(
    String userId,
  ) async {
    try {
      final response = await _dio.get(
        '/users/$userId',
        options: await _authOptions(),
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // MEMPERBARUI ROLE PENGGUNA
  // =========================

  static Future<Map<String, dynamic>> updateUserRole({
    required String userId,
    required String role,
  }) async {
    try {
      final response = await _dio.patch(
        '/users/$userId/role',
        data: {
          'role': role,
        },
        options: await _authOptions(),
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // MEMPERBARUI DATA PENGGUNA
  // =========================

  static Future<Map<String, dynamic>> updateUser({
    required String userId,
    String? name,
    String? email,
  }) async {
    try {
      final response = await _dio.patch(
        '/users/$userId',
        data: {
          if (name != null) 'name': name,
          if (email != null) 'email': email,
        },
        options: await _authOptions(),
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  // =========================
  // LOGOUT
  // =========================

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('sigap_token');
    await prefs.remove('sigap_user');
  }

  // =========================
  // PESAN ERROR API
  // =========================

  static String _getErrorMessage(DioException e) {
    final statusCode = e.response?.statusCode;
    final responseData = e.response?.data;

    if (statusCode == 401) {
      return 'Sesi login telah berakhir. Silakan login kembali.';
    }

    if (statusCode == 403) {
      return 'Kamu tidak memiliki akses untuk melakukan tindakan ini.';
    }

    if (statusCode == 404) {
      return 'Data tidak ditemukan.';
    }

    if (statusCode == 400) {
      if (responseData is Map) {
        final message = responseData['message'];

        if (message is List) {
          return message.join(', ');
        }

        if (message != null) {
          return message.toString();
        }
      }

      return 'Permintaan tidak valid. Periksa kembali data yang dikirim.';
    }

    if (responseData is Map) {
      final message = responseData['message'];

      if (message is List) {
        return message.join(', ');
      }

      if (message != null) {
        return message.toString();
      }
    }

    if (e.response == null) {
      return 'Tidak dapat terhubung ke server. Periksa backend dan koneksi jaringan.';
    }

    return 'Terjadi kesalahan pada server (${statusCode ?? 'tidak diketahui'}).';
  }
}
