import 'package:flutter/material.dart';
import '../services/criancas_service.dart';
import '../utils/date_utils.dart' as meu;
import '../utils/snackbar_utils.dart';
import '../widgets/date_formatter.dart';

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
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome da criança',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.child_care),
              ),
            ),
            const SizedBox(height: 20),
            // NO FORMULÁRIO:
            TextFormField(
              controller: _dataController,
              decoration: InputDecoration( 
                labelText: 'Data de nascimento',
                hintText: 'DD/MM/AAAA',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                prefixIcon: const Icon(Icons.calendar_today, color: Colors.blue),
                filled: true,
                fillColor: Colors.grey.shade50,
                labelStyle: const TextStyle(color: Colors.blue),
                hintStyle: TextStyle(color: Colors.grey.shade400),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _carregando ? null : _salvar,
              child: _carregando
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}