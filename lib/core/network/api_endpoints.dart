class ApiEndpoints {
  ApiEndpoints._();

  static const String upload = '/upload';
  static const String generate = '/generate';
  static String download(String outputFile) => '/download/$outputFile';
  static String status(String outputFile) => '/status/$outputFile';
  static const String health = '/health';
}
