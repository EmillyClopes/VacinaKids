import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/snackbar_utils.dart';
import '../../styles/app_styles.dart';
import '../dashboard_screen.dart';
import 'register_screen.dart';
import 'reset_password_screen.dart';

// StatefulWidget é usado porque precisamos gerenciar estado (carregamento, visibilidade da senha)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// Classe que gerencia o estado da tela de login
class _LoginScreenState extends State<LoginScreen> {
  // Controladores para capturar o texto dos campos de entrada
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _authService = AuthService();
  bool _carregando = false;
  bool _obscurePassword = true;

  @override
  // Método chamado quando o widget é destruído
  // Libera memória dos controladores para evitar memory leak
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
      // Chama o serviço de autenticação com email e senha
      // .trim() remove espaços em branco das extremidades
      await _authService.login(
        _emailController.text.trim(),
        _senhaController.text.trim(),
      );

      // Verifica se o widget ainda está montado antes de atualizar UI
      if (mounted) {
        SnackBarUtils.show(context, 'Login bem-sucedido!', erro: false);

        // Remove a tela de login da stack e abre o dashboard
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

  // Função para recuperar senha - redireciona para a tela de reset
  void _esqueciSenha() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ResetPasswordScreen(),
      ),
    );
  }

  @override
  // Método que constrói toda a interface visual
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        // SafeArea garante que o conteúdo não seja escondido pelas bordas do dispositivo movel
        child: SafeArea(
          child: Center(
            // SingleChildScrollView permite scroll se o conteúdo for muito grande
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ===== ÍCONE =====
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

                  // ===== TÍTULO PRINCIPAL =====
                  Text('Olá, responsável!', style: AppTextStyles.title),

                  const SizedBox(height: 8),

                  // ===== SUBTÍTULO =====
                  Text(
                    'Acompanhe as vacinas das suas crianças',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle,
                  ),

                  const SizedBox(height: 48),

                  // login
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: AppDecorations.cardDecoration,
                    child: Column(
                      children: [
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

                        TextField(
                          controller: _senhaController,
                          obscureText:
                              _obscurePassword, // Oculta a senha quando true
                          decoration: AppDecorations.inputDecoration(
                            label: 'Senha',
                            hint: '••••••••',
                            prefixIcon: Icons.lock_outline,
                            // Botão para mostrar/ocultar a senha
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                // Alterna entre mostrar e ocultar a senha
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),

                        // ----- LINK "ESQUECEU A SENHA?" -----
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

                        // ----- BOTÃO DE LOGIN -----
                        // Mostra spinner enquanto carrega, senão mostra botão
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

                  // ===== LINK PARA CADASTRO =====
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Ainda não tem conta? ',
                        style: AppTextStyles.bodyText,
                      ),
                      TextButton(
                        onPressed: () {
                          // Navega para tela de cadastro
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
