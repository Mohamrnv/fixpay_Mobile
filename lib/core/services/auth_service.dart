import 'package:fixpay_app/core/constants/api_constants.dart';
import 'package:fixpay_app/core/services/api_service.dart';

class AuthService {
  final ApiService _api;

  AuthService(this._api);

  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String userName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required String role,
    required String dateOfBirth, // DD-MM-YYYY
    required int gender,         // 0 for male, 1 for female
    String? ssn,
    String? categoryId,
    Map<String, double>? locationCoords,
  }) async {
    final data = {
      'name': {
        'first': firstName,
        'last': lastName,
      },
      'userName': userName,
      'email': email,
      'phoneNumber': phone,
      'password': password,
      'confirmPassword': confirmPassword,
      'role': role,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      if (ssn != null) 'ssn': ssn,
      if (categoryId != null) 'categoryId': categoryId,
      if (locationCoords != null) 'locationCoords': locationCoords,
    };
    final response = await _api.post(ApiConstants.register, data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(ApiConstants.login, data: {
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final response = await _api.post(ApiConstants.googleLogin, data: {
      'idToken': idToken,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> confirmEmail(String otp) async {
    final response = await _api.post(ApiConstants.confirmEmail, data: {
      'otp': otp,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> resendOtp() async {
    final response = await _api.post(ApiConstants.resendOtp);
    return response.data;
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await _api.post(ApiConstants.forgotPassword, data: {
      'email': email,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final response = await _api.post(ApiConstants.resetPassword, data: {
      'email': email,
      'otp': otp,
      'newPassword': newPassword,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> verifyIdentity({
    required String idImagePath,
    required String selfiePath,
  }) async {
    final response = await _api.uploadFiles(
      ApiConstants.verifyIdentity,
      {'id_image': idImagePath, 'live_image': selfiePath},
    );
    return response.data;
  }

  Future<void> logout() async {
    await _api.post(ApiConstants.logout);
  }
}
