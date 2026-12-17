
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client})
      : _client = client ?? http.Client();

  Future<Map<String, dynamic>> getTravelData({
    int? testStatusCode,
  }) async {
    String apiUrl;

    if (testStatusCode == 400) {
      apiUrl = 'https://httpbin.org/status/400';
    } else if (testStatusCode == 500) {
      apiUrl = 'https://httpbin.org/status/500';
    } else {
      apiUrl = 'https://jsonplaceholder.typicode.com/posts/1';
    }

    final url = Uri.parse(apiUrl);

    try {
      final response = await _client.get(url);

      if (response.statusCode == 100) {
        return {
          'success': false,
          'statusCode': 100,
          'message': 'Continue - Informational Response.',
        };
      } else if (response.statusCode == 200) {
        return {
          'success': true,
          'statusCode': 200,
          'message': 'Data loaded successfully.',
          'data': jsonDecode(response.body),
        };
      } else if (response.statusCode == 400) {
        return {
          'success': false,
          'statusCode': 400,
          'message': 'Bad Request - Client Error.',
        };
      } else if (response.statusCode == 500) {
        return {
          'success': false,
          'statusCode': 500,
          'message': 'Internal Server Error.',
        };
      } else {
        return {
          'success': false,
          'statusCode': response.statusCode,
          'message':
          'Unexpected response: ${response.statusCode}',
        };
      }
    } catch (error) {
      return {
        'success': false,
        'message': 'Network Error: $error',
      };
    }
  }
}
