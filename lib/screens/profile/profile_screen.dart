import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../utils/confirm_dialog.dart';
import '../../utils/snackbar_utils.dart';
import '../../services/auth_service.dart';
import '../../styles/app_styles.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;

  User? user;

  @override
  void initState() {
    super.initState();
    user = supabase.auth.currentUser;
  }

  void atualizarUsuario() {
    setState(() {
      user = supabase.auth.currentUser;
    });
  }

  Widget infoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primaryBlue, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final metadata = user?.userMetadata ?? {};
    final nome = metadata['nome'] ?? "Usuário";

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                          boxShadow: AppShadows.iconShadow,
                        ),
                        child: Center(
                          child: Text(
                            nome[0].toUpperCase(),
                            style: GoogleFonts.nunito(
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        nome,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.title.copyWith(fontSize: 26),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Gerencie suas informações pessoais",
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subtitle,
                      ),

                      const SizedBox(height: 30),

                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: AppDecorations.cardDecoration,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Informações da conta",
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryBlue,
                              ),
                            ),

                            const SizedBox(height: 20),

                            infoTile(
                              Icons.person_outline,
                              "Nome",
                              metadata['nome'] ?? "Não informado",
                            ),

                            infoTile(
                              Icons.email_outlined,
                              "E-mail",
                              user?.email ?? "Não informado",
                            ),

                            infoTile(
                              Icons.cake_outlined,
                              "Data de nascimento",
                              metadata['data_nascimento'] ?? "Não informado",
                            ),

                            const SizedBox(height: 12),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const EditProfileScreen(),
                                    ),
                                  );

                                  atualizarUsuario();
                                },
                                style: AppDecorations.primaryButton,
                                icon: const Icon(Icons.edit_outlined),
                                label: Text(
                                  "EDITAR PERFIL",
                                  style: AppTextStyles.buttonText,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            const Divider(height: 28),

                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    child: TextButton.icon(
                                      onPressed: () {
                                        showAboutDialog(
                                          context: context,
                                          applicationName: 'VacinaKids',
                                          applicationVersion: '1.0.0',
                                          applicationIcon: Container(
                                            width: 50,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryBlue
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: const Icon(
                                              Icons.vaccines_rounded,
                                              color: AppColors.primaryBlue,
                                              size: 28,
                                            ),
                                          ),
                                          children: [
                                            const SizedBox(height: 12),
                                            Text(
                                              'O VacinaKids foi desenvolvido para ajudar pais e responsáveis no acompanhamento da carteira vacinal infantil de forma simples, prática e segura.',
                                              style: GoogleFonts.nunito(
                                                fontSize: 14,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(height: 18),
                                            Text(
                                              'Funcionalidades do aplicativo',
                                              style: GoogleFonts.nunito(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.primaryBlue,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              '• Cadastro de crianças\n'
                                              '• Registro de vacinas aplicadas\n'
                                              '• Controle de próximas doses\n'
                                              '• Visualização do histórico vacinal\n'
                                              '• Edição dos dados do perfil\n'
                                              '• Organização segura das informações',
                                              style: GoogleFonts.nunito(
                                                fontSize: 14,
                                                height: 1.6,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                      icon: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryBlue
                                              .withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.info_outline_rounded,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                      label: Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 12,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Sobre o aplicativo',
                                                style: GoogleFonts.nunito(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.primaryBlue,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Informações e funcionalidades do VacinaKids',
                                                style: GoogleFonts.nunito(
                                                  fontSize: 13,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TextButton.icon(
                          onPressed: () async {
                            final confirmar = await showConfirmDialog(
                              context,
                              title: 'Sair',
                              message: 'Deseja realmente sair do app?',
                              confirmText: 'Sair',
                              cancelText: 'Cancelar',
                              confirmIsDestructive: true,
                            );

                            if (confirmar == true) {
                              try {
                                await AuthService().logout();

                                if (context.mounted) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  SnackBarUtils.showError(
                                    context,
                                    'Erro ao sair',
                                  );
                                }
                              }
                            }
                          },
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.error,
                          ),
                          label: Text(
                            "Sair da conta",
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.error,
                            ),
                          ),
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
