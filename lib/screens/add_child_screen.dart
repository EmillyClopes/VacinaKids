import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/autch_service.dart';

class AddChildScreen extends StatefulWidget {
  final String usuarioId;
  
  const AddChildScreen({super.key, required this.usuarioId});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _nomeController = TextEditingController();
  final _dataController = TextEditingController();
  final _authService = AuthService();
  bool _carregando = false;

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
      await _authService.supabase.from('criancas').insert({
        'usuario_id': widget.usuarioId,
        'nome': _nomeController.text.trim(),
        'data_nascimento': _dataController.text.trim(),
        'created_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        _mostrarMensagem('Criança cadastrada!', erro: false);
        Navigator.pop(context);
      }
    } catch (e) {
      print('Erro: $e');
      _mostrarMensagem('Erro ao cadastrar');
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
        title: const Text('Adicionar Criança'),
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
            const SizedBox(height: 20),
            TextFormField(
              controller: _dataController,
              decoration: const InputDecoration(
                labelText: 'Data de nascimento',
                hintText: 'DD/MM/AAAA',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
                TextInputFormatter.withFunction((oldValue, newValue) {
                  String text = newValue.text;
                  String newText = '';
                  
                  for (int i = 0; i < text.length; i++) {
                    if (i == 2 || i == 4) newText += '/';
                    newText += text[i];
                  }
                  
                  return newValue.copyWith(
                    text: newText,
                    selection: TextSelection.collapsed(offset: newText.length),
                  );
                }),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor, insira a data de nascimento';
                }
                if (value.length < 10) {
                  return 'Data incompleta';
                }
                return null;
              },
            ),
            const SizedBox(height: 30),
            _carregando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _salvar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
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