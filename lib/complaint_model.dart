import 'package:intl/intl.dart';

class ComplaintModel {
  final String? id;
  final String title;
  final String description;
  final String categoryId;
  final String? categoryName;
  final String? from;
  final String areaType;
  final String zilaId;
  final String? tehsilId;
  final double latitude;
  final double longitude;
  final String locationName;
  final String? image;
  final String status;
  final String? createdAt;
  final String? userName;
  final String? mcId;

  ComplaintModel({
    this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    this.categoryName,
    this.from,
    required this.areaType,
    required this.zilaId,
    this.tehsilId,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    this.image,
    this.status = 'pending',
    this.createdAt,
    this.userName,
    this.mcId,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {

    double lat = 0.0;
    double lng = 0.0;
    final rawLocation = json['location'];
    if (rawLocation is Map && rawLocation['coordinates'] is List) {
      final coords = rawLocation['coordinates'] as List;
      if (coords.length >= 2) {
        lng = _toDouble(coords[0]);
        lat = _toDouble(coords[1]);
      }
    } else {
      lat = _toDouble(json['latitude']);
      lng = _toDouble(json['longitude']);
    }


    String zilaIdStr = '';
    final rawZila = json['zilaId'];
    if (rawZila is Map) {
      zilaIdStr = rawZila['_id']?.toString() ?? rawZila['id']?.toString() ?? '';
    } else if (rawZila is String) {
      zilaIdStr = rawZila;
    }


    String? tehsilIdStr;
    final rawTehsil = json['tehsilId'];
    if (rawTehsil is Map) {
      tehsilIdStr = rawTehsil['_id']?.toString() ?? rawTehsil['id']?.toString();
    } else if (rawTehsil is String) {
      tehsilIdStr = rawTehsil;
    }


    String categoryIdStr = '';
    final rawCat = json['categoryId'];
    if (rawCat is Map) {
      categoryIdStr = rawCat['_id']?.toString() ?? rawCat['id']?.toString() ?? '';
    } else if (rawCat is String) {
      categoryIdStr = rawCat;
    }


    String? userNameStr = json['userName'];
    if (userNameStr == null) {
      final volunteer = json['createdByVolunteerId'];
      if (volunteer is Map) {
        userNameStr = volunteer['name']?.toString();
      }
    }

    return ComplaintModel(
      id: json['_id'] ?? json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      categoryId: categoryIdStr,
      categoryName: json['categoryName'],
      from: json['from'],
      areaType: json['areaType'] ?? 'urban',
      zilaId: zilaIdStr,
      tehsilId: tehsilIdStr,
      latitude: lat,
      longitude: lng,
      locationName: json['locationName'] ?? '',
      image: json['images'] ?? json['image'],
      status: json['status'] ?? 'pending',
      createdAt: json['createdAt'],
      userName: userNameStr,
      mcId: json['mcId'],
    );
  }


  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      if (categoryName != null) 'categoryName': categoryName,
      if (from != null) 'from': from,
      'areaType': areaType,
      'zilaId': zilaId,
      if (tehsilId != null) 'tehsilId': tehsilId,
      'latitude': latitude,
      'longitude': longitude,
      'locationName': locationName,
      if (image != null) 'images': image,
      'status': status,
      if (createdAt != null) 'createdAt': createdAt,
      if (userName != null) 'userName': userName,
      if (mcId != null) 'mcId': mcId,
    };
  }

  String getFormattedCreatedAt() {
    if (createdAt == null || createdAt!.isEmpty) return 'N/A';

    try {
      final DateTime dateTime = DateTime.parse(createdAt!);
      final DateFormat formatter = DateFormat('dd MMM yyyy, HH:mm');
      return formatter.format(dateTime);
    } catch (e) {
      return createdAt!;
    }
  }

  String getUserDisplayName() {
    return userName ?? 'Unknown User';
  }

  String getCategoryDisplayName() {
    return categoryName ?? 'N/A';
  }

  ComplaintModel copyWith({
    String? id,
    String? title,
    String? description,
    String? categoryId,
    String? categoryName,
    String? from,
    String? areaType,
    String? zilaId,
    String? tehsilId,
    double? latitude,
    double? longitude,
    String? locationName,
    String? image,
    String? status,
    String? createdAt,
    String? userName,
    String? mcId,
  }) {
    return ComplaintModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      from: from ?? this.from,
      areaType: areaType ?? this.areaType,
      zilaId: zilaId ?? this.zilaId,
      tehsilId: tehsilId ?? this.tehsilId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      image: image ?? this.image,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      userName: userName ?? this.userName,
      mcId: mcId ?? this.mcId,
    );
  }
}