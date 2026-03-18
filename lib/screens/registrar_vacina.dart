import 'package:flutter/material.dart';
import '../services/vacinas_service.dart';
import '../utils/date_utils.dart' as meu;
import '../utils/snackbar_utils.dart';
import '../widgets/date_formatter.dart';

class RegistrarVacinaScreen extends StatefulWidget {
  final String criancaId;
  final Map<String, dynamic> vacina;
  final String dataNascimentoCrianca;
  
  const RegistrarVacinaScreen({
    super.key,
    required this.criancaId,
    required this.vacina,
    required this.dataNascimentoCrianca,
  });

  @override
  State<RegistrarVacinaScreen> createState() => _RegistrarVacinaScreenState();
}

class _RegistrarVacinaScreenState extends State<RegistrarVacinaScreen> {
  final _vacinasService = VacinasService();
  final _dataController = TextEditingController();
  bool _carregando = false;
  String? _erroData;

  @override
  void initState() {
    super.initState();
    final hoje = DateTime.now();
    _dataController.text = 
        '${hoje.day.toString().padLeft(2, '0')}/'
        '${hoje.month.toString().padLeft(2, '0')}/'
        '${hoje.year}';
  }

  @override
  void dispose() {
    _dataController.dispose();
    super.dispose();
  }

  bool _validarData() {
    String texto = _dataController.text;
    
    if (!meu.DateUtils.isValidDate(texto)) {
      setState(() => _erroData = 'Data inválida');
      return false;
    }
    
    if (!meu.DateUtils.isNotFuture(texto)) {
      setState(() => _erroData = 'Data não pode ser no futuro');
      return false;
    }
    
    if (!meu.DateUtils.isAfterBirth(texto, widget.dataNascimentoCrianca)) {
      setState(() => _erroData = 'Data anterior ao nascimento');
      return false;
    }
    
    int idadeMeses = meu.DateUtils.calculateAgeInMonths(widget.dataNascimentoCrianca);
    int idadeRecomendada = widget.vacina['idade_meses'];
    
    if (idadeMeses < idadeRecomendada - 1) {
      setState(() => _erroData = 
          'Idade mínima é ${meu.DateUtils.formatAgeMonths(idadeRecomendada)}');
      return false;
    }
    
    setState(() => _erroData = null);
    return true;
  }

  Future<void> _registrar() async {
    if (!_validarData()) return;

    setState(() => _carregando = true);

    try {
      final dataIso = meu.DateUtils.toIsoFormat(_dataController.text);
      await _vacinasService.registrarAplicacao(
        criancaId: widget.criancaId,
        vacinaId: widget.vacina['id'],
        dose: widget.vacina['dose'],
        dataAplicacaoIso: dataIso,
      );

      if (mounted) {
        SnackBarUtils.show(context, 'Vacina registrada com sucesso!', erro: false);
        Navigator.pop(context, true);
      }
    } catch (e) {
      String mensagem = 'Erro ao registrar vacina';
      if (e.toString().contains('duplicate')) {
        mensagem = 'Esta dose já foi registrada!';
      }
      if (mounted) SnackBarUtils.showError(context, mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Vacina'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vacina',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.vacina['nome'],
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${widget.vacina['dose']}ª dose - ${widget.vacina['idade_meses']} meses',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              'Data da aplicação',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            TextFormField(
              controller: _dataController,
              decoration: InputDecoration(
                labelText: 'DD/MM/AAAA',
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
                errorText: _erroData,
                errorStyle: const TextStyle(color: Colors.red),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
              onChanged: (value) => _validarData(),
            ),
            
            const Spacer(),
            
            _carregando
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _registrar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'CONFIRMAR REGISTRO',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}