import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/snackbar_utils.dart';
import '../../styles/app_styles.dart';
import 'login_screen.dart';

/// Tela para redefinir a senha com fluxo: Email → Código OTP → Nova Senha
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _emailController = TextEditingController();
  final _codigoController = TextEditingController();
  final _novaSenhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();
  final _authService = AuthService();

  bool _carregando = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Estado da tela: 1 = Email, 2 = Código, 3 = Nova Senha
  int _etapa = 1;

  @override
  void dispose() {
    _emailController.dispose();
    _codigoController.dispose();
    _novaSenhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  // ETAPA 1: Enviar código para email
  Future<void> _enviarCodigoEmail() async {
    if (_emailController.text.isEmpty) {
      SnackBarUtils.showError(context, 'Digite seu e-mail');
      return;
    }

    setState(() => _carregando = true);

    try {
      await _authService.recuperarSenha(_emailController.text.trim());
      if (mounted) {
        SnackBarUtils.showSuccess(context, 'Código enviado para seu e-mail!');
        setState(() => _etapa = 2);
      }
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'Erro ao enviar código. Verifique o e-mail.');
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  // ETAPA 2: Validar código OTP
  Future<void> _validarCodigo() async {
    if (_codigoController.text.isEmpty) {
      SnackBarUtils.showError(context, 'Digite o código recebido no e-mail');
      return;
    }

    setState(() => _carregando = true);

    try {
      await _authService.verificarOTP(
        _emailController.text.trim(),
        _codigoController.text.trim(),
      );
      if (mounted) {
        SnackBarUtils.showSuccess(context, 'Código validado!');
        setState(() => _etapa = 3);
      }
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'Código inválido. Tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  // ETAPA 3: Redefinir senha
  Future<void> _resetarSenha() async {
    // Validação: verifica se ambos os campos foram preenchidos
    if (_novaSenhaController.text.isEmpty || _confirmarSenhaController.text.isEmpty) {
      SnackBarUtils.showError(context, 'Preencha todos os campos');
      return;
    }

    // Validação: verifica se a senha tem o comprimento mínimo
    if (_novaSenhaController.text.length < 6) {
      SnackBarUtils.showError(context, 'A senha deve ter 6 ou mais caracteres');
      return;
    }

    // Validação: verifica se as senhas conferem
    if (_novaSenhaController.text != _confirmarSenhaController.text) {
      SnackBarUtils.showError(context, 'As senhas não conferem');
      return;
    }

    setState(() => _carregando = true);

    try {
      // Chama o serviço de autenticação para redefinir a senha
      await _authService.redefinirSenha(_novaSenhaController.text.trim());

      if (mounted) {
        SnackBarUtils.showSuccess(context, 'Senha redefinida com sucesso!');

        // Aguarda 2 segundos antes de voltar para login
        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'Erro ao redefinir senha');
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  // Função para voltar na etapa anterior
  void _voltarEtapa() {
    if (_etapa > 1) {
      setState(() => _etapa--);
    } else {
      Navigator.pop(context);
    }
  }

  // Função para obter título e subtítulo da etapa
  Map<String, String> _getTextoEtapa() {
    switch (_etapa) {
      case 1:
        return {
          'titulo': 'Recuperar Senha',
          'subtitulo': 'Digite seu e-mail para receber um código',
        };
      case 2:
        return {
          'titulo': 'Validar Código',
          'subtitulo': 'Verifique seu e-mail e digite o código',
        };
      case 3:
        return {
          'titulo': 'Nova Senha',
          'subtitulo': 'Defina uma nova senha para sua conta',
        };
      default:
        return {'titulo': 'Recuperar Senha', 'subtitulo': ''};
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = _getTextoEtapa();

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
                      Icons.lock_reset,
                      size: 60,
                      color: AppColors.primaryBlue,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Título
                  Text(
                    textos['titulo']!,
                    style: AppTextStyles.title,
                  ),

                  const SizedBox(height: 8),

                  // Subtítulo
                  Text(
                    textos['subtitulo']!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle,
                  ),

                  const SizedBox(height: 48),

                  // Card com campos
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: AppDecorations.cardDecoration,
                    child: Column(
                      children: [
                        // ETAPA 1: Email
                        if (_etapa == 1)
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: AppDecorations.inputDecoration(
                              label: 'E-mail',
                              hint: 'seu@email.com',
                              prefixIcon: Icons.email_outlined,
                            ),
                          ),

                        // ETAPA 2: Código OTP
                        if (_etapa == 2)
                          TextField(
                            controller: _codigoController,
                            keyboardType: TextInputType.number,
                            maxLength: 8,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 20, letterSpacing: 8),
                            decoration: AppDecorations.inputDecoration(
                              label: 'Código de Recuperação',
                              hint: '00000000',
                              prefixIcon: Icons.security,
                            ),
                          ),

                        // ETAPA 3: Nova Senha
                        if (_etapa == 3) ...[
                          TextField(
                            controller: _novaSenhaController,
                            obscureText: _obscurePassword,
                            decoration: AppDecorations.inputDecoration(
                              label: 'Nova Senha',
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

                          TextField(
                            controller: _confirmarSenhaController,
                            obscureText: _obscureConfirmPassword,
                            decoration: AppDecorations.inputDecoration(
                              label: 'Confirmar Senha',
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
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Botão de Ação
                        _carregando
                            ? const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryBlue,
                                ),
                              )
                            : ElevatedButton(
                                onPressed: () {
                                  if (_etapa == 1) {
                                    _enviarCodigoEmail();
                                  } else if (_etapa == 2) {
                                    _validarCodigo();
                                  } else if (_etapa == 3) {
                                    _resetarSenha();
                                  }
                                },
                                style: AppDecorations.primaryButton,
                                child: Text(
                                  _etapa == 1
                                      ? 'Enviar Código'
                                      : _etapa == 2
                                          ? 'Validar Código'
                                          : 'Redefinir Senha',
                                  style: AppTextStyles.buttonText,
                                ),
                              ),

                        const SizedBox(height: 16),

                        // Botão Voltar
                        TextButton(
                          onPressed: _voltarEtapa,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primaryBlue,
                          ),
                          child: Text(
                            _etapa == 1 ? 'Voltar ao Login' : 'Voltar',
                            style: AppTextStyles.bodyText,
                          ),
                        ),
                      ],
                    ),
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
