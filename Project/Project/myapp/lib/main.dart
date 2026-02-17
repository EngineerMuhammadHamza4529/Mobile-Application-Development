import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/Islamabad.dart';
import 'package:myapp/abbottabad.dart';
import 'package:myapp/cities.dart';
import 'package:myapp/firebase_options.dart';
import 'package:myapp/hotels.dart';
import 'package:myapp/karachi.dart';
import 'package:myapp/lahore.dart';
import 'package:myapp/multan.dart';
import 'package:myapp/product.dart';
import 'package:myapp/read_data.dart';
import 'package:myapp/restaurants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF333333)),
          bodyMedium: TextStyle(color: Color(0xFF333333)),
          bodySmall: TextStyle(color: Color(0xFF333333)),
        ),
        appBarTheme: const AppBarTheme(
          color: Color(0xFF2E7D32),
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
          elevation: 0,
        ),
        cardTheme: CardTheme(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const AdminScreen(),
    );
  }
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int userCount = 0;
  int attractionCount = 0;
  int cityCount = 0;
  Map<String, int> cityAttractionCount = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCounts();
  }

  void fetchCounts() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Fetch the number of users
      final userSnapshot =
          await FirebaseFirestore.instance.collection('users').get();

      // Fetch the number of attractions
      final attractionSnapshot =
          await FirebaseFirestore.instance.collection('Attractions').get();

      // Fetch the number of cities
      final citySnapshot =
          await FirebaseFirestore.instance.collection('cities').get();

      // Count attractions per city
      Map<String, int> cityCounts = {};
      for (var doc in attractionSnapshot.docs) {
        final cityId = doc['cat_id'];
        if (cityCounts.containsKey(cityId)) {
          cityCounts[cityId] = cityCounts[cityId]! + 1;
        } else {
          cityCounts[cityId] = 1;
        }
      }

      setState(() {
        userCount = userSnapshot.docs.length;
        attractionCount = attractionSnapshot.docs.length;
        cityCount = citySnapshot.docs.length;
        cityAttractionCount = cityCounts;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching data: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchCounts,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      drawer: const DashboardDrawer(),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome to Admin Dashboard',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Manage your application efficiently',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Stats Overview
                  const Text(
                    'Overview',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stats Cards
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.2,
                      children: [
                        _buildStatCard(
                          title: 'Total Users',
                          count: userCount,
                          icon: Icons.people,
                          color: const Color(0xFF2E7D32),
                        ),
                        _buildStatCard(
                          title: 'Total Attractions',
                          count: attractionCount,
                          icon: Icons.place,
                          color: const Color(0xFF4CAF50),
                        ),
                        _buildStatCard(
                          title: 'Total Cities',
                          count: cityCount,
                          icon: Icons.location_city,
                          color: const Color(0xFF8BC34A),
                        ),
                        _buildStatCard(
                          title: 'Active Sessions',
                          count: 24, // Placeholder value
                          icon: Icons.devices,
                          color: const Color(0xFF689F38),
                        ),
                      ],
                    ),
                  ),

                  // City-wise Attractions
                  const SizedBox(height: 20),
                  const Text(
                    'Attractions by City',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    flex: 2,
                    child: ListView.builder(
                      itemCount: cityAttractionCount.entries.length,
                      itemBuilder: (context, index) {
                        final entry =
                            cityAttractionCount.entries.elementAt(index);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFE8F5E9),
                              ),
                              child: const Icon(
                                Icons.location_on,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                            title: Text(
                              'City ID: ${entry.key}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text('${entry.value} attractions'),
                            trailing: Chip(
                              label: Text(
                                entry.value.toString(),
                                style: const TextStyle(color: Colors.white),
                              ),
                              backgroundColor: const Color(0xFF4CAF50),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardDrawer extends StatelessWidget {
  const DashboardDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Admin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'admin@gmail.com',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(
                    icon: Icons.dashboard,
                    title: 'Dashboard',
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildDrawerItem(
                    icon: Icons.people,
                    title: 'User Management',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const FetchData()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.place,
                    title: 'Attractions',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const Attractions()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.location_city,
                    title: 'Cities',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const cities()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.restaurant,
                    title: 'Restaurants',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const Restaurants()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.hotel,
                    title: 'Hotels',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const Hotels()),
                      );
                    },
                  ),
                  const Divider(height: 20, thickness: 1),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'City Attractions',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildDrawerItem(
                    icon: Icons.location_on,
                    title: 'Lahore',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const Lahore()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.location_on,
                    title: 'Karachi',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const karachi()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.location_on,
                    title: 'Islamabad',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const Islamabad()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.location_on,
                    title: 'Multan',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const multan()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.location_on,
                    title: 'Abbottabad',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const abbottabad()),
                      );
                    },
                  ),
                  const Divider(height: 20, thickness: 1),
                  _buildDrawerItem(
                    icon: Icons.settings,
                    title: 'Settings',
                    onTap: () {},
                  ),
                  _buildDrawerItem(
                    icon: Icons.logout,
                    title: 'Logout',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: const Color(0xFF2E7D32),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Color(0xFF333333)),
      ),
      onTap: onTap,
      hoverColor: const Color(0xFFE8F5E9),
    );
  }
}
