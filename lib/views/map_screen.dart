
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  LatLng? currentLocation;
  List<LatLng> routePoints = [];

  bool isLoadingLocation = false;
  bool isLoadingRoute = false;

  String? selectedDestination;

  final List<Map<String, dynamic>> destinations = const [
    {
      'name': 'Sigiriya',
      'location': 'Matale',
      'position': LatLng(7.9570, 80.7603),
    },
    {
      'name': 'Ella',
      'location': 'Badulla',
      'position': LatLng(6.8667, 81.0466),
    },
    {
      'name': 'Galle Fort',
      'location': 'Galle',
      'position': LatLng(6.0260, 80.2170),
    },
    {
      'name': 'Kandy',
      'location': 'Kandy',
      'position': LatLng(7.2906, 80.6337),
    },
    {
      'name': 'Nuwara Eliya',
      'location': 'Nuwara Eliya',
      'position': LatLng(6.9497, 80.7891),
    },
  ];

  Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enable your device location.'),
        ),
      );
      return null;
    }

    LocationPermission permission =
    await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location permission was denied.'),
        ),
      );
      return null;
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Location permission is permanently denied. Enable it in Settings.',
          ),
          action: SnackBarAction(
            label: 'Settings',
            onPressed: () {
              Geolocator.openAppSettings();
            },
          ),
        ),
      );
      return null;
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  Future<void> getRoute(
      Map<String, dynamic> destination,
      ) async {
    setState(() {
      isLoadingRoute = true;
      routePoints = [];
      selectedDestination = destination['name'] as String;
    });

    try {
      Position? position = await getCurrentPosition();

      if (position == null) {
        if (mounted) {
          setState(() {
            isLoadingRoute = false;
          });
        }
        return;
      }

      final LatLng start = LatLng(
        position.latitude,
        position.longitude,
      );

      final LatLng end = destination['position'] as LatLng;

      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
            '${start.longitude},${start.latitude};'
            '${end.longitude},${end.latitude}'
            '?overview=full&geometries=geojson',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['routes'] == null ||
            (data['routes'] as List).isEmpty) {
          throw Exception('No route found.');
        }

        final coordinates =
        data['routes'][0]['geometry']['coordinates'] as List;

        final List<LatLng> points = coordinates.map((point) {
          return LatLng(
            (point[1] as num).toDouble(),
            (point[0] as num).toDouble(),
          );
        }).toList();

        if (!mounted) return;

        setState(() {
          currentLocation = start;
          routePoints = points;
          isLoadingRoute = false;
        });

        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(points),
            padding: const EdgeInsets.all(55),
            maxZoom: 13,
          ),
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Route loaded to ${destination['name']}',
            ),
          ),
        );
      } else {
        throw Exception(
          'Routing service error: ${response.statusCode} '
              '${response.body}',
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingRoute = false;
        routePoints = [];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load route: $error'),
        ),
      );
    }
  }

  Future<void> showDestinationDetails(
      Map<String, dynamic> destination,
      ) async {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                destination['name'] as String,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(destination['location'] as String),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00897B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                  onPressed: isLoadingRoute
                      ? null
                      : () {
                    Navigator.pop(sheetContext);
                    getRoute(destination);
                  },
                  icon: const Icon(Icons.directions),
                  label: const Text('Get Route'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> showMyLocation() async {
    if (isLoadingLocation) return;

    setState(() {
      isLoadingLocation = true;
    });

    try {
      Position? position = await getCurrentPosition();

      if (position == null) {
        if (mounted) {
          setState(() {
            isLoadingLocation = false;
          });
        }
        return;
      }

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        currentLocation = location;
        isLoadingLocation = false;
      });

      _mapController.move(location, 14);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to get location: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Sri Lanka Map'),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: LatLng(7.8731, 80.7718),
              initialZoom: 6,
            ),
            children: [
              TileLayer(
                urlTemplate:
                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                'lk.esoft.e165545.travelmate',
              ),

              if (routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 5,
                      color: Colors.blue,
                    ),
                  ],
                ),

              MarkerLayer(
                markers: [
                  ...destinations.map((destination) {
                    return Marker(
                      point: destination['position'] as LatLng,
                      width: 50,
                      height: 60,
                      child: GestureDetector(
                        onTap: () {
                          getRoute(destination);
                        },
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 42,
                        ),
                      ),
                    );
                  }),

                  if (currentLocation != null)
                    Marker(
                      point: currentLocation!,
                      width: 55,
                      height: 55,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 38,
                      ),
                    ),
                ],
              ),

              Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(6),
                  child: const Text(
                    '© OpenStreetMap contributors',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ],
          ),

          Positioned(
            right: 15,
            top: 15,
            child: FloatingActionButton(
              heroTag: 'myLocationButton',
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF00897B),
              onPressed:
              isLoadingLocation ? null : showMyLocation,
              child: isLoadingLocation
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Icon(Icons.my_location),
            ),
          ),

          if (isLoadingRoute)
            Positioned(
              top: 15,
              left: 15,
              right: 75,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text('Finding route...'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (selectedDestination != null &&
              routePoints.isNotEmpty)
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Route to $selectedDestination',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
