
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'views/destination_details_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseAuth.instance.signInAnonymously();

  runApp(
    ChangeNotifierProvider(
      create: (context) => AppViewModel(),
      child: const TravelMateApp(),
    ),
  );
}

class AppViewModel extends ChangeNotifier {
  String appName = 'TravelMate';

  final List<Map<String, String>> savedDestinations = [];

  bool isSaved(Map<String, String> destination) {
    return savedDestinations.any(
          (item) => item['name'] == destination['name'],
    );
  }

  void toggleSaved(Map<String, String> destination) {
    if (isSaved(destination)) {
      savedDestinations.removeWhere(
            (item) => item['name'] == destination['name'],
      );
    } else {
      savedDestinations.add(destination);
    }

    notifyListeners();
  }

  void removeSaved(Map<String, String> destination) {
    savedDestinations.removeWhere(
          (item) => item['name'] == destination['name'],
    );
    notifyListeners();
  }
}

// MAIN APP CODE
class TravelMateApp extends StatelessWidget {
  const TravelMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TravelMate',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00897B),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7FAFA),
      ),
      home: const HomeScreen(),
    );
  }
}

// HOME SCREEN
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  String searchQuery = '';
  String selectedCategory = 'All';

  final List<Map<String, String>> destinations = [
    {
      'name': 'Sigiriya',
      'location': 'Matale, Sri Lanka',
      'category': 'Culture',
      'image':
      'https://commons.wikimedia.org/wiki/Special:FilePath/The_Lion_Rock%2C_Sigiriya%2C_Sri_Lanka.jpg',
      'description':
      'Sigiriya is an ancient rock fortress in Sri Lanka, famous for its historical ruins, beautiful gardens and stunning views.',
    },
    {
      'name': 'Ella',
      'location': 'Badulla, Sri Lanka',
      'category': 'Nature',
      'image':
      'https://www.srilankainstyle.com/storage/app/media/Locations/Ella/ella-slider-3.jpg',
      'description':
      'Ella is a beautiful hill town in Sri Lanka, known for its green mountains, waterfalls, tea plantations and scenic railway views.',
    },
    {
      'name': 'Galle Fort',
      'location': 'Galle, Sri Lanka',
      'category': 'Culture',
      'image':
      'https://upload.wikimedia.org/wikipedia/commons/b/b0/Galle_Fort_Lighthouse.jpg',
      'description':
      'Galle Fort is a historic coastal fortress in Sri Lanka, famous for its colonial architecture, charming streets and ocean views.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: selectedIndex == 2
            ? const SavedDestinationsScreen()
            : selectedIndex == 3
            ? const Center(
          child: Text(
            'Profile Coming Soon!',
            style: TextStyle(fontSize: 18),
          ),
        )
            : selectedIndex == 1
            ? buildExploreScreen()
            : buildHomeScreen(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF00897B),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // HOME CONTENT
  Widget buildHomeScreen() {
    final filteredDestinations = destinations.where((destination) {
      final matchesSearch = destination['name']!
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      final matchesCategory = selectedCategory == 'All' ||
          destination['category'] == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hello, Traveller! 👋',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      context.watch<AppViewModel>().appName,
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00695C),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2F1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.notifications_none,
                    color: Color(0xFF00796B),
                    size: 27,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'Explore the beauty of',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Sri Lanka 🇱🇰',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00897B),
              ),
            ),

            const SizedBox(height: 20),

            // SEARCH
            TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search destinations...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      searchQuery = '';
                    });
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Explore Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  categoryItem(Icons.apps, 'All'),
                  categoryItem(Icons.landscape, 'Nature'),
                  categoryItem(Icons.beach_access, 'Beaches'),
                  categoryItem(Icons.temple_buddhist, 'Culture'),
                  categoryItem(Icons.terrain, 'Adventure'),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Popular Destinations',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      searchQuery = '';
                      selectedCategory = 'All';
                    });
                  },
                  child: const Text(
                    'See All',
                    style: TextStyle(
                      color: Color(0xFF00897B),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (filteredDestinations.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 45,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No destinations found',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 255,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: filteredDestinations.length,
                  itemBuilder: (context, index) {
                    final destination =
                    filteredDestinations[index];

                    return DestinationCard(
                      destination: destination,
                      onTap: () {
                        openDestination(destination);
                      },
                    );
                  },
                ),
              ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2F1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: Color(0xFF00796B),
                    size: 32,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Travel Tip: Discover new places and create unforgettable memories!',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF00695C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // EXPLORE SCREEN
  Widget buildExploreScreen() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Explore Destinations',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Discover beautiful places in Sri Lanka.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
        ...destinations.map(
              (destination) => Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: DestinationCard(
              destination: destination,
              onTap: () {
                openDestination(destination);
              },
            ),
          ),
        ),
      ],
    );
  }

  // OPEN DESTINATION DETAILS
  void openDestination(Map<String, String> destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DestinationDetailsScreen(
          name: destination['name']!,
          location: destination['location']!,
          category: destination['category']!,
          imageUrl: destination['image']!,
          description: destination['description']!,
        ),
      ),
    );
  }

  // CATEGORY WIDGET
  Widget categoryItem(IconData icon, String name) {
    final isSelected = selectedCategory == name;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = name;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00897B)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE0F2F1),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Colors.white
                  : const Color(0xFF00897B),
              size: 20,
            ),
            const SizedBox(width: 7),
            Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color:
                isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DESTINATION CARD
class DestinationCard extends StatelessWidget {
  final Map<String, String> destination;
  final VoidCallback onTap;

  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AppViewModel>();
    final saved = viewModel.isSaved(destination);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 205,
        margin: const EdgeInsets.only(right: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: Image.network(
                    destination['image']!,
                    height: 155,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 155,
                        color: const Color(0xFFE0F2F1),
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // SAVE BUTTON
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      icon: Icon(
                        saved
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: saved ? Colors.red : Colors.grey,
                      ),
                      onPressed: () {
                        context
                            .read<AppViewModel>()
                            .toggleSaved(destination);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              saved
                                  ? '${destination['name']} removed from Saved'
                                  : '${destination['name']} added to Saved',
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination['name']!,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 15,
                        color: Color(0xFF00897B),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          destination['location']!,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// SAVED DESTINATIONS SCREEN
class SavedDestinationsScreen extends StatelessWidget {
  const SavedDestinationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AppViewModel>();
    final savedList = viewModel.savedDestinations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saved Destinations ❤️',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00695C),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${savedList.length} saved destination(s)',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: savedList.isEmpty
              ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 75,
                  color: Colors.grey,
                ),
                SizedBox(height: 15),
                Text(
                  'No saved destinations yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap the heart icon to save your favourite places.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: savedList.length,
            itemBuilder: (context, index) {
              final destination = savedList[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      destination['image']!,
                      width: 65,
                      height: 65,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 65,
                          height: 65,
                          color: const Color(0xFFE0F2F1),
                          child: const Icon(Icons.image),
                        );
                      },
                    ),
                  ),
                  title: Text(
                    destination['name']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(destination['location']!),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.favorite,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      context
                          .read<AppViewModel>()
                          .removeSaved(destination);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${destination['name']} removed from Saved',
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DestinationDetailsScreen(
                              name: destination['name']!,
                              location: destination['location']!,
                              category: destination['category']!,
                              imageUrl: destination['image']!,
                              description: destination['description']!,
                            ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
