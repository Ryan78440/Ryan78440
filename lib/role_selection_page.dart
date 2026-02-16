import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:legaacy_beats_318/beatmaker_home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:legaacy_beats_318/main.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  Future<void> _selectRole(BuildContext context, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
    if (!context.mounted) return;

    Widget targetPage;
    if (role == 'beatmaker') {
      targetPage = const BeatmakerHomePage();
    } else {
      targetPage = const MainPage();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => targetPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/app_icon.png', height: 120),
                  const SizedBox(height: 40),
                  const Text(
                    'Je suis...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),
                  _buildRoleButton(
                    context,
                    theme,
                    'Artiste',
                    () => _selectRole(context, 'artiste'),
                  ),
                  const SizedBox(height: 20),
                  _buildRoleButton(
                    context,
                    theme,
                    'Beatmaker',
                    () => _selectRole(context, 'beatmaker'),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 24),
              onPressed: () => SystemNavigator.pop(), // Exits the app
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleButton(BuildContext context, ThemeData theme, String title, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.colorScheme.primary,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 18,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}
