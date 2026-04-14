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

  Widget _buildTutorialStep(String titulo, String descricao) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            descricao,
            style: GoogleFonts.nunito(
              fontSize: 12,
              height: 1.6,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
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
                                        // o showAboutDialog já exisbe automáticamente um campo de show licenses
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
                                            const SizedBox(height: 20),
                                            
                                            // TUTORIAL SECTION
                                            Text(
                                              'COMO USAR O APLICATIVO',
                                              style: GoogleFonts.nunito(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.primaryBlue,
                                              ),
                                            ),
                                            const SizedBox(height: 14),
                                            
                                            // Tutorial Item 1
                                            _buildTutorialStep(
                                              '1 CADASTRAR UMA CRIANÇA',
                                              'Toque no ícone "+" na tela inicial ou vá para a aba "Crianças". '
                                              'Preencha o nome e data de nascimento. O app calculará automaticamente a idade em meses para mostrar as vacinas adequadas.',
                                            ),
                                            
                                            // Tutorial Item 2
                                            _buildTutorialStep(
                                              '2 REGISTRAR VACINAS APLICADAS',
                                              'Clique na criança desejada e acesse sua carteira. '
                                              'Toque em "Registrar" ao lado da vacina. Confirme a data de aplicação e pronto! A vacina aparecerá no histórico.',
                                            ),

                                            // Tutorial Item 3
                                            _buildTutorialStep(
                                              '3 VISUALIZAR INFORMAÇÕES SOBRE VACINAS',
                                              'Na carteira de cada criança, toque no ícone de informação (i) ao lado de uma vacina para ver detalhes como descrição, idade recomendada e próximas doses.',
                                            ),
                                            
                                            // Tutorial Item 4
                                            _buildTutorialStep(
                                              '4 VER PRÓXIMAS DOSES',
                                              'Ao registrar uma vacina, o app sugere automaticamente quando a próxima dose deve ser aplicada com base no cronograma recomendado.',
                                            ),
                                            
                                            // Tutorial Item 5
                                            _buildTutorialStep(
                                              '5 ACESSAR ABA LEMBRETES',
                                              'Veja todas as crianças e quantas vacinas estão pendentes. O app envia notificações automáticas em 3 e 7 dias para te lembrar.',
                                            ),
                                            
                                            // Tutorial Item 6
                                            _buildTutorialStep(
                                              '6 EDITAR OU REMOVER REGISTROS',
                                              'Na carteira de cada criança, você pode editar a data de aplicação (ícone de lápis) ou remover o registro (ícone de lixo).',
                                            ),
                                            
                                            // Tutorial Item 7
                                            _buildTutorialStep(
                                              '7 ATUALIZANDO SEU PERFIL',
                                              'Na aba "Perfil", clique em "EDITAR PERFIL" para atualizar suas informações pessoais. As alterações são salvas automaticamente.',
                                            ),
                                            
                                            const SizedBox(height: 16),
                                            
                                            // FEATURES SECTION
                                            Text(
                                              'FUNCIONALIDADES PRINCIPAIS',
                                              style: GoogleFonts.nunito(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.primaryBlue,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              '✓ Cadastro de múltiplas crianças\n'
                                              '✓ Registro de todas as vacinas aplicadas\n'
                                              '✓ Cronograma automático de próximas doses\n'
                                              '✓ Histórico completo vacinal por criança\n'
                                              '✓ Notificações automáticas de lembretes\n'
                                              '✓ Dados seguros armazenados em nuvem\n'
                                              '✓ Interface simples',
                                              style: GoogleFonts.nunito(
                                                fontSize: 13,
                                                height: 1.8,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            
                                            // TIPS SECTION
                                            Text(
                                              'DICAS ÚTEIS',
                                              style: GoogleFonts.nunito(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.primaryBlue,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              '• Mantenha as datas de nascimento precisas para cálculos corretos\n'
                                              '• Registre as vacinas assim que forem aplicadas\n'
                                              '• Ative as notificações para não perder lembretes\n'
                                              '• Consulte seu pediatra para dúvidas sobre o cronograma',
                                              style: GoogleFonts.nunito(
                                                fontSize: 13,
                                                height: 1.8,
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
