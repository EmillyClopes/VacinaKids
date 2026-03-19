import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/date_utils.dart' as meu;
import '../utils/snackbar_utils.dart';
import '../widgets/date_formatter.dart';
import '../styles/app_styles.dart';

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
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Ícone
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppDecorations.iconContainer,
                    child: const Icon(
                      Icons.child_care,
                      size: 60,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Título
                  const Text(
                    'Criar sua conta',
                    style: AppTextStyles.title,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Comece a acompanhar as vacinas das suas crianças',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: AppDecorations.cardDecoration,
                    child: Column(
                      children: [
                        // Nome
                        TextField(
                          controller: _nomeController,
                          decoration: AppDecorations.inputDecoration(
                            label: 'Nome completo',
                            hint: 'Como você quer ser chamado',
                            prefixIcon: Icons.person_outline,
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Email
                        TextField(
                          controller: _emailController,
                          decoration: AppDecorations.inputDecoration(
                            label: 'E-mail',
                            hint: 'seu@email.com',
                            prefixIcon: Icons.email_outlined,
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Data de nascimento
                        TextFormField(
                          controller: _dataController,
                          decoration: AppDecorations.inputDecoration(
                            label: 'Data de nascimento',
                            hint: 'DD/MM/AAAA',
                            prefixIcon: Icons.cake_outlined,
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [DateInputFormatter()],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Senha
                        TextField(
                          controller: _senhaController,
                          obscureText: _obscurePassword,
                          decoration: AppDecorations.inputDecoration(
                            label: 'Senha',
                            hint: 'Mínimo 6 caracteres',
                            prefixIcon: Icons.lock_outline,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Confirmar senha
                        TextField(
                          controller: _confirmarController,
                          obscureText: _obscureConfirmPassword,
                          decoration: AppDecorations.inputDecoration(
                            label: 'Confirmar senha',
                            hint: 'Digite a senha novamente',
                            prefixIcon: Icons.lock_outline,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword = !_obscureConfirmPassword;
                                });
                              },
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Botão
                        _carregando
                            ? const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryBlue,
                                ),
                              )
                            : ElevatedButton(
                                onPressed: _cadastrar,
                                style: AppDecorations.primaryButton,
                                child: const Text(
                                  'Cadastrar',
                                  style: AppTextStyles.buttonText,
                                ),
                              ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Link para login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Já tem uma conta? ',
                        style: AppTextStyles.bodyText,
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryBlue,
                        ),
                        child: const Text(
                          'Fazer login',
                          style: AppTextStyles.linkText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}