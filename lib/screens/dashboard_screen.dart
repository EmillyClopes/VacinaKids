import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../services/autch_service.dart';
import 'add_child_screen.dart';
import 'edit_child_screen.dart';
import 'crianca_detalhe_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authService = AuthService();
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
        // Buscar dados do usuário na tabela
        final userData = await _authService.supabase
            .from('usuarios')
            .select()
            .eq('id', user.id)
            .single();
        
        // Buscar crianças deste usuário
        final criancasData = await _authService.supabase
            .from('criancas')
            .select()
            .eq('usuario_id', user.id)
            .order('created_at', ascending: false);
        
        setState(() {
          _usuario = userData;
          _criancas = List<Map<String, dynamic>>.from(criancasData);
        });
      }
    } catch (e) {
      print('Erro ao carregar dados: $e');
      _mostrarMensagem('Erro ao carregar dados');
    } finally {
      setState(() => _carregando = false);
    }
  }

  Future<void> _logout() async {
    try {
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sair'),
          content: const Text('Deseja realmente sair do app?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Sair'),
            ),
          ],
        ),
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
      _mostrarMensagem('Erro ao sair');
    }
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: Colors.red),
    );
  }

  void _mostrarSucesso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: Colors.green),
    );
  }

  Future<void> _excluirCrianca(String id) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('Deseja realmente excluir esta criança?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _authService.supabase
            .from('criancas')
            .delete()
            .eq('id', id);
        
        await _carregarDados(); 
        
        if (mounted) {
          _mostrarSucesso('Criança excluída com sucesso!');
        }
      } catch (e) {
        print('Erro ao excluir: $e');
        if (mounted) {
          _mostrarMensagem('Erro ao excluir criança');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _logout,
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
                                  
                                  trailing: PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert),
                                  onSelected: (value) async {
                                    if (value == 'excluir') {
                                      await _excluirCrianca(crianca['id']);
                                    } else if (value == 'editar') {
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
                                    } else if (value == 'ver') {  
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => CriancaDetalhesScreen(
                                            crianca: crianca,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'ver',           
                                      child: Text('Ver carteira'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'editar',
                                      child: Text('Editar'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'excluir',
                                      child: Text('Excluir', style: TextStyle(color: Colors.red)),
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