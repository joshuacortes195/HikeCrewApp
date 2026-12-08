import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/auth_service.dart';
import 'data/firestore_hike_repository.dart';
import 'data/location_service.dart';
import 'data/user_repository.dart';
import 'data/weather_repository.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/gear_provider.dart';
import 'providers/hikes_provider.dart';
import 'providers/near_me_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/auth_gate.dart';
import 'theme/app_theme.dart';
import 'providers/photo_provider.dart';
import 'data/places_service.dart';

// starts the app, loads the hikes in the background and sets up your profile
// week 3: everything now comes from the database on the phone, and the saved session is checked first
// week 4: connects to firebase first, then everything comes live from firestore
Future<void> main() async {
  // week 3: needed before touching the database or saved settings
  WidgetsFlutterBinding.ensureInitialized();
  // week 4: hooks the app up to our firebase project, firestore keeps an offline copy by default
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        // week 4: who's signed in, firebase remembers them between launches
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(), UserRepository()),
        ),
        // week 3: the hikes, told whenever the signed in person changes so it shows their own stuff
        ChangeNotifierProxyProvider<AuthProvider, HikesProvider>(
          create: (_) => HikesProvider(FirestoreHikeRepository()),
          update: (_, auth, hikes) => hikes!..setUser(auth.user),
        ),
        // week 4: the gear checklists, follows the signed in person and the hikes they're in
        ChangeNotifierProxyProvider2<AuthProvider, HikesProvider, GearProvider>(
          create: (_) => GearProvider(FirestoreHikeRepository()),
          update: (_, auth, hikes, gear) => gear!
            ..setUser(auth.user)
            ..listenToAll(hikes.myHikeIds),
        ),
        // week 4: the crew chat on the open hike, follows the signed in person
        ChangeNotifierProxyProvider<AuthProvider, ChatProvider>(
          create: (_) => ChatProvider(FirestoreHikeRepository()),
          update: (_, auth, chat) => chat!..setUser(auth.user),
        ),
        // week 4: the near me chip, where the phone is
        ChangeNotifierProvider(
          create: (_) => NearMeProvider(LocationService()),
        ),
        // week 4: the weather cards, open-meteo plus nws alerts
        // week 4: google places photos for the hike cards
        ChangeNotifierProvider(create: (_) => PhotoProvider(PlacesService())),
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(WeatherRepository()),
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
