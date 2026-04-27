import 'package:a12_speed/firebase_options.dart';
import 'package:a12_speed/iot_control.dart';
import 'package:a12_speed/iot_monitor.dart';
import 'package:a12_speed/sign_in.dart';
import 'package:a12_speed/sign_up.dart';
import 'package:a12_speed/home.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseDatabase.instance.setPersistenceEnabled(false);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IoT Dashboard',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE48732),
          primary: const Color(0xFFE48732),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/signin',
      routes: {
        '/signin': (_) => const SignInPage(),
        '/signup': (_) => const SignUpPage(),
        '/home': (_) => const HomePage(),
        '/iot': (_) => const IotMonitorPage(),
        '/control': (_) => const IotControlPage(),
      },
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Route not found')),
          body: Center(child: Text('No route: ${settings.name}')),
        ),
      ),
    );
  }
}