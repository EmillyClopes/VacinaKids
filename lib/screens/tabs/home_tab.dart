import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/criancas_service.dart';
import '../../services/vacinas_service.dart';
import '../../utils/confirm_dialog.dart';
import '../../utils/date_utils.dart' as app_date;
import '../../utils/snackbar_utils.dart';
import '../../styles/app_styles.dart';
import '../child/add_child_screen.dart';
import '../child/crianca_detalhe_screen.dart';
import '../child/edit_child_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _authService = AuthService();
  final _criancasService = CriancasService();
  final _vacinasService = VacinasService();
  Map<String, dynamic>? _usuario;
  List<Map<String, dynamic>> _criancas = [];
  bool _carregando = true;
  int _totalPendencias = 0;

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
        _usuario = await _criancasService.getUsuario(user.id);
        _criancas = await _criancasService.getCriancas(user.id);
        
        final todasVacinas = await _vacinasService.getVacinas();
        _totalPendencias = 0;

        for (var crianca in _criancas) {
          final idadeMeses = app_date.DateUtils.calculateAgeInMonths(crianca['data_nascimento'] ?? '');
          final aplicadas = await _vacinasService.getVacinasAplicadas(crianca['id']);
          
          int pendentes = 0;
          for (var vacina in todasVacinas) {
            if (VacinasService.isVacinaPendente(vacina, idadeMeses, aplicadas)) {
              pendentes++;
            }
          }
          crianca['pendentes'] = pendentes;
          _totalPendencias += pendentes;
        }

        if (mounted) setState(() {});
      }
    } catch (e) {
      if (mounted) SnackBarUtils.showError(context, 'Erro ao carregar dados');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _excluirCrianca(String id) async {
    final confirmar = await showConfirmDialog(
      context,
      title: 'Confirmar',
      message:
          'Deseja realmente excluir esta criança? Esta ação não pode ser desfeita.',
      confirmText: 'Excluir',
      cancelText: 'Cancelar',
      confirmIsDestructive: true,
    );
    if (confirmar == true) {
      try {
        await _criancasService.deleteCrianca(id);
        await _carregarDados();
        if (mounted) {
          SnackBarUtils.showSuccess(context, 'Criança excluída com sucesso!');
        }
      } catch (e) {
        if (mounted)
          SnackBarUtils.showError(context, 'Erro ao excluir criança');
      }
    }
  }

  String _formatarData(String data) {
    if (data.isEmpty) return 'Não informada';
    try {
      final partes = data.split('/');
      if (partes.length == 3) {
        return '${partes[0]}/${partes[1]}/${partes[2]}';
      }
      return data;
    } catch (e) {
      return data;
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

    return Container(
      width: double.infinity,
      height: double.infinity,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Header com saudação
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.family_restroom,
                  color: AppColors.primaryBlue,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Olá, ${_usuario?['nome']?.split(' ')[0] ?? 'Responsável'}!',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    const Text(
                      'Acompanhe as vacinas das suas crianças',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Card de resumo - VACINAS PENDENTES
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: _buildStatCard(
              'Vacinas Pendentes',
              _totalPendencias.toString(),
              Icons.notification_important,
              _totalPendencias > 0 ? Colors.red.shade600 : Colors.green.shade600,
            ),
          ),

          const SizedBox(height: 24),

          // Título da seção com botão de adicionar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Minhas Crianças',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryBlue,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddChildScreen(
                        usuarioId: _authService.usuarioAtual!.id,
                      ),
                    ),
                  ).then((_) => _carregarDados());
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Nova Criança'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Lista de crianças
          _criancas.isEmpty
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.child_care,
                        size: 60,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Nenhuma criança cadastrada',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddChildScreen(
                                usuarioId: _authService.usuarioAtual!.id,
                              ),
                            ),
                          ).then((_) => _carregarDados());
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Adicionar Criança'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _criancas.length,
                  itemBuilder: (context, index) {
                    final crianca = _criancas[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.05,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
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
                        title: Text(
                          crianca['nome'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.cake_outlined,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatarData(crianca['data_nascimento']),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (crianca['pendentes'] ?? 0) > 0 ? Colors.red.shade50 : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  (crianca['pendentes'] ?? 0) > 0 
                                      ? '${crianca['pendentes']} pendência(s)' 
                                      : 'Sem pendências',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: (crianca['pendentes'] ?? 0) > 0 ? Colors.red.shade700 : Colors.green.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'Clique para mais opções',
                          offset: const Offset(0, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundGradientStart,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Opções',
                                  style: TextStyle(
                                    color: AppColors.primaryBlue,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_drop_down,
                                  color: AppColors.primaryBlue,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                          onSelected: (value) async {
                            if (value == 'view') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      CriancaDetalhesScreen(crianca: crianca),
                                ),
                              ).then((_) => _carregarDados());
                            } else if (value == 'edit') {
                              final resultado = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditChildScreen(
                                    criancaId: crianca['id'],
                                    nomeAtual: crianca['nome'],
                                    dataAtual: crianca['data_nascimento'] ?? '',
                                  ),
                                ),
                              );
                              if (resultado == true) {
                                await _carregarDados();
                              }
                            } else if (value == 'delete') {
                              _excluirCrianca(crianca['id']);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'view',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.visibility,
                                    color: AppColors.primaryBlue,
                                    size: 20,
                                  ),
                                  SizedBox(width: 12),
                                  Text('Ver carteira'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit,
                                    color: Colors.orange,
                                    size: 20,
                                  ),
                                  SizedBox(width: 12),
                                  Text('Editar'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  SizedBox(width: 12),
                                  Text('Excluir'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    ));
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color cor) {
    return Column(
      children: [
        Icon(icon, color: cor, size: 38),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: cor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 16, 
            fontWeight: FontWeight.w600, 
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}
