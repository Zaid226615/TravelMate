
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:travelmate/services/api_service.dart';

void main() {
  test('HTTP 100 Informational Response Test', () async {
    final mockClient = MockClient((request) async {
      return http.Response('', 100);
    });

    final apiService = ApiService(client: mockClient);

    final result = await apiService.getTravelData();

    expect(result['statusCode'], 100);
    expect(
      result['message'],
      'Continue - Informational Response.',
    );
    expect(result['success'], false);

    mockClient.close();
  });
}
