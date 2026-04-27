class Constants{

  static const String baseUrl = 'https://complaint-system-backend.vercel.app/api/';

  static const String googleMapsApiKey = 'AIzaSyCRF0LdAemmQGCr7nnBo6uiNfXMPgDtbzI';
  static const roleEmployee = "MC_EMPLOYEE";
  static const roleUser = "user";
  static const String roleAdmin = 'admin';
  static const String keyToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String statusPending = 'pending';
  static const String statusAssigned = 'assigned';
  static const String statusInProgress = 'in_progress';
  static const String statusResolved = 'resolved';

  static const String areaTypeUrban = 'urban';
  static const String areaTypeRural = 'rural';
  static bool isValidRole(String? role) {
    return role != null &&
        (role == roleUser || role == roleEmployee || role == roleAdmin);
  }
  static bool isPublicRole(String? role) {
    return role == roleUser;
  }
  static bool requiresAdminToCreate(String? role) {
    return role == roleEmployee || role == roleAdmin;
  }
}