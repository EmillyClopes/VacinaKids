import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/criancas_service.dart';
import '../utils/confirm_dialog.dart';
import '../utils/snackbar_utils.dart';
import '../styles/app_styles.dart';
import 'add_child_screen.dart';
import 'crianca_detalhe_screen.dart';
import 'edit_child_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authService = AuthService();
  final _criancasService = CriancasService();
  Map<String, dynamic>? _usuario;
  List<Map<String, dynamic>> _criancas = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() => _carregando = true);
    try {
      final user = _authService.usuarioAtual;
      if (user != null) {
        _usuario = await _criancasService.getUsuario(user.id);
        _criancas = await _criancasService.getCriancas(user.id);
        setState(() {});
      }
    } catch (e) {
      SnackBarUtils.showError(context, 'Erro ao carregar dados');
    } finally {
      setState(() => _carregando = false);
    }
  }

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
      SnackBarUtils.showError(context, 'Erro ao sair');
    }
  }

  Future<void> _excluirCrianca(String id) async {
    final confirmar = await showConfirmDialog(
      context,
      title: 'Confirmar',
      message: 'Deseja realmente excluir esta criança? Esta ação não pode ser desfeita.',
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
        if (mounted) SnackBarUtils.showError(context, 'Erro ao excluir criança');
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
    return Scaffold(
      backgroundColor: AppColors.backgroundGradientStart,
      appBar: AppBar(
        title: const Text(
          'Vacina+',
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
                ).then((_) => _carregarDados());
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
      body: _carregando
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryBlue,
                ),
              ),
            )
          : Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.backgroundGradient,
              ),
              child: SafeArea(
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
                                  color: AppColors.primaryBlue.withOpacity(0.2),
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
                      
                      // Card de resumo - APENAS CRIANÇAS
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: _buildStatCard(
                          'Crianças',
                          _criancas.length.toString(),
                          Icons.child_care,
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
                                    color: AppColors.primaryBlue.withOpacity(0.05),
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
                                        color: AppColors.primaryBlue.withOpacity(0.05),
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
                                      child: Row(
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
                                    ),
                                    trailing: SizedBox(
                                      width: 120,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          // VER
                                          Container(
                                            decoration: BoxDecoration(
                                              color: AppColors.backgroundGradientStart,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.visibility,
                                                size: 20,
                                                color: AppColors.primaryBlue,
                                              ),
                                              tooltip: 'Ver carteira',
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => CriancaDetalhesScreen(
                                                      crianca: crianca,
                                                    ),
                                                  ),
                                                ).then((_) => _carregarDados());
                                              },
                                            ),
                                          ),
                                          
                                          // EDITAR
                                          Container(
                                            decoration: BoxDecoration(
                                              color: AppColors.backgroundGradientStart,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.edit,
                                                size: 20,
                                                color: Colors.orange,
                                              ),
                                              tooltip: 'Editar',
                                              onPressed: () async {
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
                                              },
                                            ),
                                          ),

                                          // EXCLUIR
                                          Container(
                                            decoration: BoxDecoration(
                                              color: AppColors.backgroundGradientStart,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.delete,
                                                size: 20,
                                                color: Colors.red,
                                              ),
                                              tooltip: 'Excluir',
                                              onPressed: () => _excluirCrianca(crianca['id']),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppColors.primaryBlue,
          size: 32,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryBlue,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}