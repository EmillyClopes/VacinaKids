import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/snackbar_utils.dart';
import '../../styles/app_styles.dart';
import '../dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _authService = AuthService();
  bool _carregando = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _senhaController.text.isEmpty) {
      SnackBarUtils.showError(context, 'Preencha todos os campos');
      return;
    }

    setState(() => _carregando = true);

    try {
      await _authService.login(
        _emailController.text.trim(),
        _senhaController.text.trim(),
      );

      if (mounted) {
        SnackBarUtils.show(context, 'Login bem-sucedido!', erro: false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      }
    } catch (e) {
      SnackBarUtils.showError(context, 'E-mail ou senha inválidos');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _esqueciSenha() async {
    if (_emailController.text.isEmpty) {
      SnackBarUtils.showError(context, 'Digite seu e-mail no campo acima para recuperar a senha');
      return;
    }
    
    setState(() => _carregando = true);
    try {
      await _authService.recuperarSenha(_emailController.text.trim());
      if (mounted) {
        SnackBarUtils.showSuccess(context, 'E-mail de recuperação enviado!');
      }
    } catch (e) {
      if (mounted) SnackBarUtils.showError(context, 'Erro. Verifique o e-mail digitado.');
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
                      Icons.family_restroom,
                      size: 60,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Título
                  Text(
                    'Olá, responsável!',
                    style: AppTextStyles.title,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Acompanhe as vacinas das suas crianças',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle,
                  ),
                  
                  const SizedBox(height: 48),
                  
                  // Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: AppDecorations.cardDecoration,
                    child: Column(
                      children: [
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
                        
                        // Senha
                        TextField(
                          controller: _senhaController,
                          obscureText: _obscurePassword,
                          decoration: AppDecorations.inputDecoration(
                            label: 'Senha',
                            hint: '••••••••',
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
                        
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _esqueciSenha,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryBlue,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(50, 30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Esqueceu a senha?'),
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
                                onPressed: () {
                                  _login();
                                },
                                style: AppDecorations.primaryButton,
                                child: Text(
                                  'Entrar',
                                  style: AppTextStyles.buttonText,
                                ),
                              ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Link para cadastro
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Ainda não tem conta? ',
                        style: AppTextStyles.bodyText,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreen(),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryBlue,
                        ),
                        child: Text(
                          'Cadastre-se',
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