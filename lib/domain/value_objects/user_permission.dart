/// Pure domain value object for user permissions
enum UserPermission {
  regular,
  ambassador,
  admin;

  String get displayName {
    switch (this) {
      case UserPermission.regular:
        return 'Regular';
      case UserPermission.ambassador:
        return 'Ambassador';
      case UserPermission.admin:
        return 'Admin';
    }
  }
}