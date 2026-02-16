import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/additional_info_page.dart';
import 'package:legaacy_beats_318/auth_service.dart';
import 'package:legaacy_beats_318/beatmaker_home_page.dart';
import 'package:legaacy_beats_318/login_page.dart';
import 'package:legaacy_beats_318/main.dart';
import 'package:legaacy_beats_318/role_selection_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  Future<bool> _isNewUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_new_user') ?? false;
  }

  Future<String?> _getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final guestNotifier = Provider.of<GuestNotifier>(context);

    if (guestNotifier.isGuest) {
      return const MainPage();
    }

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final User? user = snapshot.data;
          if (user == null) {
            return const LoginPage();
          } else {
            return FutureBuilder<bool>(
              future: _isNewUser(),
              builder: (context, newUserSnapshot) {
                if (newUserSnapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (newUserSnapshot.data == true) {
                  return const AdditionalInfoPage();
                } else {
                  return FutureBuilder<String?>(
                    future: _getUserRole(),
                    builder: (context, roleSnapshot) {
                      if (roleSnapshot.connectionState == ConnectionState.waiting) {
                        return const Scaffold(
                          body: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (roleSnapshot.hasData) {
                        final role = roleSnapshot.data;
                        if (role == 'artist') {
                          return const MainPage();
                        } else if (role == 'beatmaker') {
                          return const BeatmakerHomePage();
                        }
                      }
                      return const RoleSelectionPage();
                    },
                  );
                }
              },
            );
          }
        }
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
