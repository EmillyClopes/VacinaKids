import 'package:flutter/material.dart';
import '../../services/criancas_service.dart';
import '../../utils/date_utils.dart' as meu;
import '../../utils/snackbar_utils.dart';
import '../../widgets/date_formatter.dart';
import '../../styles/app_styles.dart';

class AddChildScreen extends StatefulWidget {
  final String usuarioId;
  
  const AddChildScreen({super.key, required this.usuarioId});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _nomeController = TextEditingController();
  final _dataController = TextEditingController();
  final _criancasService = CriancasService();
  bool _carregando = false;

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
      await _criancasService.addCrianca(
        usuarioId: widget.usuarioId,
        nome: _nomeController.text.trim(),
        dataNascimento: _dataController.text.trim(),
      );

      if (mounted) {
        SnackBarUtils.show(context, 'Criança cadastrada!', erro: false);
        Navigator.pop(context);
      }
    } catch (e) {
      SnackBarUtils.showError(context, 'Erro ao cadastrar');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adicionar Criança'),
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
                  const SizedBox(height: 20),
                  // NO FORMULÁRIO:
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
                            'Salvar Criança',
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