// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:work/Home.dart';
// import 'package:work/Karachi.dart';
// import 'package:work/lahore.dart';
// import 'package:work/login.dart';
// import 'package:work/signup.dart';

// class Lp extends StatefulWidget {
//   const Lp({super.key});

//   @override
//   State<Lp> createState() => _LpState();
// }

// class _LpState extends State<Lp> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         fit: StackFit.expand, // Ensures the stack covers the entire screen
//         children: [
//           // Background Image
//           Image.asset(
//             "assets/images/pakistan's-most-famous-historic-monument-minar-e-pakistan-illuminated-440nw-10963713h.jpg",
//             fit: BoxFit.cover, // Ensures the image covers the entire screen
//           ),
//           // Apply a blur effect (using BackdropFilter)
//           BackdropFilter(
//             filter:
//                 ImageFilter.blur(sigmaX: 5, sigmaY: 5), // Adjust blur intensity
//             child: Container(
//               color: Colors.black
//                   .withOpacity(0.3), // Semi-transparent dark overlay
//             ),
//           ),
//           // Scrollable Content
//           SingleChildScrollView(
//             child: Align(
//               alignment: Alignment.center, // Align content to the center
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Logo Image
//                   Image.asset(
//                     'assets/images/logoLP.png',
//                     width: 500,
//                   ),
//                   const SizedBox(height: 100),
//                   const Text(
//                     "Discover the hidden gems, rich culture, & dynamic spirit of Pakistan's most captivating cities!",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 15,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   SizedBox(
//                     width: 200, // Fixed width for the button
//                     height: 50, // Fixed height for the button
//                     child: ElevatedButton(
//                       onPressed: () {
//                         // Navigate to the Login page
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => login(),
//                           ),
//                         );
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor:
//                             Colors.white, // Button background color
//                         shape: RoundedRectangleBorder(
//                           borderRadius:
//                               BorderRadius.circular(10), // Rounded corners
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.person,
//                             color: Colors.black,
//                           ),
//                           SizedBox(width: 10),
//                           Text(
//                             "Login",
//                             style: TextStyle(
//                               color: Colors.black,
//                               fontWeight: FontWeight.bold,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10), // Spacing between buttons
//                   // Register Button
//                   SizedBox(
//                     width: 200, // Fixed width for the button
//                     height: 50, // Fixed height for the button
//                     child: ElevatedButton(
//                       onPressed: () {
//                         // Navigate to the Register page
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => const Signup(),
//                           ),
//                         );
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor:
//                             Colors.deepPurple, // Button background color
//                         shape: RoundedRectangleBorder(
//                           borderRadius:
//                               BorderRadius.circular(10), // Rounded corners
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.person_add,
//                             color: Colors.white,
//                           ),
//                           SizedBox(
//                             width: 10,
//                           ),
//                           Text(
//                             "Signup",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   TextButton(
//                     onPressed: () {
//                       // Navigate to the Home page
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => const Home()),
//                       );
//                     },
//                     style: TextButton.styleFrom(
//                       padding: EdgeInsets.zero, // Remove default padding
//                       tapTargetSize: MaterialTapTargetSize
//                           .shrinkWrap, // Reduce tap target size
//                     ),
//                     child: const Text(
//                       "Continue as a Guest?",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 15,
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold, // Make the text bold
//                         decoration: TextDecoration.underline, // Add underline
//                         decorationColor: Colors.white, // Underline color
//                         decorationThickness: 1.5, // Underline thickness
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:work/login.dart';
import 'package:work/signup.dart';

class Lp extends StatefulWidget {
  const Lp({super.key});

  @override
  State<Lp> createState() => _LpState();
}

class _LpState extends State<Lp> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // Background with image + gradient overlay
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                  "https://upload.wikimedia.org/wikipedia/commons/9/91/Faisal_Mosque_-_Bird%27s_Eye_View.jpg",
                ),
                fit: BoxFit.cover,
                alignment: Alignment.center, // 👈 Mosque center me aa jayegi
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.green.shade900.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),

          // Main content
          Column(
            children: [
              SizedBox(height: screenHeight * 0.22),

              // Logo with animation
              ScaleTransition(
                scale: _animation,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.network(
                      "https://i5.walmartimages.com/seo/Round-Pakistani-Flag-Sticker-Decal-Self-Adhesive-Vinyl-Weatherproof-Made-in-USA-pakistan-pak-pk-circle_6d393b6d-b7b2-416b-a211-b40384eeabfe.cbf2e44e2471d1fc751223a9d33a3b6d.jpeg?odnHeight=768&odnWidth=768&odnBg=FFFFFF",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Title
              FadeTransition(
                opacity: _animation,
                child: Text(
                  "Pakistan City Guide",
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 12,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Tagline
              FadeTransition(
                opacity: _animation,
                child: Text(
                  "Discover the beauty of Pakistan",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white.withOpacity(0.85),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),

              const Spacer(),

              // Bottom container
              Container(
                width: screenWidth,
                padding: const EdgeInsets.all(30.0),
                decoration: BoxDecoration(
                  color: Colors.green.shade800.withOpacity(0.95),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 25,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Feature icons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildFeatureIcon(Icons.place, "Attractions"),
                        _buildFeatureIcon(Icons.restaurant, "Restaurants"),
                        _buildFeatureIcon(Icons.event, "Events"),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Description
                    Text(
                      "Explore top attractions, restaurants, events, and hidden gems across Pakistan's beautiful cities with our interactive guide!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Buttons
                    Column(
                      children: [
                        // Signup button
                      
                        // Login button
                        SizedBox(
                          width: screenWidth * 0.8,
                          height: 42,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const login()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                                side: const BorderSide(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              "Sign In",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Footer text
                  
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(2, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 30,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
