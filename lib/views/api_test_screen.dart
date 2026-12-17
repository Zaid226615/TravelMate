
import 'package:material_ui/material_ui.dart';
import '../services/api_service.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  final ApiService _apiService = ApiService();

  bool isLoading = false;
  String message = 'Press a button to test the API.';
  int? statusCode;
  Map<String, dynamic>? travelData;

  void loadApiData({int? testStatusCode}) {
    setState(() {
      isLoading = true;
      message = 'Loading data...';
      statusCode = null;
      travelData = null;
    });

    _apiService.getTravelData(
      testStatusCode: testStatusCode,
    ).then((result) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        message = result['message'];
        statusCode = result['statusCode'];

        if (result['success'] == true) {
          travelData = result['data'];
        }
      });
    }, onError: (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        travelData = null;
        message = 'API Error: $error';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Integration Test'),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.travel_explore,
              size: 70,
              color: Color(0xFF00897B),
            ),

            const SizedBox(height: 20),

            const Text(
              'TravelMate API Testing',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: isLoading
                  ? null
                  : () => loadApiData(),
              icon: const Icon(Icons.cloud_download),
              label: const Text('Load API Data (200)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00897B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: isLoading
                  ? null
                  : () => loadApiData(testStatusCode: 400),
              icon: const Icon(Icons.error_outline),
              label: const Text('Test HTTP 400'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: isLoading
                  ? null
                  : () => loadApiData(testStatusCode: 500),
              icon: const Icon(Icons.warning_amber),
              label: const Text('Test HTTP 500'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),

            const SizedBox(height: 25),

            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            if (statusCode != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      const Text(
                        'HTTP Response Status',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Status Code: $statusCode',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: statusCode == 200
                              ? const Color(0xFF00897B)
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 10),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            if (travelData != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Post ID: ${travelData!['id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Title: ${travelData!['title']}',
                        style: const TextStyle(fontSize: 17),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Description: ${travelData!['body']}',
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
