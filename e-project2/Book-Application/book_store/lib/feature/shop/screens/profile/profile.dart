import 'dart:convert';
import 'package:book_store/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../controller/NetworkHelper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.id = ''});

  final String id;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  List user = [];

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  Future<http.Response> _getUser() async {
    final http.Response response =
        await Network().postData({'id': widget.id}, '/getCustomerById.php');

    setState(() {
      var res = jsonDecode(response.body);
      user = res['customer'];
    });
    return response;
  }

  @override
  void initState() {
    super.initState();
    _getUser();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildField(String label, String value) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: TSizes.spaceBtwInputFields),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: TSizes.spaceBtwInputFields),
              SizedBox(
                width: MediaQuery.of(context).size.width - 80,
                child: TextFormField(
                  initialValue: value,
                  enabled: false,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: user.isNotEmpty
          ? SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: TSizes.defultSpace),
                child: Column(
                  children: [
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: TSizes.spaceBtwSections),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(150),
                            child: SizedBox(
                              width: 150,
                              height: 150,
                              child: Image.asset('assets/images/Users/male.jpg'),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _buildField('User Name', user[0]['Name']),
                    _buildField('Email', user[0]['Email']),
                    _buildField('Password', user[0]['password']),
                    _buildField('Phone', user[0]['Phone']),
                    _buildField('Address', user[0]['Address']),
                  ],
                ),
              ),
            )
          : Center(
              child: Text(
                'Please Login First',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
    );
  }
}
