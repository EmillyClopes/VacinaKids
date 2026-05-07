import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/notificacoes.dart';
import 'styles/app_styles.dart';

/// Este arquivo é o ponto de entrada principal do projeto VacinaKids.
/// Aqui inicializamos o framework do Flutter, carregamos variáveis de ambiente,
/// iniciamos o Supabase (nosso banco de dados e autenticação) e configuramos
/// as notificações locais antes de renderizar a primeira tela.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase inicializado com sucesso!');
  } catch (e) {
    print('Erro ao inicializar Firebase: $e');
  }

  try {
    await Supabase.initialize(
      url: 'https://gzcsmckhjskentdtjlmb.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd6Y3NtY2toanNrZW50ZHRqbG1iIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA3NjQ0MDYsImV4cCI6MjA4NjM0MDQwNn0.UrXVMbwfCZIr2QwcVHl9RwsUIutf-7T1cqqIuNm1Iy4',
    );
    print('Supabase inicializado com sucesso!');
  } catch (e) {
    print('Erro ao inicializar Supabase: $e');
  }

  await NotificationService.init();

  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Classe raiz do aplicativo, onde definimos as configurações de tema (Cores, Fontes) e a tela inicial.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'VacinaKids',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
        textTheme: GoogleFonts.nunitoTextTheme(),
        scaffoldBackgroundColor: AppColors.white,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.primaryBlue,
          centerTitle: true,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
