import 'package:flutter/material.dart';
import 'package:fixpay_app/core/models/user_model.dart';
import 'package:fixpay_app/core/services/auth_service.dart';
import 'package:fixpay_app/core/services/storage_service.dart';
import 'package:fixpay_app/core/services/api_service.dart';
import 'package:fixpay_app/core/constants/api_constants.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final StorageService _storage;
  final ApiService _api;

  UserModel? _user;
  String _role = 'customer';
  bool _isLoading = false;
  String? _error;
  bool _isVerified = false;
  List<String> _selectedServices = [];

  AuthProvider(this._authService, this._storage, this._api);

  UserModel? get user => _user;
  String get role => _role;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isVerified => _isVerified;
  bool get isLoggedIn => _user != null;
  List<String> get selectedServices => _selectedServices;

  void setRole(String role) {
    _role = role;
    notifyListeners();
  }

  Future<bool> verifyIdentity({
    required String idImagePath,
    required String selfiePath,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.verifyIdentity(
        idImagePath: idImagePath,
        selfiePath: selfiePath,
      );
      _isVerified = true;
      if (_user != null) {
        _user = _user!.copyWith(isVerified: true);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void toggleService(String service) {
    if (_selectedServices.contains(service)) {
      _selectedServices.remove(service);
    } else {
      _selectedServices.add(service);
    }
    notifyListeners();
  }

  void setSelectedServices(List<String> services) {
    _selectedServices = List.from(services);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );
      final token = response['token'] ?? response['accessToken'];
      if (token != null) {
        await _storage.saveToken(token);
      }
      if (response['user'] != null) {
        _user = UserModel.fromJson(response['user']);
        _role = _user!.role.toLowerCase() == 'worker' ? 'worker' : 'customer';
        _isVerified = _user!.isVerified;
        await _storage.saveUserId(_user!.id);
        await _storage.saveUserRole(_role);
        await _storage.saveUserName(_user!.name);
        await _storage.saveUserEmail(_user!.email);
        // Load the full profile (containing verifiedAt and identityVerification fields)
        await fetchProfile();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String userName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required String dateOfBirth,
    required int gender,
    String? ssn,
    String? categoryId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.register(
        firstName: firstName,
        lastName: lastName,
        userName: userName,
        email: email,
        phone: phone,
        password: password,
        confirmPassword: confirmPassword,
        role: _role == 'worker' ? 'worker' : 'user',
        dateOfBirth: dateOfBirth,
        gender: gender,
        ssn: ssn,
        categoryId: categoryId,
      );
      final data = response['data'] ?? response;
      final token = data['token'] ?? data['accessToken'];
      if (token != null) {
        await _storage.saveToken(token);
      }
      if (data['user'] != null) {
        _user = UserModel.fromJson(data['user']);
        await _storage.saveUserId(_user!.id);
        await _storage.saveUserRole(_role);
        await _storage.saveUserName(_user!.name);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> confirmEmail(String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.confirmEmail(otp);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.forgotPassword(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email, String otp, String newPassword) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchProfile() async {
    final userId = await _storage.getUserId();
    if (userId == null) return;
    try {
      final response = await _api.get(ApiConstants.userById(userId));
      final userData = response.data['data'] ?? response.data['user'];
      if (userData != null) {
        _user = UserModel.fromJson(userData);
        _isVerified = _user!.isVerified;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (_) {}
    _user = null;
    _isVerified = false;
    _selectedServices = [];
    await _storage.clearAll();
    notifyListeners();
  }

  // Guest mode — no API call
  void continueAsGuest() {
    _role = 'customer';
    _user = UserModel(
      id: 'guest',
      name: 'Guest',
      email: '',
      phone: '',
      role: 'User',
    );
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _extractError(dynamic e) {
    if (e is Exception) {
      try {
        final dynamic dioError = e;
        if (dioError.response?.data != null) {
          final data = dioError.response.data;
          if (data is Map) {
            // Check for list of validation errors
            final validationList = data['details'] ?? data['data'] ?? data['errors'];
            if (validationList is List && validationList.isNotEmpty) {
              final messages = validationList
                  .map((err) => err is Map ? "- ${err['msg'] ?? err['message'] ?? err['path']}" : "- $err")
                  .join("\n");
              return "Validation Error:\n$messages";
            }
            if (data['message'] != null) {
              return data['message'].toString();
            }
          }
        }
      } catch (_) {}
      return e.toString().replaceAll('Exception: ', '');
    }
    return 'An unexpected error occurred.';
  }
}
