import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/auth_service.dart';
import 'package:legaacy_beats_318/beatmaker_home_page.dart';
import 'package:legaacy_beats_318/pages/dashboard_page.dart';
import 'package:legaacy_beats_318/pages/home_page.dart';
import 'package:legaacy_beats_318/pages/profile_page.dart';
import 'package:legaacy_beats_318/providers/cart_model.dart';
import 'package:legaacy_beats_318/providers/purchased_beats_model.dart';
import 'package:legaacy_beats_318/splash_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Guest State Manager
class GuestNotifier extends ChangeNotifier {
  bool _isGuest = false;
  bool get isGuest => _isGuest;

  GuestNotifier() {
    _loadGuestStatus();
  }

  Future<void> _loadGuestStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isGuest = prefs.getBool('is_guest') ?? false;
    notifyListeners();
  }

  Future<void> setGuestMode(bool isGuest) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', isGuest);
    _isGuest = isGuest;
    notifyListeners();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        ChangeNotifierProvider(create: (context) => CartModel()),
        ChangeNotifierProvider(create: (context) => PurchasedBeatsModel()),
        ChangeNotifierProvider(create: (context) => GuestNotifier()),
      ],
      child: const MyApp(),
    ),
  );
}

// --- App Core ---

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '318 LegaacyBeats',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37), // Doré Luxe
          secondary: Color(0xFFE53935), // Rouge 318
          surface: Colors.black,
        ),
        fontFamily: 'Poppins',
        brightness: Brightness.dark,
      ),
      home: const SplashPage(), // Start with SplashPage, which will lead to AuthWrapper
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>( // Now streams the user role
      stream: _getUserRoleStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final role = snapshot.data;
        final user = FirebaseAuth.instance.currentUser; // Get user

        if (user != null) { // Check if user is logged in
          if (role == 'beatmaker') {
            return const BeatmakerHomePage();
          } else { // 'artist' or any other role
            return const MainPage();
          }
        } else { // Not logged in
           return const MainPage();
        }
      },
    );
  }

  Stream<String?> _getUserRoleStream() async* {
    // Listen to auth state changes to re-evaluate role on login/logout
    await for (final user in FirebaseAuth.instance.authStateChanges()) {
       if (user == null) {
        yield null; // No user, no role
      } else {
        final prefs = await SharedPreferences.getInstance();
        yield prefs.getString('user_role');
      } 
    }
  }
}


// --- Main Navigation (for Artist and Guests) ---

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // This widget now rebuilds when guest status or auth status changes.
    final isGuest = context.watch<GuestNotifier>().isGuest;
    final user = FirebaseAuth.instance.currentUser;
    final showGuestView = isGuest || user == null;

    final List<Widget> pages = showGuestView
        ? [const HomePage(), const ProfilePage()] // Guest view: Store, Profile
        : [const HomePage(), const DashboardPage(), const ProfilePage()];

    final List<BottomNavigationBarItem> navBarItems = showGuestView
        ? [
            const BottomNavigationBarItem(icon: Icon(Icons.headphones), label: 'Store'),
            const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ]
        : [
            const BottomNavigationBarItem(icon: Icon(Icons.headphones), label: 'Store'),
            const BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Dashboard'),
            const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ];

    void onItemTapped(int index) {
       setState(() {
        _selectedIndex = index;
      });
    }

    // If the current selection is out of bounds (e.g. guest on dashboard), reset to 0
    if (_selectedIndex >= navBarItems.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: navBarItems,
        currentIndex: _selectedIndex,
        onTap: onItemTapped,
        backgroundColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFD4AF37),
        unselectedItemColor: Colors.grey[700],
      ),
    );
  }
}