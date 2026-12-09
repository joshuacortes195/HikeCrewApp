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
import 'providers/gear_provider.dart';
import 'providers/hikes_provider.dart';
import 'providers/near_me_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/auth_gate.dart';
import 'theme/app_theme.dart';
import 'providers/photo_provider.dart';
import 'data/places_service.dart';

// starts the app and sets up the providers
// week 4: connects to firebase first
Future<void> main() async {
  // week 3: has to run before firebase starts
  WidgetsFlutterBinding.ensureInitialized();
  // week 4: connects to our firebase project
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        // week 4: who's signed in
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(), UserRepository()),
        ),
        // week 3: the hikes, refreshed when the user changes
        ChangeNotifierProxyProvider<AuthProvider, HikesProvider>(
          create: (_) => HikesProvider(FirestoreHikeRepository()),
          update: (_, auth, hikes) => hikes!..setUser(auth.user),
        ),
        // week 4: gear checklists for whoever's signed in
        ChangeNotifierProxyProvider2<AuthProvider, HikesProvider, GearProvider>(
          create: (_) => GearProvider(FirestoreHikeRepository()),
          update: (_, auth, hikes, gear) => gear!
            ..setUser(auth.user)
            ..listenToAll(hikes.myHikeIds),
        ),
        // week 4: the near me chip, where the phone is
        ChangeNotifierProvider(
          create: (_) => NearMeProvider(LocationService()),
        ),
        // week 4: weather cards, from nws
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

// the app with our theme
// week 3: opens on the auth gate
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
