import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/criancas_service.dart';
import '../utils/confirm_dialog.dart';
import '../utils/snackbar_utils.dart';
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
        if (mounted) SnackBarUtils.showSuccess(context, 'Criança excluída com sucesso!');
      } catch (e) {
        if (mounted) SnackBarUtils.showError(context, 'Erro ao excluir criança');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [

        // PERFIL
        IconButton(
          tooltip: 'Perfil',
          icon: const Icon(Icons.person),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          },
        ),

        // LOGOUT
        IconButton(
          tooltip: 'Sair',
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await _logout();
          },
        ),

      ],  
      ),

      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card do usuário
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Meus Dados',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text('Nome: ${_usuario?['nome'] ?? ''}'),
                          Text('Email: ${_usuario?['email'] ?? ''}'),
                          Text('Data de nascimento: ${_usuario?['data_nascimento'] ?? ''}'),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Título da seção de crianças
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Minhas Crianças',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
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
                        icon: const Icon(Icons.add),
                        label: const Text('Adicionar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Lista de crianças
                  _criancas.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Text('Nenhuma criança cadastrada'),
                          ),
                        )
                      : Expanded(
                          child: ListView.builder(
                            itemCount: _criancas.length,
                            itemBuilder: (context, index) {
                              final crianca = _criancas[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.blue.shade100,
                                    child: Text(
                                      crianca['nome'][0].toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                  title: Text(crianca['nome']),
                                  subtitle: Text('Data nasc: ${crianca['data_nascimento']}'),
                                  
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [

                                      // VER CARTEIRA
                                      IconButton(
                                        icon: const Icon(Icons.visibility, color: Colors.blue),
                                        tooltip: 'Ver carteira',
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => CriancaDetalhesScreen(
                                                crianca: crianca,
                                              ),
                                            ),
                                          );
                                        },
                                      ),

                                      // EDITAR
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.orange),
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

                                      // EXCLUIR
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        tooltip: 'Excluir',
                                        onPressed: () async {
                                          await _excluirCrianca(crianca['id']);
                                        },
                                      ),

                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}