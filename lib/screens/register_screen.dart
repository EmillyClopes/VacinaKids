import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/autch_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _dataController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarController = TextEditingController();
  
  final _authService = AuthService();
  bool _carregando = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _dataController.dispose();
    _senhaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    // Validações
    if (_nomeController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _dataController.text.isEmpty ||
        _senhaController.text.isEmpty ||
        _confirmarController.text.isEmpty) {
      _mostrarMensagem('Preencha todos os campos');
      return;
    }

    if (_senhaController.text != _confirmarController.text) {
      _mostrarMensagem('As senhas não conferem');
      return;
    }

    if (_senhaController.text.length < 6) {
      _mostrarMensagem('A senha deve ter 6 ou mais caracteres');
      return;
    }

    setState(() => _carregando = true);

    try {
      // Cria o usuário no Auth (o trigger salva na tabela automaticamente)
      await _authService.cadastrar(
        _emailController.text.trim(),
        _senhaController.text.trim(),
        data: {
          'nome': _nomeController.text.trim(),
          'data_nascimento': _dataController.text.trim(),
        },
      );

      if (mounted) {
        _mostrarMensagem('Cadastro realizado com sucesso!', erro: false);
        Navigator.pop(context); // Volta para o login
      }
    } catch (e) {
      print('Erro: $e');
      
      String mensagem = 'Erro ao cadastrar';
      if (e.toString().contains('already registered')) {
        mensagem = 'Este e-mail já está cadastrado';
      }
      
      if (mounted) _mostrarMensagem(mensagem);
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
        title: const Text('Cadastro'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const SizedBox(height: 20),
            
            // Nome
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome completo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 10),
            
            // Email
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            
            // Data de nascimento digitação manual
            //TextField(
            //  controller: _dataController,
            //  decoration: const InputDecoration(
            //    labelText: 'Data de nascimento',
            //   hintText: 'DD/MM/AAAA',
            //    border: OutlineInputBorder(),
            //    prefixIcon: Icon(Icons.calendar_today),
            //),
            //),
            //const SizedBox(height: 10),

               
            // Campo Data de Nascimento
            // CAMPO DATA DE NASCIMENTO - VERSÃO com / automática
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
            const SizedBox(height: 10),

            
            // Senha
            TextField(
              controller: _senhaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 10),
            
            // Confirmar senha
            TextField(
              controller: _confirmarController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirmar senha',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 30),
            
            // Botão cadastrar
            _carregando
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _cadastrar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      'CADASTRAR',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
            const SizedBox(height: 10),
            
            // Link para login
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Já tenho uma conta'),
            ),
          ],
        ),
      ),
    );
  }
}