import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../utils/date_utils.dart' as meu;
import '../../widgets/date_formatter.dart';
import '../../utils/snackbar_utils.dart';
import '../../styles/app_styles.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final supabase = Supabase.instance.client;

  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final dataController = TextEditingController();
  final senhaController = TextEditingController();

  bool loading = false;
  bool mostrarSenha = false;

  @override
  void initState() {
    super.initState();

    final user = supabase.auth.currentUser;

    emailController.text = user?.email ?? "";
    nomeController.text = user?.userMetadata?['nome'] ?? "";
    dataController.text = user?.userMetadata?['data_nascimento'] ?? "";
  }

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    dataController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  Future<void> salvar() async {
    if (nomeController.text.isEmpty ||
        emailController.text.isEmpty ||
        dataController.text.isEmpty) {
      SnackBarUtils.showError(context, "Preencha todos os campos");
      return;
    }

    if (!meu.DateUtils.isValidDate(dataController.text)) {
      SnackBarUtils.showError(context, "Data inválida");
      return;
    }

    setState(() => loading = true);

    try {
      final user = supabase.auth.currentUser;

      await supabase.auth.updateUser(
        UserAttributes(
          email: emailController.text,
          password: senhaController.text.isEmpty ? null : senhaController.text,
          data: {
            "nome": nomeController.text,
            "data_nascimento": dataController.text,
          },
        ),
      );

      await supabase
          .from('usuarios')
          .update({
            'nome': nomeController.text,
            'email': emailController.text,
            'data_nascimento': dataController.text,
          })
          .eq('id', user!.id);

      if (mounted) {
        SnackBarUtils.showSuccess(context, "Perfil atualizado!");
        Navigator.pop(context);
      }
    } catch (e) {
      SnackBarUtils.showError(context, "Erro: $e");
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Widget campoTexto({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool senha = false,
    TextInputType? teclado,
    List<TextInputFormatter>? formatters,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        obscureText: senha,
        keyboardType: teclado,
        inputFormatters: formatters,
        style: AppTextStyles.bodyText.copyWith(
          color: Colors.black87,
          fontWeight: FontWeight.w600,
        ),
        decoration: AppDecorations.inputDecoration(
          label: label,
          hint: hint,
          prefixIcon: icon,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: AppDecorations.iconContainer,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: AppDecorations.iconContainer,
                        child: const Icon(
                          Icons.person_outline,
                          size: 45,
                          color: AppColors.primaryBlue,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        "Editar Perfil",
                        style: AppTextStyles.title,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Atualize suas informações pessoais e senha",
                        style: AppTextStyles.subtitle,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 30),

                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: AppDecorations.cardDecoration,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Informações pessoais",
                              style: AppTextStyles.bodyText.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryBlue,
                              ),
                            ),

                            const SizedBox(height: 20),

                            campoTexto(
                              controller: nomeController,
                              label: "Nome",
                              hint: "Digite seu nome completo",
                              icon: Icons.person_outline,
                            ),

                            campoTexto(
                              controller: emailController,
                              label: "E-mail",
                              hint: "Digite seu e-mail",
                              icon: Icons.email_outlined,
                              teclado: TextInputType.emailAddress,
                            ),

                            campoTexto(
                              controller: dataController,
                              label: "Data de nascimento",
                              hint: "00/00/0000",
                              icon: Icons.cake_outlined,
                              teclado: TextInputType.number,
                              formatters: [DateInputFormatter()],
                            ),

                            const SizedBox(height: 10),

                            Divider(color: Colors.grey.withValues(alpha: 0.2)),

                            const SizedBox(height: 20),

                            Text(
                              "Alterar senha",
                              style: AppTextStyles.bodyText.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryBlue,
                              ),
                            ),

                            const SizedBox(height: 20),

                            campoTexto(
                              controller: senhaController,
                              label: "Nova senha",
                              hint: "Digite uma nova senha",
                              icon: Icons.lock_outline,
                              senha: !mostrarSenha,
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    mostrarSenha = !mostrarSenha;
                                  });
                                },
                                icon: Icon(
                                  mostrarSenha
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            ),

                            const SizedBox(height: 30),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: loading ? null : salvar,
                                style: AppDecorations.primaryButton,
                                child: loading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        "SALVAR ALTERAÇÕES",
                                        style: AppTextStyles.buttonText,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
