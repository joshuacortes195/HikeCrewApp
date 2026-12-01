import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/session_store.dart';
import 'data/sqlite_hike_repository.dart';
import 'data/user_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/hikes_provider.dart';
import 'screens/auth_gate.dart';
import 'theme/app_theme.dart';

// starts the app, loads the hikes in the background and sets up your profile
// week 3: everything now comes from the database on the phone, and the saved session is checked first
void main() {
  // week 3: needed before touching the database or saved settings
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        // week 3: who's signed in, checks for a saved session right away
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(UserRepository(), SessionStore())..restoreSession(),
        ),
        // week 3: the hikes, told whenever the signed in person changes so it shows their own stuff
        ChangeNotifierProxyProvider<AuthProvider, HikesProvider>(
          create: (_) => HikesProvider(SqliteHikeRepository())..loadHikes(),
          update: (_, auth, hikes) => hikes!..setUser(auth.user),
        ),
      ],
      child: const HikeCrewApp(),
    ),
  );
}

// the app itself, applies our green and cream theme and opens on the login screen
// week 3: opens on the auth gate, which picks login or home depending on the saved session
class HikeCrewApp extends StatelessWidget {
  const HikeCrewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HikeCrew',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AuthGate(),
    );
  }
}
