import 'package:flutter/material.dart';
import '../../services/vacinas_service.dart';
import '../../utils/confirm_dialog.dart';
import '../../utils/date_utils.dart' as app_date;
import '../../utils/snackbar_utils.dart';
import '../../widgets/date_formatter.dart';
import '../vaccine/registrar_vacina.dart';
import '../vaccine/vacina_detalhes_screen.dart';
import '../../styles/app_styles.dart';

class CriancaDetalhesScreen extends StatefulWidget {
  final Map<String, dynamic> crianca;

  const CriancaDetalhesScreen({super.key, required this.crianca});

  @override
  State<CriancaDetalhesScreen> createState() => _CriancaDetalhesScreenState();
}

class _CriancaDetalhesScreenState extends State<CriancaDetalhesScreen> {
  final _vacinasService = VacinasService();

  List<Map<String, dynamic>> _vacinas = [];
  List<Map<String, dynamic>> _vacinasAplicadas = [];
  bool _carregando = true;
  String _filtroAtual = 'Todas'; // Todas, Aplicadas, Pendentes, Futuras

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() => _carregando = true);

    try {
      _vacinas = await _vacinasService.getVacinas();
      _vacinasAplicadas = await _vacinasService.getVacinasAplicadas(
        widget.crianca['id'],
      );

      setState(() {});
    } catch (e) {
      SnackBarUtils.showError(context, 'Erro ao carregar vacinas');
    } finally {
      setState(() => _carregando = false);
    }
  }

  String _getDataAplicacao(Map<String, dynamic> vacina) {
    final aplicacao = VacinasService.getAplicacao(_vacinasAplicadas, vacina);

    return app_date.DateUtils.displayDate(
      aplicacao?['data_aplicacao']?.toString(),
    );
  }

  Future<void> _editarDataAplicacao(Map<String, dynamic> aplicacao) async {
    final dataController = TextEditingController(
      text: app_date.DateUtils.displayDate(
        aplicacao['data_aplicacao']?.toString(),
      ),
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar data da aplicação'),
        content: DatePickerField(
          controller: dataController,
          label: 'Data da aplicação',
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final texto = dataController.text.trim();
              final nascimento = widget.crianca['data_nascimento'];

              if (!app_date.DateUtils.isValidDate(texto)) {
                SnackBarUtils.showError(
                  context,
                  'Data inválida (use DD/MM/AAAA)',
                );
                return;
              }

              if (!app_date.DateUtils.isNotFuture(texto)) {
                SnackBarUtils.showError(context, 'A data não pode ser futura');
                return;
              }

              if (!app_date.DateUtils.isAfterBirth(texto, nascimento)) {
                SnackBarUtils.showError(
                  context,
                  'A data não pode ser antes do nascimento',
                );
                return;
              }

              final dataIso = app_date.DateUtils.toIsoFormat(texto);

              Navigator.pop(context);

              try {
                await _vacinasService.updateDataAplicacao(
                  aplicacao['id'].toString(),
                  dataIso,
                );

                if (!mounted) return;

                await _carregarDados();

                SnackBarUtils.showSuccess(context, 'Data atualizada');
              } catch (e) {
                if (!mounted) return;

                SnackBarUtils.showError(context, 'Erro ao atualizar data');
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Future<void> _excluirAplicacao(dynamic aplicacaoId) async {
    final confirmar = await showConfirmDialog(
      context,
      title: 'Excluir aplicação',
      message:
          'Deseja realmente excluir o registro desta aplicação? A vacina voltará a aparecer como pendente.',
      confirmText: 'Excluir',
      cancelText: 'Cancelar',
      confirmIsDestructive: true,
    );

    if (confirmar == true) {
      try {
        await _vacinasService.excluirAplicacao(aplicacaoId.toString());

        await _carregarDados();

        if (mounted) {
          SnackBarUtils.showSuccess(
            context,
            'Aplicação excluída. A vacina está pendente.',
          );
        }
      } catch (e) {
        if (mounted) {
          SnackBarUtils.showError(context, 'Erro ao excluir aplicação');
        }
      }
    }
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    final dataNasc = widget.crianca['data_nascimento']?.toString() ?? '';

    final idadeMeses = app_date.DateUtils.calculateAgeInMonths(dataNasc);

    final idadeTexto = app_date.DateUtils.formatAge(dataNasc);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.crianca['nome']),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _carregarDados,
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: _carregando
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryBlue,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: AppDecorations.cardDecoration,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AppColors.backgroundGradientStart,
                            child: Text(
                              widget.crianca['nome'][0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 30,
                                color: Color.fromARGB(255, 255, 255, 255),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.crianca['nome'],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Data nasc: ${widget.crianca['data_nascimento']}',
                                ),
                                Text('Idade: $idadeTexto'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Cards de resumo e filtro
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          _buildStatCard(
                            'Todas',
                            _vacinas.length.toString(),
                            AppColors.primaryBlue,
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            'Aplicadas',
                            _vacinasAplicadas
                                .where((v) => v['aplicada'] == true)
                                .length
                                .toString(),
                            Colors.green,
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            'Pendentes',
                            _vacinas
                                .where(
                                  (v) => VacinasService.isVacinaPendente(
                                    v,
                                    idadeMeses,
                                    _vacinasAplicadas,
                                  ),
                                )
                                .length
                                .toString(),
                            Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            'Futuras',
                            _vacinas
                                .where(
                                  (v) => VacinasService.isVacinaFutura(
                                    v,
                                    idadeMeses,
                                  ),
                                )
                                .length
                                .toString(),
                            Colors.grey.shade600,
                          ),
                        ],
                      ),
                    ),

                    // Lista de vacinas
                    Expanded(
                      child: ListView.builder(
                        itemCount: _vacinas.length,
                        itemBuilder: (context, index) {
                          final vacina = _vacinas[index];

                          final pendente = VacinasService.isVacinaPendente(
                            vacina,
                            idadeMeses,
                            _vacinasAplicadas,
                          );

                          final futura = VacinasService.isVacinaFutura(
                            vacina,
                            idadeMeses,
                          );

                          final aplicada = VacinasService.isVacinaAplicada(
                            _vacinasAplicadas,
                            vacina['id'],
                            vacina['dose'],
                          );
                          
                          // Filtro condicional
                          if (_filtroAtual == 'Aplicadas' && !aplicada) return const SizedBox.shrink();
                          if (_filtroAtual == 'Pendentes' && !pendente) return const SizedBox.shrink();
                          if (_filtroAtual == 'Futuras' && !futura) return const SizedBox.shrink();

                          // Define cor e ícone com base no status da vacina

                          Color cor;
                          IconData icone;

                          if (aplicada) {
                            cor = Colors.green;
                            icone = Icons.check_circle;
                          } else if (pendente) {
                            cor = Colors.orange;
                            icone = Icons.warning;
                          } else if (futura) {
                            cor = Colors.grey;
                            icone = Icons.schedule;
                          } else {
                            cor = Colors.blue;
                            icone = Icons.info;
                          }

                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryBlue.withValues(
                                    alpha: 0.05,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: cor.withValues(alpha: 0.2),
                                child: Icon(icone, color: cor),
                              ),
                              title: Text(vacina['nome']),
                              subtitle: Text(
                                '${vacina['dose']}ª dose - ${vacina['idade_meses']} meses',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.info_outline, color: AppColors.primaryBlue),
                                    tooltip: 'Ver detalhes',
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => VacinaDetalhesScreen(
                                            vacina: vacina,
                                            crianca: widget.crianca,
                                            aplicada: aplicada,
                                          ),
                                        ),
                                      ).then((atualizar) {
                                        if (atualizar == true) {
                                          _carregarDados();
                                        }
                                      });
                                    },
                                  ),
                                  if (aplicada)
                                    PopupMenuButton<String>(
                                      tooltip: 'Alterar aplicação',
                                      offset: const Offset(0, 40),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: Colors.green.shade200,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              _getDataAplicacao(vacina),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.green.shade700,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.arrow_drop_down,
                                              color: Colors.green.shade700,
                                              size: 16,
                                            ),
                                          ],
                                        ),
                                      ),
                                      onSelected: (value) async {
                                        final aplicacao =
                                            VacinasService.getAplicacao(
                                          _vacinasAplicadas,
                                          vacina,
                                        );

                                        if (aplicacao != null) {
                                          if (value == 'edit') {
                                            await _editarDataAplicacao(aplicacao);
                                          } else if (value == 'delete') {
                                            await _excluirAplicacao(
                                                aplicacao['id']);
                                          }
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.edit,
                                                color: Colors.orange,
                                                size: 20,
                                              ),
                                              SizedBox(width: 12),
                                              Text('Editar data'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                                size: 20,
                                              ),
                                              SizedBox(width: 12),
                                              Text('Excluir aplicação'),
                                            ],
                                          ),
                                        ),
                                      ],
                                    )
                                  else if (pendente)
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                RegistrarVacinaScreen(
                                                  criancaId: widget
                                                      .crianca['id'],
                                                  vacina: vacina,
                                                  dataNascimentoCrianca:
                                                      widget
                                                          .crianca['data_nascimento'],
                                                ),
                                          ),
                                        ).then((_) => _carregarDados());
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppColors.primaryBlue,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text(
                                        'Aplicar',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VacinaDetalhesScreen(
                                      vacina: vacina,
                                      crianca: widget.crianca,
                                      aplicada: aplicada,
                                    ),
                                  ),
                                ).then((atualizar) {
                                  if (atualizar == true) {
                                    _carregarDados();
                                  }
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String titulo, String valor, Color cor) {
    final isSelected = _filtroAtual == titulo;

    return GestureDetector(
      onTap: () {
        setState(() {
          _filtroAtual = titulo;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 100, // Largura fixa para ficar um card bem definido na scroll view horizontal
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? cor : cor.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? Border.all(color: Colors.white, width: 2) : Border.all(color: Colors.transparent, width: 2),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: cor.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              valor,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              titulo,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
