import 'package:airloo/pages/signup_page.dart';
import 'package:airloo/pages/login_page.dart';
import 'package:airloo/pages/dashboard_page.dart';
import 'package:airloo/models/health_profile.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AirlooApp());
}

class AirlooApp extends StatelessWidget {
  const AirlooApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Airloo',
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _needsSignup = true;
  bool _isLoggedIn = false;
  HealthProfile? _healthProfile;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    final bool hasCompletedSignup = prefs.getBool('hasCompletedSignup') ?? false;
    final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    
    // **FIX:** Retrieve the user's name from SharedPreferences
    final String? userName = prefs.getString('userName');

    final int? age = prefs.getInt('age');
    final String? activityLevel = prefs.getString('activityLevel');
    final List<String> conditions = prefs.getStringList('conditions') ?? [];
    final String? smokingStatus = prefs.getString('smokingStatus');
    final String? occupation = prefs.getString('occupation');
    final bool? isPregnant = prefs.getBool('isPregnant');

    // **FIX:** Check for the userName and pass it to the HealthProfile constructor
    if (age != null && activityLevel != null && userName != null) {
      _healthProfile = HealthProfile(
        user: userName, // Use the retrieved name
        age: age,
        conditions: conditions,
        activityLevel: activityLevel,
        smokingStatus: smokingStatus ?? 'never',
        occupation: occupation ?? 'indoor',
        isPregnant: isPregnant ?? false,
      );
    }
    
    setState(() {
      _needsSignup = !hasCompletedSignup;
      _isLoggedIn = isLoggedIn;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_needsSignup) {
      return const WelcomePage();
    }
    
    if (_isLoggedIn) {
      // **FIX:** Pass a default 'user' string if _healthProfile or its user is null.
      return DashboardPage(
        healthProfile: _healthProfile ?? HealthProfile(
          user: 'User', 
          age: 0, 
          activityLevel: 'moderate',
          conditions: [],
        ),
      );
    }
    
    return const LoginPage();
  }
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 247, 247, 247),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/airloo_logo.png',
              width: 300,
              height: 300,
            ),
            const SizedBox(height: 40),
            const Text(
              "Welcome to Airloo",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Track air quality and protect your health with personalized recommendations",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SignupPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
                backgroundColor: const Color(0xFF3498DB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 4,
              ),
              child: const Text(
                "Get Started",
                style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}