class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class NetworkException extends ApiException {
  NetworkException([String message = 'No internet connection']) : super(message);
}

class ServerException extends ApiException {
  ServerException([String message = 'Server error', int? statusCode])
      : super(message, statusCode: statusCode);
}

class FileNotFoundException extends ApiException {
  FileNotFoundException([String message = 'File not found'])
      : super(message, statusCode: 404);
}
