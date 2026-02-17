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
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: const Color.fromARGB(255, 255, 255, 255),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
          bodySmall: TextStyle(color: Colors.white),
        ),
        appBarTheme: const AppBarTheme(
          color: Colors.red,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle:
              TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
  int bookCount = 0;
  int categoryCount = 0;
  Map<String, int> categoryBookCount =
      {}; // To store the count of books per category

  @override
  void initState() {
    super.initState();
    fetchCounts();
  }

  // Fetch the count of users, books, categories, and books in each category
  void fetchCounts() async {
    // Fetch the number of users
    final userSnapshot =
        await FirebaseFirestore.instance.collection('users').get();
    setState(() {
      userCount = userSnapshot.docs.length;
    });

    // Fetch the number of books
    final bookSnapshot =
        await FirebaseFirestore.instance.collection('Attractions').get();
    setState(() {
      bookCount = bookSnapshot.docs.length;
    });

    // Fetch the number of categories
    final categorySnapshot =
        await FirebaseFirestore.instance.collection('cities').get();
    setState(() {
      categoryCount = categorySnapshot.docs.length;
    });

    // Fetch the number of books in each category
    fetchCategoryCounts();
  }

  // Fetch books per category and count them
  void fetchCategoryCounts() async {
    final bookSnapshot =
        await FirebaseFirestore.instance.collection('Attractions').get();
    Map<String, int> categoryCounts = {};

    for (var doc in bookSnapshot.docs) {
      final categoryId =
          doc['cat_id']; // Assuming 'cat_id' links to the category of the book

      if (categoryCounts.containsKey(categoryId)) {
        categoryCounts[categoryId] = categoryCounts[categoryId]! + 1;
      } else {
        categoryCounts[categoryId] = 1;
      }
    }

    setState(() {
      categoryBookCount = categoryCounts;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.deepPurple,
      ),
      drawer: const DashboardDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Broad Welcome Banner with Image at Bottom
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.purple, Colors.deepPurple],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    'Welcome to the Admin Dashboard!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                            color: Colors.black.withOpacity(0.7),
                            offset: const Offset(3, 3),
                            blurRadius: 5),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Data Cards in Grid Layout
            Expanded(
              child: GridView.count(
                crossAxisCount: 2, // Two cards in one row
                crossAxisSpacing: 12,
                mainAxisSpacing: 24,
                childAspectRatio:
                    0.99, // Adjust the size of the cards (make them smaller)
                children: [
                  // Total Users Card
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Colors.deepPurple,
                            Colors.white
                          ], // Gradient colors for the Users card
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: ListTile(
                          leading:
                              const Icon(Icons.person, color: Colors.white, size: 40),
                          title: const Text('Users',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 20)),
                          subtitle: Text(userCount.toString(),
                              style:
                                  const TextStyle(color: Colors.white, fontSize: 36)),
                        ),
                      ),
                    ),
                  ),

                  // Total Books Card with Gradient
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Colors.deepPurple,
                            Colors.white
                          ], // Gradient colors for the Books card
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: ListTile(
                          leading:
                              const Icon(Icons.place, color: Colors.white, size: 40),
                          title: const Text('Attractions',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 20)),
                          subtitle: Text(bookCount.toString(),
                              style:
                                  const TextStyle(color: Colors.white, fontSize: 36)),
                        ),
                      ),
                    ),
                  ),

                  // Total Categories Card with Gradient
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Colors.deepPurple,
                            Colors.white
                          ], // Gradient colors for the Categories card
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: ListTile(
                          leading: const Icon(Icons.location_city,
                              color: Colors.white, size: 40),
                          title: const Text('Cities',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 20)),
                          subtitle: Text(categoryCount.toString(),
                              style:
                                  const TextStyle(color: Colors.white, fontSize: 36)),
                        ),
                      ),
                    ),
                  ),

                  // Displaying the count of books per category dynamically
                  ...categoryBookCount.entries.map((entry) {
                    return Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Colors.deepPurple,
                              Colors.white
                            ], // Gradient colors for the Categories card
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: ListTile(
                            leading: const Icon(Icons.location_city,
                                color: Colors.white, size: 40),
                            title: Text('Cities: ${entry.key}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 20)),
                            subtitle: Text('Attractions: ${entry.value}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 36)),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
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
        decoration: BoxDecoration(
          color: Colors.black,
          boxShadow: [
            BoxShadow(
              color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.7),
              spreadRadius: 5,
              blurRadius: 15,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: Colors.deepPurple,
              ),
              accountName: Text('Admin', style: TextStyle(color: Colors.white)),
              accountEmail: Text('admin@gmail.com',
                  style: TextStyle(color: Colors.white)),
              currentAccountPicture: CircleAvatar(
                backgroundImage:
                    NetworkImage('https://example.com/your-image.jpg'),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person, color: Colors.white),
                    title: const Text('User Management',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => const FetchData()));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.book, color: Colors.white),
                    title: const Text('Attractions',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const Attractions()));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_city, color: Colors.white),
                    title:
                        const Text('Cities', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (buildr) => const cities()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.restaurant, color: Colors.white),
                    title: const Text('Restaurants',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (buildr) => const Restaurants()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.hotel, color: Colors.white),
                    title:
                        const Text('Hotels', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (buildr) => const Hotels()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.place, color: Colors.white),
                    title: const Text('Lahore Attractions',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (buildr) => const Lahore()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.place, color: Colors.white),
                    title: const Text('Karachi Attractions',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (buildr) => const karachi()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.place, color: Colors.white),
                    title: const Text('Islamabad Attractions',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (buildr) => const Islamabad()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.place, color: Colors.white),
                    title: const Text('Multan Attractions',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (buildr) => const multan()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.place, color: Colors.white),
                    title: const Text('Abbottabad Attractions',
                        style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (buildr) => const abbottabad()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.white),
                    title:
                        const Text('Logout', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      // Logout functionality can go here
                    },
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
