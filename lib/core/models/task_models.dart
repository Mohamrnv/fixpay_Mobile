class TaskModel {
  final String id;
  final String title;
  final String description;
  final String service;
  final String? categoryId;
  final String location;
  final double budget;
  final String status;
  final String? time;
  final String? posted;
  final String? customerId;
  final String? workerId;
  final String? customerName;
  final String? workerName;
  final List<String> images;
  final double? rating;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.service,
    this.categoryId,
    required this.location,
    required this.budget,
    required this.status,
    this.time,
    this.posted,
    this.customerId,
    this.workerId,
    this.customerName,
    this.workerName,
    this.images = const [],
    this.rating,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final categoryData = json['categoryId'];
    String? catId;
    String catName = json['categoryName'] ?? json['service'] ?? '';
    if (categoryData != null) {
      if (categoryData is Map) {
        catId = categoryData['_id']?.toString();
        catName = categoryData['name']?.toString() ?? catName;
      } else {
        catId = categoryData.toString();
      }
    }

    final customerData = json['customerId'];
    String? custId;
    String? custName;
    if (customerData != null) {
      if (customerData is Map) {
        custId = customerData['_id']?.toString();
        custName = customerData['name'] != null 
          ? (customerData['name'] is Map 
              ? "${customerData['name']['first'] ?? ''} ${customerData['name']['last'] ?? ''}".trim()
              : customerData['name'].toString())
          : customerData['userName']?.toString();
      } else {
        custId = customerData.toString();
      }
    }
    custName = custName ?? json['userName'] ?? json['customerName'];

    final workerData = json['workerId'];
    String? workId;
    String? workName;
    if (workerData != null) {
      if (workerData is Map) {
        workId = workerData['_id']?.toString();
        workName = workerData['name'] != null
          ? (workerData['name'] is Map
              ? "${workerData['name']['first'] ?? ''} ${workerData['name']['last'] ?? ''}".trim()
              : workerData['name'].toString())
          : workerData['userName']?.toString();
      } else {
        workId = workerData.toString();
      }
    }
    workName = workName ?? json['workerName'];

    return TaskModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? json['description']?.toString().substring(0, 30) ?? 'Task',
      description: json['description'] ?? '',
      service: catName,
      categoryId: catId,
      location: json['location'] ?? json['address'] ?? '',
      budget: (json['budget'] ?? json['price'] ?? 0).toDouble(),
      status: json['status'] ?? 'open',
      time: json['scheduledTime'] ?? json['time'],
      posted: json['createdAt'],
      customerId: custId ?? json['userId']?.toString(),
      workerId: workId,
      customerName: custName,
      workerName: workName,
      images: List<String>.from(json['images'] ?? []),
      rating: json['rating']?.toDouble(),
    );
  }

  String get statusType {
    switch (status.toLowerCase()) {
      case 'assigned':
      case 'accepted':
        return 'ASSIGNED';
      case 'open':
        return 'OPEN';
      case 'pending':
        return 'PENDING';
      case 'completed':
        return 'COMPLETED';
      case 'canceled':
      case 'cancelled':
        return 'CANCELED';
      default:
        return 'PENDING';
    }
  }
}

class OfferModel {
  final String id;
  final String taskId;
  final String workerId;
  final String? workerName;
  final double? workerRating;
  final String? workerAvatar;
  final double price;
  final String? message;
  final String? estimatedTime;
  final String status;

  OfferModel({
    required this.id,
    required this.taskId,
    required this.workerId,
    this.workerName,
    this.workerRating,
    this.workerAvatar,
    required this.price,
    this.message,
    this.estimatedTime,
    required this.status,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    final workerData = json['workerId'];
    String workId = '';
    String? workName;
    double? workRating;
    String? workAvatar;

    if (workerData is Map) {
      workId = workerData['_id']?.toString() ?? '';
      final nameRaw = workerData['name'];
      if (nameRaw is Map) {
        workName = '${nameRaw['first'] ?? ''} ${nameRaw['last'] ?? ''}'.trim();
      } else if (nameRaw is String) {
        workName = nameRaw;
      }
      workName = workName?.isEmpty ?? true ? workerData['userName']?.toString() : workName;
      workRating = workerData['rating'] != null ? (workerData['rating'] as num).toDouble() : null;
      workAvatar = workerData['avatar']?.toString();
    } else {
      workId = workerData?.toString() ?? json['workerId']?.toString() ?? '';
    }

    return OfferModel(
      id: json['_id'] ?? json['id'] ?? '',
      taskId: json['taskId']?.toString() ?? '',
      workerId: workId,
      workerName: workName ?? json['workerName'],
      workerRating: workRating,
      workerAvatar: workAvatar,
      price: (json['price'] ?? 0).toDouble(),
      message: json['message']?.toString(),
      estimatedTime: json['estimatedTime']?.toString(),
      status: json['status'] ?? 'pending',
    );
  }
}

class MessageModel {
  final String id;
  final String from;
  final String to;
  final String message;
  final String timestamp;
  final bool isMe;

  MessageModel({
    required this.id,
    required this.from,
    required this.to,
    required this.message,
    required this.timestamp,
    required this.isMe,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    return MessageModel(
      id: json['_id'] ?? json['id'] ?? '',
      from: json['from']?.toString() ?? '',
      to: json['to']?.toString() ?? '',
      message: json['message'] ?? '',
      timestamp: json['createdAt'] ?? json['timestamp'] ?? '',
      isMe: json['from']?.toString() == currentUserId,
    );
  }
}

class CategoryModel {
  final String id;
  final String name;
  final String? icon;
  final String? description;

  CategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'],
      description: json['description'],
    );
  }
}
