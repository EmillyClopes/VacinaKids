import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/criancas_service.dart';
import '../../services/vacinas_service.dart';
import '../../utils/date_utils.dart' as app_date_utils;
import '../../styles/app_styles.dart';
import '../child/crianca_detalhe_screen.dart';

class NotificationsTab extends StatefulWidget {
  const NotificationsTab({super.key});

  @override
  State<NotificationsTab> createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<NotificationsTab> {
  final _authService = AuthService();
  final _criancasService = CriancasService();
  final _vacinasService = VacinasService();

  List<Map<String, dynamic>> _criancasComNotificacoes = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    if (!mounted) return;
    setState(() => _carregando = true);
    try {
      final user = _authService.usuarioAtual;
      if (user != null) {
        final criancas = await _criancasService.getCriancas(user.id);
        final todasVacinas = await _vacinasService.getVacinas();

        List<Map<String, dynamic>> childrenComNotificacoesData = [];

        for (var crianca in criancas) {
          final idadeMeses = app_date_utils.DateUtils.calculateAgeInMonths(
            crianca['data_nascimento'] ?? '',
          );

          final vacinasAplicadas = await _vacinasService.getVacinasAplicadas(
            crianca['id'],
          );

          int atrasadasOuPendentes = 0;

          for (var vacina in todasVacinas) {
            bool isPendente = VacinasService.isVacinaPendente(
              vacina,
              idadeMeses,
              vacinasAplicadas,
            );
            if (isPendente) {
              atrasadasOuPendentes++;
            }
          }

          childrenComNotificacoesData.add({
            'crianca': crianca,
            'pendentes': atrasadasOuPendentes,
          });
        }

        if (mounted) {
          setState(() {
            _criancasComNotificacoes = childrenComNotificacoesData;
          });
        }
      }
    } catch (e) {
      debugPrint('Erro ao carregar notificações: $e');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
        ),
      );
    }

    if (_criancasComNotificacoes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Nenhum lembrete disponível.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarDados,
      color: AppColors.primaryBlue,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _criancasComNotificacoes.length,
        itemBuilder: (context, index) {
          final data = _criancasComNotificacoes[index];
          final crianca = data['crianca'] as Map<String, dynamic>;
          final pendentes = data['pendentes'] as int;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.backgroundGradientStart,
                    child: Text(
                      crianca['nome'][0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  if (pendentes > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          pendentes > 9 ? '9+' : pendentes.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              title: Text(
                crianca['nome'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  pendentes > 0
                      ? '$pendentes vacina(s) pendente(s) ou atrasada(s)!'
                      : 'Todas as vacinas em dia!',
                  style: TextStyle(
                    fontSize: 14,
                    color: pendentes > 0
                        ? Colors.red.shade600
                        : Colors.green.shade600,
                    fontWeight: pendentes > 0
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CriancaDetalhesScreen(crianca: crianca),
                  ),
                ).then((_) => _carregarDados());
              },
            ),
          );
        },
      ),
    );
  }
}
