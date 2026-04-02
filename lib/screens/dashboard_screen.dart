import 'package:flutter/material.dart';
import '../styles/app_styles.dart';
import 'profile/profile_screen.dart';
import 'tabs/home_tab.dart';
import 'tabs/notifications_tab.dart';

import '../services/auth_service.dart';
import '../services/criancas_service.dart';
import '../services/vacinas_service.dart';
import '../utils/date_utils.dart' as app_date_utils;
import 'notificacoes.dart';

class DashboardScreen extends StatefulWidget {
  final int initialIndex;

  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _currentIndex;
  final List<Widget> _tabs = const [
    HomeTab(),
    NotificationsTab(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _verificarNotificacoes();
  }

  Future<void> _verificarNotificacoes() async {
    await NotificationService.requestPermission();

    final user = AuthService().usuarioAtual;
    if (user == null) return;

    try {
      final criancas = await CriancasService().getCriancas(user.id);
      final todasVacinas = await VacinasService().getVacinas();
      final vacinasService = VacinasService();

      int totalPendentes = 0;

      for (var crianca in criancas) {
        final idadeMeses = app_date_utils.DateUtils.calculateAgeInMonths(
            crianca['data_nascimento'] ?? '');
        final vacinasAplicadas =
            await vacinasService.getVacinasAplicadas(crianca['id']);

        for (var vacina in todasVacinas) {
          if (VacinasService.isVacinaPendente(
              vacina, idadeMeses, vacinasAplicadas)) {
            totalPendentes++;
          }
        }
      }

      if (totalPendentes > 0) {
        await NotificationService.showNotification(
          id: 0,
          title: 'Aviso de Vacinação!',
          body:
              'Há $totalPendentes vacina(s) pendente(s) ou atrasada(s). Clique para ver as pendências!',
        );
      }
    } catch (e) {
      debugPrint('Erro ao verificar notificacoes: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGradientStart,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: IndexedStack(index: _currentIndex, children: _tabs),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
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
              label: 'Lembretes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
