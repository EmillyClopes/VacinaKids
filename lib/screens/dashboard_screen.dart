import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/confirm_dialog.dart';
import '../utils/snackbar_utils.dart';
import '../styles/app_styles.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'tabs/home_tab.dart';
import 'tabs/notifications_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authService = AuthService();
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    HomeTab(),
    NotificationsTab(),
  ];

  Future<void> _logout() async {
    try {
      final confirmar = await showConfirmDialog(
        context,
        title: 'Sair',
        message: 'Deseja realmente sair do app?',
        confirmText: 'Sair',
        cancelText: 'Cancelar',
        confirmIsDestructive: true,
      );
      if (confirmar == true) {
        await _authService.logout();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'Erro ao sair');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGradientStart,
      appBar: AppBar(
        title: const Text(
          'VacinaKids',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
          // PERFIL
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundGradientStart,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              tooltip: 'Meu Perfil',
              icon: const Icon(
                Icons.person_outline,
                color: AppColors.primaryBlue,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
            ),
          ),

          // LOGOUT
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundGradientStart,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              tooltip: 'Sair',
              icon: const Icon(
                Icons.logout,
                color: AppColors.primaryBlue,
              ),
              onPressed: _logout,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: IndexedStack(
            index: _currentIndex,
            children: _tabs,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primaryBlue,
          unselectedItemColor: Colors.grey.shade400,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_none_outlined),
              activeIcon: Icon(Icons.notifications),
              label: 'Notificações',
            ),
          ],
        ),
      ),
    );
  }
}