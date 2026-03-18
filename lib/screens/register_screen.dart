import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/date_utils.dart' as meu;
import '../utils/snackbar_utils.dart';
import '../widgets/date_formatter.dart';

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
    if (_nomeController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _dataController.text.isEmpty ||
        _senhaController.text.isEmpty ||
        _confirmarController.text.isEmpty) {
      SnackBarUtils.showError(context, 'Preencha todos os campos');
      return;
    }

    // Validações de data
    if (!meu.DateUtils.isValidDate(_dataController.text)) {
      SnackBarUtils.showError(context, 'Data de nascimento inválida');
      return;
    }

    if (!meu.DateUtils.isNotFuture(_dataController.text)) {
      SnackBarUtils.showError(context, 'Data de nascimento não pode ser futura');
      return;
    }

    if (_senhaController.text != _confirmarController.text) {
      SnackBarUtils.showError(context, 'As senhas não conferem');
      return;
    }

    if (_senhaController.text.length < 6) {
      SnackBarUtils.showError(context, 'A senha deve ter 6 ou mais caracteres');
      return;
    }

    setState(() => _carregando = true);

    try {
      await _authService.cadastrar(
        _emailController.text.trim(),
        _senhaController.text.trim(),
        data: {
          'nome': _nomeController.text.trim(),
          'data_nascimento': _dataController.text.trim(),
        },
      );

      if (mounted) {
        SnackBarUtils.show(context, 'Cadastro realizado com sucesso!', erro: false);
        Navigator.pop(context);
      }
    } catch (e) {
      String mensagem = 'Erro ao cadastrar';
      if (e.toString().contains('already registered')) {
        mensagem = 'Este e-mail já está cadastrado';
      }
      if (mounted) SnackBarUtils.showError(context, mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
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
              decoration: InputDecoration(
                labelText: 'Nome completo',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                prefixIcon: const Icon(Icons.person, color: Colors.blue),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            const SizedBox(height: 10),
            
            // Email
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                prefixIcon: const Icon(Icons.email, color: Colors.blue),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            
            // Data de nascimento
            TextFormField(
              controller: _dataController,
              decoration: InputDecoration(
                labelText: 'Data de nascimento',
                hintText: 'DD/MM/AAAA',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                prefixIcon: const Icon(Icons.calendar_today, color: Colors.blue),
                filled: true,
                fillColor: Colors.grey.shade50,
                labelStyle: const TextStyle(color: Colors.blue),
                hintStyle: TextStyle(color: Colors.grey.shade400),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
            ),
            const SizedBox(height: 10),
            
            // Senha
            TextField(
              controller: _senhaController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                prefixIcon: const Icon(Icons.lock, color: Colors.blue),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            const SizedBox(height: 10),
            
            // Confirmar senha
            TextField(
              controller: _confirmarController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirmar senha',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                prefixIcon: const Icon(Icons.lock, color: Colors.blue),
                filled: true,
                fillColor: Colors.grey.shade50,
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
              child: const Text(
                'Já tenho uma conta',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}