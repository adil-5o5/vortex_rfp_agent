import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'api_endpoints.dart';
import 'api_exceptions.dart';

class ApiClient {
  final String baseUrl;
  final http.Client _client;

  ApiClient({required this.baseUrl}) : _client = http.Client();

  Uri _uri(String path, [Map<String, String>? queryParams]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);

  /// Upload an RFP PDF file. Returns the server filename.
  Future<String> uploadRfp(
    String filePath,
    String fileName, {
    void Function(int, int)? onProgress,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri(ApiEndpoints.upload));
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        filePath,
        filename: fileName,
        contentType: MediaType('application', 'pdf'),
      ));

      final streamedResponse = await _client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw _handleError(response);
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['filename'] as String;
    } on SocketException {
      throw NetworkException();
    }
  }

  /// Trigger proposal generation. Returns the output filename.
  Future<String> generateProposal(String filename) async {
    try {
      final response = await _client.post(
        _uri(ApiEndpoints.generate, {'filename': filename}),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw _handleError(response);
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['output_file'] as String;
    } on SocketException {
      throw NetworkException();
    }
  }

  /// Check if a proposal PDF is ready for download.
  Future<bool> isProposalReady(String outputFile) async {
    try {
      final response = await _client.get(
        _uri(ApiEndpoints.status(outputFile)),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['ready'] == true;
      }
      return false;
    } on SocketException {
      throw NetworkException();
    } catch (_) {
      return false;
    }
  }

  /// Download the proposal PDF to the given save path.
  Future<File> downloadProposal(String outputFile, String savePath) async {
    try {
      final response = await _client.get(
        _uri(ApiEndpoints.download(outputFile)),
      );

      if (response.statusCode != 200) {
        throw _handleError(response);
      }

      final file = File(savePath);
      await file.writeAsBytes(response.bodyBytes);
      return file;
    } on SocketException {
      throw NetworkException();
    }
  }

  /// Health check.
  Future<bool> healthCheck() async {
    try {
      final response = await _client.get(_uri(ApiEndpoints.health));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['status'] == 'ok';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  ApiException _handleError(http.Response response) {
    final statusCode = response.statusCode;
    String message;
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      message = data['detail'] ?? 'Server error ($statusCode)';
    } catch (_) {
      message = 'Server error ($statusCode)';
    }

    if (statusCode == 404) return FileNotFoundException(message);
    return ServerException(message, statusCode);
  }

  void dispose() {
    _client.close();
  }
}
