import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'features/auth/presentation/pages/welcome_page.dart';
// import 'firebase_options.dart';
import 'package:impostor_app/injection_container.dart' as di;
import 'core/util/responsive.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Impostor App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.red,
        fontFamily: 'Roboto', // Default fallback
      ),
      builder: (context, child) {
        Responsive.init(context);
        return child!;
      },
      home: const WelcomePage(),
    );
  }
}
