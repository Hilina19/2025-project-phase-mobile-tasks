import 'package:flutter/material.dart';
import 'core/di/injection_container.dart' as di; // Import with a prefix
import 'features/product/presentation/screens/home_screen.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize our dependencies using the container
  await di.init();
  // Run the app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  // The constructor is now very simple!
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eCommerce App',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.white, // Changed to match design
        fontFamily: 'Poppins',
      ),
      debugShowCheckedModeBanner: false,
      // The HomeScreen no longer needs any parameters
      home: const HomeScreen(),
    );
  }
}
