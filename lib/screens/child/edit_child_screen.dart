import 'package:flutter/material.dart';
import '../../services/criancas_service.dart';
import '../../utils/date_utils.dart' as meu;
import '../../utils/snackbar_utils.dart';
import '../../widgets/date_formatter.dart';
import '../../styles/app_styles.dart';

class EditChildScreen extends StatefulWidget {
  final String criancaId;
  final String nomeAtual;
  final String dataAtual;
  
  const EditChildScreen({
    super.key,
    required this.criancaId,
    required this.nomeAtual,
    required this.dataAtual,
  });

  @override
  State<EditChildScreen> createState() => _EditChildScreenState();
}

class _EditChildScreenState extends State<EditChildScreen> {
  final _nomeController = TextEditingController();
  final _dataController = TextEditingController();
  final _criancasService = CriancasService();
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _nomeController.text = widget.nomeAtual;
    _dataController.text = widget.dataAtual;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_nomeController.text.isEmpty || _dataController.text.isEmpty) {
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

    setState(() => _carregando = true);

    try {
      await _criancasService.updateCrianca(
        widget.criancaId,
        nome: _nomeController.text.trim(),
        dataNascimento: _dataController.text.trim(),
      );

      if (mounted) {
        SnackBarUtils.show(context, 'Criança atualizada!', erro: false);
        Navigator.pop(context, true);
      }
    } catch (e) {
      SnackBarUtils.showError(context, 'Erro ao atualizar');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Criança'),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: AppDecorations.cardDecoration,
              child: Column(
                children: [
                  TextField(
                    controller: _nomeController,
                    decoration: AppDecorations.inputDecoration(
                      label: 'Nome da criança',
                      hint: 'Ex: João da Silva',
                      prefixIcon: Icons.child_care,
                    ),
                  ),
                  const SizedBox(height: 16),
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
                  const SizedBox(height: 32),
                  _carregando
                      ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                        )
                      : ElevatedButton(
                          onPressed: _salvar,
                          style: AppDecorations.primaryButton,
                          child: Text(
                            'Salvar Alterações',
                            style: AppTextStyles.buttonText,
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