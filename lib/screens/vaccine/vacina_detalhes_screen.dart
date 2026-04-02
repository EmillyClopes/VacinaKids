import 'package:flutter/material.dart';
import '../../services/vacinas_service.dart';
import '../../utils/date_utils.dart' as app_date;
import 'registrar_vacina.dart';

class VacinaDetalhesScreen extends StatefulWidget {
  final Map<String, dynamic> vacina;
  final Map<String, dynamic> crianca;
  final bool aplicada;
  
  const VacinaDetalhesScreen({
    super.key,
    required this.vacina,
    required this.crianca,
    required this.aplicada,
  });

  @override
  State<VacinaDetalhesScreen> createState() => _VacinaDetalhesScreenState();
}

class _VacinaDetalhesScreenState extends State<VacinaDetalhesScreen> {
  final _vacinasService = VacinasService();
  Map<String, dynamic>? _dadosVacina;

  @override
  void initState() {
    super.initState();
    _carregarDetalhes();
  }

  Future<void> _carregarDetalhes() async {
    try {
      _dadosVacina = await _vacinasService.getVacinaById(widget.vacina['id']);
      setState(() {});
    } catch (e) {
      // mantém widget.vacina como fallback
    }
  }

  @override
  Widget build(BuildContext context) {
    final vacina = _dadosVacina ?? widget.vacina;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(vacina['nome']),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Card principal da vacina
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nome e dose
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.medical_services,
                                    size: 32,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vacina['nome'],
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: vacina['dose'] == 1 
                                              ? Colors.green.shade50 
                                              : Colors.orange.shade50,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '${vacina['dose']}ª Dose',
                                          style: TextStyle(
                                            color: vacina['dose'] == 1 
                                                ? Colors.green.shade700 
                                                : Colors.orange.shade700,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Informações detalhadas
                            _buildInfoSection(
                              'Idade recomendada',
                              app_date.DateUtils.formatAgeMonths(vacina['idade_meses'] ?? 0),
                              Icons.timer,
                            ),
                            
                            const Divider(height: 24),
                            
                            // Descrição da vacina
                            _buildInfoSection(
                              'Descrição',
                              vacina['descricao'] ?? 'Sem descrição disponível',
                              Icons.description,
                              isLarge: true,
                            ),
                            
                            if (vacina['contraindicacoes'] != null) ...[
                              const Divider(height: 24),
                              _buildInfoSection(
                                'Contraindicações',
                                vacina['contraindicacoes'],
                                Icons.warning,
                                isLarge: true,
                                cor: Colors.orange,
                              ),
                            ],
                            
                            if (vacina['observacoes'] != null) ...[
                              const Divider(height: 24),
                              _buildInfoSection(
                                'Observações',
                                vacina['observacoes'],
                                Icons.info,
                                isLarge: true,
                                cor: Colors.blue,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Status e botão de ação
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.2),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Status',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.aplicada 
                                      ? Colors.green 
                                      : Colors.orange,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.aplicada 
                                      ? 'Vacina aplicada' 
                                      : 'Pendente',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: widget.aplicada 
                                        ? Colors.green 
                                        : Colors.orange,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    // Botão de aplicar (se não aplicada)
                    if (!widget.aplicada)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RegistrarVacinaScreen(
                                criancaId: widget.crianca['id'],
                                vacina: widget.vacina,
                                dataNascimentoCrianca: widget.crianca['data_nascimento'],
                              ),
                            ),
                          ).then((registrou) {
                            if (registrou == true) {
                              Navigator.pop(context, true); // Volta e atualiza
                            }
                          });
                        },
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Aplicar Vacina'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String titulo, String conteudo, IconData icone, {
    bool isLarge = false,
    Color cor = Colors.blue,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icone, size: 18, color: Colors.blue.shade700),
            const SizedBox(width: 8),
            Text(
              titulo,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 26),
          child: Text(
            conteudo,
            style: TextStyle(
              fontSize: isLarge ? 16 : 14,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}