class CategoryModel {
  final String id;
  final String name;
  final String? description;
  final String? icon;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.icon,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      icon: json['icon'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      if (description != null) 'description': description,
      if (icon != null) 'icon': icon,
    };
  }
}

class Zila {
  final String id;
  final String name;
  final String? code;

  Zila({
    required this.id,
    required this.name,
    this.code,
  });

  factory Zila.fromJson(Map<String, dynamic> json) {
    return Zila(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      if (code != null) 'code': code,
    };
  }
}

class Tehsil {
  final String id;
  final String name;
  final String? zilaId;
  final String? zilaName;
  final String? code;

  Tehsil({
    required this.id,
    required this.name,
    this.zilaId,
    this.zilaName,
    this.code,
  });

  factory Tehsil.fromJson(Map<String, dynamic> json) {

    String? parsedZilaId;
    String? parsedZilaName;
    final rawZila = json['zilaId'];
    if (rawZila is Map<String, dynamic>) {
      parsedZilaId = rawZila['_id'] ?? rawZila['id'];
      parsedZilaName = rawZila['name'];
    } else if (rawZila is String) {
      parsedZilaId = rawZila;
    }

    return Tehsil(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      zilaId: parsedZilaId,
      zilaName: parsedZilaName,
      code: json['code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      if (zilaId != null) 'zilaId': zilaId,
      if (code != null) 'code': code,
    };
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? zilaId;
  final String? tehsilId;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.zilaId,
    this.tehsilId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      phone: json['phone'],
      zilaId: json['zilaId'],
      tehsilId: json['tehsilId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'role': role,
      if (phone != null) 'phone': phone,
      if (zilaId != null) 'zilaId': zilaId,
      if (tehsilId != null) 'tehsilId': tehsilId,
    };
  }
}


class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final String? complaintId;
  final bool isRead;
  final String createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.complaintId,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'info',
      complaintId: json['complaintId'],
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'message': message,
      'type': type,
      if (complaintId != null) 'complaintId': complaintId,
      'isRead': isRead,
      'createdAt': createdAt,
    };
  }
}

class EmployeeStats {
  final int totalAssigned;
  final int inProgress;
  final int resolved;
  final int pending;

  EmployeeStats({
    this.totalAssigned = 0,
    this.inProgress = 0,
    this.resolved = 0,
    this.pending = 0,
  });

  factory EmployeeStats.fromJson(Map<String, dynamic> json) {
    return EmployeeStats(
      totalAssigned: json['totalAssigned'] ?? 0,
      inProgress: json['inProgress'] ?? 0,

      resolved: (json['resolvedByEmployee'] ?? json['resolved'] ?? 0),
      pending: json['pending'] ?? 0,
    );
  }}