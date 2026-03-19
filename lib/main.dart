import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';  

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Supabase.initialize(
      url: 'https://gzcsmckhjskentdtjlmb.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd6Y3NtY2toanNrZW50ZHRqbG1iIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA3NjQ0MDYsImV4cCI6MjA4NjM0MDQwNn0.UrXVMbwfCZIr2QwcVHl9RwsUIutf-7T1cqqIuNm1Iy4',
    );
    print('Supabase inicializado com sucesso!');
  } catch (e) {
    print('Erro ao inicializar Supabase: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VacinaKids',
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}