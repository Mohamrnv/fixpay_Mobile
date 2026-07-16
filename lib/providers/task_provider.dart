import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:fixpay_app/core/models/task_models.dart';
import 'package:fixpay_app/core/services/api_service.dart';
import 'package:fixpay_app/core/constants/api_constants.dart';

class TaskProvider extends ChangeNotifier {
  final ApiService _api;

  List<TaskModel> _availableTasks = [];
  List<TaskModel> _customerTasks = [];
  List<TaskModel> _workerAssigned = [];
  List<TaskModel> _completedTasks = [];
  List<OfferModel> _taskOffers = [];
  TaskModel? _selectedTask;
  bool _isLoading = false;

  TaskProvider(this._api);

  List<TaskModel> get availableTasks => _availableTasks;
  List<TaskModel> get customerTasks => _customerTasks;
  List<TaskModel> get workerAssigned => _workerAssigned;
  List<TaskModel> get completedTasks => _completedTasks;
  List<OfferModel> get taskOffers => _taskOffers;
  TaskModel? get selectedTask => _selectedTask;
  bool get isLoading => _isLoading;

  void selectTask(TaskModel task) {
    _selectedTask = task;
    notifyListeners();
  }

  Future<void> fetchWorkerTasks() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _api.get(ApiConstants.workerTasks);
      final list = response.data['data']?['tasks'] ?? response.data['tasks'] ?? [];
      _availableTasks =
          (list as List).map((j) => TaskModel.fromJson(j)).toList();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchCustomerTasks() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _api.get(ApiConstants.customerTasks);
      final list = response.data['data']?['tasks'] ?? response.data['tasks'] ?? [];
      _customerTasks =
          (list as List).map((j) => TaskModel.fromJson(j)).toList();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchCompletedTasks() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _api.get(ApiConstants.completedTasks);
      final list = response.data['data']?['tasks'] ?? response.data['tasks'] ?? [];
      _completedTasks =
          (list as List).map((j) => TaskModel.fromJson(j)).toList();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchWorkerAssigned() async {
    try {
      final response = await _api.get(ApiConstants.workerAssigned);
      final list = response.data['data']?['tasks'] ?? response.data['tasks'] ?? [];
      _workerAssigned =
          (list as List).map((j) => TaskModel.fromJson(j)).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> createTask({
    required String title,
    required String description,
    required String categoryId,
    required double budget,
    required String location,
    String? scheduledTime,
    List<String>? imagePaths,
  }) async {
    try {
      dynamic data;
      if (imagePaths != null && imagePaths.isNotEmpty) {
        final formData = FormData.fromMap({
          'title': title,
          'description': description,
          'categoryId': categoryId,
          'budget': budget,
          'location': location,
          if (scheduledTime != null) 'scheduledTime': scheduledTime,
        });

        for (var path in imagePaths) {
          formData.files.add(MapEntry(
            'images',
            await MultipartFile.fromFile(path),
          ));
        }
        data = formData;
      } else {
        data = {
          'title': title,
          'description': description,
          'categoryId': categoryId,
          'budget': budget,
          'location': location,
          if (scheduledTime != null) 'scheduledTime': scheduledTime,
        };
      }

      await _api.post(ApiConstants.createTask, data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateTask(String taskId, Map<String, dynamic> data) async {
    try {
      await _api.patch(ApiConstants.taskById(taskId), data: data);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await _api.delete(ApiConstants.taskById(taskId));
      _customerTasks.removeWhere((t) => t.id == taskId);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> completeTask(String taskId) async {
    try {
      await _api.patch(ApiConstants.completeTask(taskId));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> fetchTaskOffers(String taskId) async {
    try {
      debugPrint('[TaskProvider] fetchTaskOffers: GET /tasks/$taskId/offers');
      final response = await _api.get(ApiConstants.taskOffers(taskId));
      debugPrint('[TaskProvider] fetchTaskOffers response: ${response.data}');
      final body = response.data;
      // Backend: { status, data: { offers: [...] } }
      List<dynamic> list = [];
      if (body['data'] is Map && body['data']['offers'] is List) {
        list = body['data']['offers'] as List;
      } else if (body['data'] is List) {
        list = body['data'] as List;
      } else if (body['offers'] is List) {
        list = body['offers'] as List;
      }
      debugPrint('[TaskProvider] fetchTaskOffers parsed ${list.length} offers');
      _taskOffers = list.map((j) => OfferModel.fromJson(j as Map<String, dynamic>)).toList();
      notifyListeners();
    } catch (e, stack) {
      debugPrint('[TaskProvider] fetchTaskOffers ERROR: $e');
      debugPrint('[TaskProvider] fetchTaskOffers STACK: $stack');
    }
  }

  Future<String?> submitOffer(String taskId, double price, {String message = ''}) async {
    try {
      debugPrint('[TaskProvider] submitOffer: taskId=$taskId price=$price message=$message');
      final response = await _api.post(ApiConstants.createOffer, data: {
        'taskId': taskId,
        'price': price,
        'message': message,
      });
      debugPrint('[TaskProvider] submitOffer SUCCESS: ${response.data}');
      return null; // null = success
    } on DioException catch (e) {
      debugPrint('[TaskProvider] submitOffer ERROR: ${e.response?.data}');
      final errorData = e.response?.data;
      if (errorData is Map && errorData['message'] != null) {
        return errorData['message'].toString();
      }
      return 'Failed to submit offer. You may have already submitted one for this task.';
    } catch (e) {
      debugPrint('[TaskProvider] submitOffer ERROR: $e');
      return e.toString();
    }
  }

  Future<bool> acceptOffer(String offerId) async {
    try {
      await _api.patch(ApiConstants.acceptOffer(offerId));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> counterOffer(String offerId, double price, {String? message}) async {
    try {
      await _api.patch(ApiConstants.counterOffer(offerId), data: {
        'price': price,
        if (message != null && message.isNotEmpty) 'message': message,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> respondToCounter(String offerId, double price, {String? message}) async {
    try {
      await _api.patch(ApiConstants.respondOffer(offerId), data: {
        'price': price,
        if (message != null && message.isNotEmpty) 'message': message,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<OfferModel?> fetchMyOfferForTask(String taskId) async {
    try {
      final response = await _api.get(ApiConstants.myOfferForTask(taskId));
      if (response.data['data']?['offer'] != null) {
        return OfferModel.fromJson(response.data['data']['offer'] as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      debugPrint('[TaskProvider] fetchMyOfferForTask ERROR: $e');
      return null;
    }
  }

  Future<bool> rateTask(String taskId, int rating) async {
    try {
      await _api.post(ApiConstants.rateTask(taskId), data: {
        'rating': rating,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetch a full user profile by ID (includes phoneNumber, rating, name, etc.)
  Future<Map<String, dynamic>?> fetchUserById(String userId) async {
    try {
      final response = await _api.get(ApiConstants.userById(userId));
      final data = response.data;
      // Backend may return the user directly or wrapped in data/user key
      if (data is Map) {
        return (data['data'] ?? data['user'] ?? data) as Map<String, dynamic>?;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
