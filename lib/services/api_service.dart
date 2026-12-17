
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // GET API Request code
  Future<Map<String, dynamic>> getTravelData() async {
    final url = Uri.parse(
      'https://jsonplaceholder.typicode.com/posts/1',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': 'Data loaded successfully.',
        'data': jsonDecode(response.body),
      };
    } else if (response.statusCode == 400) {
      return {
        'success': false,
        'message': 'Bad Request (400).',
      };
    } else if (response.statusCode >= 500) {
      return {
        'success': false,
        'message': 'Server Error (${response.statusCode}).',
      };
    } else {
      return {
        'success': false,
        'message': 'Unexpected response: ${response.statusCode}',
      };
    }
  }
}
