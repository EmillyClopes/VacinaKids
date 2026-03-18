import 'package:flutter/material.dart';
import '../services/criancas_service.dart';
import '../utils/date_utils.dart' as meu;
import '../utils/snackbar_utils.dart';
import '../widgets/date_formatter.dart';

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
            const SizedBox(height: 16),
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
                prefixIcon: const Icon(Icons.calendar_today, color: Colors.blue),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
            ),
            const SizedBox(height: 30),
            _carregando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _salvar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      'SALVAR',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}