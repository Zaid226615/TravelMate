
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class MyTripPlansScreen extends StatefulWidget {
  const MyTripPlansScreen({super.key});

  @override
  State<MyTripPlansScreen> createState() =>
      _MyTripPlansScreenState();
}

class _MyTripPlansScreenState extends State<MyTripPlansScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  late Future<List<Map<String, dynamic>>> _tripPlansFuture;

  @override
  void initState() {
    super.initState();
    _loadTripPlans();
  }

  void _loadTripPlans() {
    _tripPlansFuture = _firestoreService.getTripPlans();
  }

  void _refreshTrips() {
    setState(() {
      _loadTripPlans();
    });
  }

  String _formatDate(dynamic date) {
    if (date is Timestamp) {
      final value = date.toDate();
      return '${value.day}/${value.month}/${value.year}';
    }

    return 'Date unavailable';
  }

  // Edit Trip
  void _editTripPlan(Map<String, dynamic> trip) {
    final nameController = TextEditingController(
      text: trip['destinationName'] ?? '',
    );

    final locationController = TextEditingController(
      text: trip['location'] ?? '',
    );

    final notesController = TextEditingController(
      text: trip['notes'] ?? '',
    );

    DateTime selectedDate =
    (trip['travelDate'] as Timestamp).toDate();

    int travellers = trip['travellers'] ?? 1;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Edit Trip Plan'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Destination',
                      ),
                    ),
                    TextField(
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                      ),
                    ),
                    const SizedBox(height: 15),
                    OutlinedButton.icon(
                      onPressed: () {
                        showDatePicker(
                          context: dialogContext,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(
                            const Duration(days: 3650),
                          ),
                        ).then((date) {
                          if (date != null) {
                            updateDialog(() {
                              selectedDate = date;
                            });
                          }
                        });
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        'Date: ${_formatDate(Timestamp.fromDate(selectedDate))}',
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('Number of Travellers'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: travellers > 1
                              ? () {
                            updateDialog(() {
                              travellers--;
                            });
                          }
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '$travellers',
                          style: const TextStyle(fontSize: 18),
                        ),
                        IconButton(
                          onPressed: travellers < 20
                              ? () {
                            updateDialog(() {
                              travellers++;
                            });
                          }
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Travel Notes',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.trim().isEmpty ||
                        locationController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all required fields.'),
                        ),
                      );
                      return;
                    }

                    _firestoreService.updateTripPlan(
                      documentId: trip['id'],
                      destinationName: nameController.text.trim(),
                      location: locationController.text.trim(),
                      travelDate: selectedDate,
                      travellers: travellers,
                      notes: notesController.text.trim(),
                    ).then((_) {

                      if (!mounted || !dialogContext.mounted) return;

                      Navigator.pop(dialogContext);

                      setState(() {
                        _loadTripPlans();
                      });

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Trip Plan Updated Successfully!'),
                        ),
                      );
                    }, onError: (error) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text('Update failed: $error'),
                        ),
                      );
                    });
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // DELETE TRIP PLAN
  void _deleteTripPlan(Map<String, dynamic> trip) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Trip Plan?'),
          content: Text(
            'Do you want to delete ${trip['destinationName']} trip plan?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                _firestoreService.deleteTripPlan(
                  trip['id'],
                ).then((_) {
                  if (!mounted) return;

                  _refreshTrips();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Trip Plan Deleted Successfully!'),
                    ),
                  );
                }, onError: (error) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Delete failed: $error'),
                    ),
                  );
                });
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        title: const Text('My Trip Plans'),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _refreshTrips,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _tripPlansFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading trips: ${snapshot.error}'),
            );
          }

          final trips = snapshot.data ?? [];

          if (trips.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.map_outlined,
                    size: 75,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No Trip Plans Yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Create your first travel plan!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: trips.length,
            itemBuilder: (context, index) {
              final trip = trips[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Color(0xFF00897B),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              trip['destinationName'] ?? '',
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('Location: ${trip['location'] ?? ''}'),
                      const SizedBox(height: 6),
                      Text(
                        'Travel Date: ${_formatDate(trip['travelDate'])}',
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Travellers: ${trip['travellers'] ?? 1}',
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Notes: ${trip['notes'] ?? 'None'}',
                      ),
                      const Divider(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => _editTripPlan(trip),
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit'),
                          ),
                          TextButton.icon(
                            onPressed: () => _deleteTripPlan(trip),
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            label: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
