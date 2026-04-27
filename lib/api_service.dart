import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'complaint_model.dart';
import 'models.dart';
import 'constants.dart';
import 'session_manager.dart';
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final SessionManager _sessionManager = SessionManager();

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': _sessionManager.getAuthHeader(),
  };


  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.baseUrl}fields/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "username": username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }


  Future<bool> createComplaint({
    required String title,
    required String description,
    required String categoryId,
    required String areaType,
    required String zilaId,
    String? tehsilId,
    required String locationName,
    required double latitude,
    required double longitude,
    File? imageFile,
    String? mcId,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Constants.baseUrl}USER/create-complain'),
      );

      request.headers['Authorization'] = _sessionManager.getAuthHeader();

      request.fields['title'] = title;
      request.fields['description'] = description;
      request.fields['categoryId'] = categoryId;
      request.fields['areaType'] = areaType;
      request.fields['zilaId'] = zilaId;
      if (tehsilId != null) request.fields['tehsilId'] = tehsilId;
      request.fields['locationName'] = locationName;
      request.fields['latitude'] = latitude.toString();
      request.fields['longitude'] = longitude.toString();

      request.fields['mcId'] = mcId ?? '6965f25ef433c92ec75c13a6';

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );
      }

      final response = await request.send();
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Create complaint error: $e');
    }
  }


  Future<List<ComplaintModel>> getMyComplaints() async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}USER/get-complains'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List complaintsJson = data['data'] ?? [];
        return complaintsJson
            .map((json) => ComplaintModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load complaints');
      }
    } catch (e) {
      throw Exception('Get complaints error: $e');
    }
  }


  Future<bool> deleteComplaint(String complaintId) async {
    try {
      final response = await http.delete(
        Uri.parse('${Constants.baseUrl}USER/complaints/$complaintId/delete'),
        headers: _headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Delete complaint error: $e');
    }
  }


  Future<bool> updateComplaint(
      String complaintId,
      Map<String, dynamic> updates,
      ) async {
    try {
      final response = await http.put(
        Uri.parse('${Constants.baseUrl}user/complaints/$complaintId/update'),
        headers: _headers,
        body: jsonEncode(updates),
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Update complaint error: $e');
    }
  }


  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}complains/category/get'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List categoriesJson = data['data'] ?? [];
        return categoriesJson
            .map((json) => CategoryModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      throw Exception('Get categories error: $e');
    }
  }


  Future<List<Zila>> getZilas() async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}zila/all'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List zilasJson = data['data'] ?? [];
        return zilasJson.map((json) => Zila.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load zilas');
      }
    } catch (e) {
      throw Exception('Get zilas error: $e');
    }
  }


  Future<List<Tehsil>> getTehsils() async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}tehsil/all'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List tehsilsJson = [];
        if (data['tehsils'] != null) {
          tehsilsJson = data['tehsils'] as List;
        } else if (data['data'] != null && data['data'] is List) {
          tehsilsJson = data['data'] as List;
        }
        return tehsilsJson.map((json) => Tehsil.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load tehsils');
      }
    } catch (e) {
      throw Exception('Get tehsils error: $e');
    }
  }


  Future<List<NotificationModel>> getUserNotifications() async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}user/notifications'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List notificationsJson = data['data'] ?? [];
        return notificationsJson
            .map((json) => NotificationModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      throw Exception('Get notifications error: $e');
    }
  }


  Future<List<ComplaintModel>> getAssignedComplaints() async {
    final response = await http.get(
      Uri.parse('${Constants.baseUrl}employee/complaints'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      final dynamic dataField = decoded['data'];
      List list;
      if (dataField is Map && dataField['complaints'] != null) {
        list = dataField['complaints'] as List;
      } else if (dataField is List) {
        list = dataField;
      } else {
        list = [];
      }
      return list.map((e) => ComplaintModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load assigned complaints (${response.statusCode}): ${response.body}');
    }
  }


  Future<ComplaintModel> getEmployeeComplaintDetails(String complaintId) async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}employee/complaints/$complaintId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ComplaintModel.fromJson(data['data']);
      } else {
        throw Exception('Failed to load complaint details');
      }
    } catch (e) {
      throw Exception('Get complaint details error: $e');
    }
  }


  Future<bool> submitResolutionImage(String complaintId, File imageFile) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            '${Constants.baseUrl}employee/complaints/$complaintId/resolution-image'),
      );

      request.headers['Authorization'] = _sessionManager.getAuthHeader();
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );

      final response = await request.send();
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Submit resolution image error: $e');
    }
  }


  Future<EmployeeStats> getEmployeeStats() async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}employee/dashboard/stats'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        final dynamic dataField = decoded['data'];
        Map<String, dynamic> statsMap;
        if (dataField is Map && dataField['stats'] != null) {
          statsMap = dataField['stats'] as Map<String, dynamic>;
        } else if (dataField is Map) {
          statsMap = dataField.cast<String, dynamic>();
        } else {
          statsMap = {};
        }
        return EmployeeStats.fromJson(statsMap);
      } else {
        throw Exception('Failed to load stats (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Get employee stats error: $e');
    }
  }
}