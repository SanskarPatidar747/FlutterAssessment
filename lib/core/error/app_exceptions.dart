class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, [this.code]);

  @override
  String toString() => message;
}

class AppDatabaseException extends AppException {
  AppDatabaseException(String message, [String? code]) : super(message, code);
}

class ValidationException extends AppException {
  ValidationException(String message) : super(message);
}
