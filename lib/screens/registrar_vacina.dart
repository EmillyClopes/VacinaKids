import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/autch_service.dart';

class RegistrarVacinaScreen extends StatefulWidget {
  final String criancaId;
  final Map<String, dynamic> vacina;
  final String dataNascimentoCrianca; // 👈 Adicione este parâmetro
  
  const RegistrarVacinaScreen({
    super.key,
    required this.criancaId,
    required this.vacina,
    required this.dataNascimentoCrianca, // 👈 Obrigatório
  });

  @override
  State<RegistrarVacinaScreen> createState() => _RegistrarVacinaScreenState();
}

class _RegistrarVacinaScreenState extends State<RegistrarVacinaScreen> {
  final _authService = AuthService();
  final _dataController = TextEditingController();
  bool _carregando = false;
  String? _erroData;

  @override
  void initState() {
    super.initState();
    // Pré-preenche com a data atual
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

  // Função para validar a data
  bool _validarData() {
    String texto = _dataController.text;
    
    // Verificar se tem 10 caracteres (DD/MM/AAAA)
    if (texto.length != 10) {
      setState(() => _erroData = 'Data incompleta');
      return false;
    }

    try {
      // Separar dia, mês e ano
      List<String> partes = texto.split('/');
      if (partes.length != 3) {
        setState(() => _erroData = 'Formato inválido. Use DD/MM/AAAA');
        return false;
      }

      int dia = int.parse(partes[0]);
      int mes = int.parse(partes[1]);
      int ano = int.parse(partes[2]);

      // Validar ranges básicos
      if (ano < 1900 || ano > DateTime.now().year) {
        setState(() => _erroData = 'Ano inválido');
        return false;
      }

      if (mes < 1 || mes > 12) {
        setState(() => _erroData = 'Mês inválido');
        return false;
      }

      // Validar dias por mês
      int diasNoMes = _diasNoMes(mes, ano);
      if (dia < 1 || dia > diasNoMes) {
        setState(() => _erroData = 'Dia inválido para este mês');
        return false;
      }

      // Criar objeto DateTime para comparar
      DateTime dataAplicacao = DateTime(ano, mes, dia);
      DateTime hoje = DateTime.now();
      
      // Não pode ser no futuro
      if (dataAplicacao.isAfter(hoje)) {
        setState(() => _erroData = 'Data não pode ser no futuro');
        return false;
      }

      // Validar se a data é anterior ao nascimento da criança
      List<String> nascParts = widget.dataNascimentoCrianca.split('/');
      DateTime dataNascimento = DateTime(
        int.parse(nascParts[2]),
        int.parse(nascParts[1]),
        int.parse(nascParts[0])
      );

      if (dataAplicacao.isBefore(dataNascimento)) {
        setState(() => _erroData = 'Data anterior ao nascimento da criança');
        return false;
      }

      // Calcular idade na data da aplicação
      int idadeMeses = (dataAplicacao.year - dataNascimento.year) * 12 +
                       (dataAplicacao.month - dataNascimento.month);
      
      if (dataAplicacao.day < dataNascimento.day) {
        idadeMeses--;
      }

      // Validar se a idade é compatível com a vacina
      int idadeRecomendada = widget.vacina['idade_meses'];
      if (idadeMeses < idadeRecomendada - 1) { // Tolerância de 1 mês para menos
        setState(() => _erroData = 
            'Idade mínima para esta vacina é ${idadeRecomendada} meses');
        return false;
      }

      // Se passou por todas as validações
      setState(() => _erroData = null);
      return true;

    } catch (e) {
      setState(() => _erroData = 'Data inválida');
      return false;
    }
  }

  int _diasNoMes(int mes, int ano) {
    if (mes == 2) {
      // Verificar ano bissexto
      if ((ano % 4 == 0 && ano % 100 != 0) || ano % 400 == 0) {
        return 29;
      }
      return 28;
    }
    if ([4, 6, 9, 11].contains(mes)) return 30;
    return 31;
  }

  Future<void> _registrar() async {
    if (!_validarData()) {
      return;
    }

    setState(() => _carregando = true);

    try {
      // Converte DD/MM/AAAA para YYYY-MM-DD
      List<String> partes = _dataController.text.split('/');
      String dataFormatada = 
          '${partes[2]}-${partes[1].padLeft(2, '0')}-${partes[0].padLeft(2, '0')}';

      // Registrar aplicação
      await _authService.supabase.from('vacinas_aplicadas').insert({
        'crianca_id': widget.criancaId,
        'vacina_id': widget.vacina['id'],
        'dose': widget.vacina['dose'],
        'data_aplicacao': dataFormatada,
        'aplicada': true,
      });

      if (mounted) {
        _mostrarMensagem('Vacina registrada com sucesso!', erro: false);
        Navigator.pop(context, true);
      }
    } catch (e) {
      print('❌ Erro ao registrar: $e');
      
      String mensagem = 'Erro ao registrar vacina';
      if (e.toString().contains('duplicate')) {
        mensagem = 'Esta dose já foi registrada!';
      }
      
      if (mounted) _mostrarMensagem(mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _mostrarMensagem(String texto, {bool erro = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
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
            
            // Campo de data com máscara e validação
            TextFormField(
              controller: _dataController,
              decoration: InputDecoration(
                labelText: 'DD/MM/AAAA',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.calendar_today, color: Colors.blue),
                hintText: 'DD/MM/AAAA',
                errorText: _erroData,
                errorStyle: const TextStyle(color: Colors.red),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
                TextInputFormatter.withFunction((oldValue, newValue) {
                  String text = newValue.text;
                  String newText = '';
                  
                  for (int i = 0; i < text.length; i++) {
                    if (i == 2 || i == 4) newText += '/';
                    newText += text[i];
                  }
                  
                  return newValue.copyWith(
                    text: newText,
                    selection: TextSelection.collapsed(offset: newText.length),
                  );
                }),
              ],
              onChanged: (value) {
                _validarData(); // Valida enquanto digita
              },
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