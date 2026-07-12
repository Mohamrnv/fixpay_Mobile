import 'package:flutter/material.dart';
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
      final list = response.data['tasks'] ?? response.data['data'] ?? [];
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
      final list = response.data['tasks'] ?? response.data['data'] ?? [];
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
      final list = response.data['tasks'] ?? response.data['data'] ?? [];
      _completedTasks =
          (list as List).map((j) => TaskModel.fromJson(j)).toList();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchWorkerAssigned() async {
    try {
      final response = await _api.get(ApiConstants.workerAssigned);
      final list = response.data['tasks'] ?? response.data['data'] ?? [];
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
      await _api.post(ApiConstants.createTask, data: {
        'title': title,
        'description': description,
        'categoryId': categoryId,
        'budget': budget,
        'location': location,
        if (scheduledTime != null) 'scheduledTime': scheduledTime,
      });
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
      final response = await _api.get(ApiConstants.taskOffers(taskId));
      final list = response.data['offers'] ?? response.data['data'] ?? [];
      _taskOffers =
          (list as List).map((j) => OfferModel.fromJson(j)).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> submitOffer(String taskId, double price) async {
    try {
      await _api.post(ApiConstants.createOffer, data: {
        'taskId': taskId,
        'price': price,
      });
      return true;
    } catch (_) {
      return false;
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

  Future<bool> counterOffer(String offerId, double price) async {
    try {
      await _api.patch(ApiConstants.counterOffer(offerId), data: {
        'price': price,
      });
      return true;
    } catch (_) {
      return false;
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
}
