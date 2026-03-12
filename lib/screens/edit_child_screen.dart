import 'package:flutter/material.dart';
import '../services/autch_service.dart';

class EditChildScreen extends StatefulWidget {
  final String criancaId;
  final String nomeAtual;
  final String dataAtual;
  
  const EditChildScreen({
    super.key,
    required this.criancaId,
    required this.nomeAtual,
    required this.dataAtual,
  });

  @override
  State<EditChildScreen> createState() => _EditChildScreenState();
}

class _EditChildScreenState extends State<EditChildScreen> {
  final _nomeController = TextEditingController();
  final _dataController = TextEditingController();
  final _authService = AuthService();
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _nomeController.text = widget.nomeAtual;
    _dataController.text = widget.dataAtual;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_nomeController.text.isEmpty || _dataController.text.isEmpty) {
      _mostrarMensagem('Preencha todos os campos');
      return;
    }

    setState(() => _carregando = true);

    try {
      await _authService.supabase
          .from('criancas')
          .update({
            'nome': _nomeController.text.trim(),
            'data_nascimento': _dataController.text.trim(),
          })
          .eq('id', widget.criancaId);

      if (mounted) {
        _mostrarMensagem('Criança atualizada!', erro: false);
        Navigator.pop(context, true);
      }
    } catch (e) {
      print('Erro: $e');
      _mostrarMensagem('Erro ao atualizar');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _mostrarMensagem(String texto, {bool erro = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Criança'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome da criança',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.child_care),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dataController,
              decoration: const InputDecoration(
                labelText: 'Data de nascimento',
                hintText: 'DD/MM/AAAA',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 30),
            _carregando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _salvar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      'SALVAR',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}