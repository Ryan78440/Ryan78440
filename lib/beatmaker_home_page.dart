import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/auth_service.dart';
import 'package:legaacy_beats_318/beatmaker_upload_page.dart';
import 'package:legaacy_beats_318/login_page.dart';
import 'package:legaacy_beats_318/role_selection_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BeatmakerHomePage extends StatefulWidget {
  const BeatmakerHomePage({super.key});

  @override
  State<BeatmakerHomePage> createState() => _BeatmakerHomePageState();
}

class _BeatmakerHomePageState extends State<BeatmakerHomePage> {
  int _selectedIndex = 1; // Start on the Upload page

  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _widgetOptions = <Widget>[
      MyBeatsPage(onUploadBeat: () => _onItemTapped(1)), // Go to Upload tab
      const BeatmakerUploadPage(),
      const BeatmakerProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music_outlined),
            activeIcon: Icon(Icons.library_music),
            label: 'Mes Beats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Uploader',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey[700],
        backgroundColor: Colors.black,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),
    );
  }
}

class MyBeatsPage extends StatelessWidget {
  final VoidCallback onUploadBeat;
  const MyBeatsPage({super.key, required this.onUploadBeat});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // This is a placeholder. In a real app, you would check if the beat list is empty.
    const bool isBeatListEmpty = true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Beats'),
        centerTitle: true,
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFF121212),
      body: isBeatListEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.music_off_outlined,
                      size: 80,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Aucun beat en vente pour le moment',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Commencez par mettre en ligne votre première production.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: onUploadBeat,
                      icon: const Icon(Icons.upload_file, color: Colors.black),
                      label: const Text(
                        'Uploader votre premier beat',
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            )
          : const Center(
              // This is where your list of beats would go
              child: Text('Liste de beats ici'),
            ),
    );
  }
}

class BeatmakerProfilePage extends StatefulWidget {
  const BeatmakerProfilePage({super.key});

  @override
  State<BeatmakerProfilePage> createState() => _BeatmakerProfilePageState();
}

class _BeatmakerProfilePageState extends State<BeatmakerProfilePage> {
  User? _user;

 @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
  }

  Future<void> _signOut(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signOut();
     if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  Future<void> _changeRole(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_role');
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const RoleSelectionPage()),
      (route) => false, // Remove all previous routes
    );
  }

   void _navigateToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    _user = FirebaseAuth.instance.currentUser;
    if (_user == null) {
      return _buildGuestView(context);
    } else {
      return _buildLoggedInView(context, _user!);
    }
  }

  Widget _buildGuestView(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Profil Beatmaker'),
        centerTitle: true,
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_off, color: Colors.white54, size: 80),
              const SizedBox(height: 24),
              const Text(
                'Vous naviguez en tant qu\'invité',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              const Text(
                'Connectez-vous pour accéder à votre profil de beatmaker.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _navigateToLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                ),
                child: const Text('Se connecter / S\'inscrire', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoggedInView(BuildContext context, User user) {
    final theme = Theme.of(context);
    final String displayName = user.displayName ?? 'Beatmaker inconnu';
    final String email = user.email ?? 'Aucun email';
    final String? photoUrl = user.photoURL;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Profil Beatmaker'),
        centerTitle: true,
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _signOut(context),
            tooltip: 'Se déconnecter',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20, width: double.infinity),
            CircleAvatar(
              radius: 50,
              backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
              child: photoUrl == null ? const Icon(Icons.person, size: 50) : null,
            ),
            const SizedBox(height: 16),
            Text(displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Text(email, style: TextStyle(fontSize: 16, color: Colors.grey[400])),
            const SizedBox(height: 40),
            _buildRevenueCard(theme),
            const Spacer(),
            ElevatedButton(
              onPressed: () => _changeRole(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade800,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: const Text('Changer de rôle', style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(128),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary.withAlpha(100)),
      ),
      child: const Column(
        children: [
          Text('REVENUS GÉNÉRÉS', style: TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 1.5)),
          SizedBox(height: 12),
          Text('1,457.50 €', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
