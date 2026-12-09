import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:latihan_week8/page/add_todo.dart';
import 'package:latihan_week8/page/data_todo.dart';
import 'package:latihan_week8/page/home_page.dart';
import 'package:latihan_week8/page/login_page.dart';
import 'package:latihan_week8/page/register_page.dart';
import 'package:latihan_week8/page/update_todo.dart';
import 'package:latihan_week8/page/welcome_page.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
    webExperimentalForceLongPolling: true,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: 'welcome_screen',
      routes: {
        'welcome_screen': (context) => WelcomeScreen(),
        'register_screen': (context) => RegistrationScreen(),
        'login_screen': (context) => LoginScreen(),
        'home_screen': (context) => HomeScreen(),
        'data_todo': (context) => DataMhs(),
        'add_todo': (context) => const AddTodoPage(),
        'update_todo': (context) => const UpdateTodoPage(),
      },
    );
  }
}
