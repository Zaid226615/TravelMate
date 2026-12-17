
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
  String message = 'Press the button to load API data.';
  Map<String, dynamic>? travelData;

  void loadApiData() {
    setState(() {
      isLoading = true;
      message = 'Loading data...';
    });

    _apiService.getTravelData().then((result) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        message = result['message'];

        if (result['success'] == true) {
          travelData = result['data'];
        } else {
          travelData = null;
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

      body: Padding(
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
              onPressed: isLoading ? null : loadApiData,
              icon: const Icon(Icons.cloud_download),
              label: const Text('Load API Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00897B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),

            const SizedBox(height: 25),

            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),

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
