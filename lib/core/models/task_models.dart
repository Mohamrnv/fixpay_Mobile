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
    return TaskModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? json['description']?.toString().substring(0, 30) ?? 'Task',
      description: json['description'] ?? '',
      service: json['categoryName'] ?? json['service'] ?? '',
      categoryId: json['categoryId']?.toString(),
      location: json['location'] ?? json['address'] ?? '',
      budget: (json['budget'] ?? json['price'] ?? 0).toDouble(),
      status: json['status'] ?? 'open',
      time: json['scheduledTime'] ?? json['time'],
      posted: json['createdAt'],
      customerId: json['userId']?.toString(),
      workerId: json['workerId']?.toString(),
      customerName: json['userName'] ?? json['customerName'],
      workerName: json['workerName'],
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
  final double price;
  final String? estimatedTime;
  final String status;

  OfferModel({
    required this.id,
    required this.taskId,
    required this.workerId,
    this.workerName,
    required this.price,
    this.estimatedTime,
    required this.status,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['_id'] ?? json['id'] ?? '',
      taskId: json['taskId']?.toString() ?? '',
      workerId: json['workerId']?.toString() ?? '',
      workerName: json['workerName'],
      price: (json['price'] ?? 0).toDouble(),
      estimatedTime: json['estimatedTime'],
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
