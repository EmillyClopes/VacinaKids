import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/autch_service.dart';
import 'vacina_detalhes_screen.dart';
import 'registrar_vacina.dart';

class CriancaDetalhesScreen extends StatefulWidget {
  final Map<String, dynamic> crianca;
  
  const CriancaDetalhesScreen({super.key, required this.crianca});

  @override
  State<CriancaDetalhesScreen> createState() => _CriancaDetalhesScreenState();
}

class _CriancaDetalhesScreenState extends State<CriancaDetalhesScreen> {
  final _authService = AuthService();
  List<Map<String, dynamic>> _vacinas = [];
  List<Map<String, dynamic>> _vacinasAplicadas = [];
  bool _carregando = true;
  
  // Calcular idade da criança em meses
  int _calcularIdadeMeses(String dataNascimento) {
    try {
      List<String> partes = dataNascimento.split('/');
      DateTime nascimento = DateTime(
        int.parse(partes[2]),
        int.parse(partes[1]),
        int.parse(partes[0])
      );
      
      DateTime hoje = DateTime.now();
      int idadeMeses = (hoje.year - nascimento.year) * 12 +
                       (hoje.month - nascimento.month);
      
      if (hoje.day < nascimento.day) {
        idadeMeses--;
      }
      
      return idadeMeses;
    } catch (e) {
      return 0;
    }
  }

  // Verificar se vacina já foi aplicada
  bool _vacinaAplicada(String vacinaId, int dose) {
    return _vacinasAplicadas.any(
      (v) => v['vacina_id'] == vacinaId && v['dose'] == dose && v['aplicada'] == true
    );
  }

  // Verificar se vacina está pendente (idade suficiente e não aplicada)
  bool _vacinaPendente(Map<String, dynamic> vacina, int idadeMeses) {
    return vacina['idade_meses'] <= idadeMeses && 
           !_vacinaAplicada(vacina['id'], vacina['dose']);
  }

  // Verificar se vacina está futura (idade ainda não atingida)
  bool _vacinaFutura(Map<String, dynamic> vacina, int idadeMeses) {
    return vacina['idade_meses'] > idadeMeses;
  }

// Dentro do _carregarDados(), adicione um print para debug:
@override
void initState() {
  super.initState();
  _carregarDados();
}

Future<void> _carregarDados() async {
  setState(() => _carregando = true);

  try {
    // Buscar todas as vacinas
    final vacinasData = await _authService.supabase
        .from('vacinas')
        .select()
        .order('idade_meses', ascending: true)
        .order('dose', ascending: true);
    
    print('📊 Vacinas encontradas: ${vacinasData.length}'); // DEBUG
    
    // Buscar todas as vacinas aplicadas (para ter o histórico, mesmo quando não estiver marcada como aplicada)
    final aplicadasData = await _authService.supabase
        .from('vacinas_aplicadas')
        .select()
        .eq('crianca_id', widget.crianca['id']);
    
    print('💉 Aplicações encontradas: ${aplicadasData.length}'); // DEBUG

    setState(() {
      _vacinas = List<Map<String, dynamic>>.from(vacinasData);
      _vacinasAplicadas = List<Map<String, dynamic>>.from(aplicadasData);
    });
  } catch (e) {
    print('❌ Erro ao carregar vacinas: $e');
    _mostrarMensagem('Erro ao carregar vacinas');
  } finally {
    setState(() => _carregando = false);
  }
}

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: Colors.red),
    );
  }

  void _mostrarSucesso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: Colors.green),
    );
  }

  Map<String, dynamic>? _getAplicacao(Map<String, dynamic> vacina) {
    for (var aplicacao in _vacinasAplicadas) {
      if (aplicacao['vacina_id'] == vacina['id']) {
        return aplicacao;
      }
    }
    return null;
  }

  String _getDataAplicacao(Map<String, dynamic> vacina) {
    final aplicacao = _getAplicacao(vacina);
    return aplicacao?['data_aplicacao'] ?? '';
  }

  String _formatarData(String data) {
    if (data.isEmpty) return '';
    try {
      final parts = data.split('/');
      if (parts.length != 3) return data;
      final date = DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return data;
    }
  }

Future<void> _editarDataAplicacao(Map<String, dynamic> aplicacao) async {
  TextEditingController dataController = TextEditingController(
    text: aplicacao['data_aplicacao'] ?? '',
  );
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Editar data'),
      content: TextField(
        controller: dataController,
        decoration: const InputDecoration(
          labelText: 'DD/MM/AAAA',
          hintText: 'DD/MM/AAAA',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            
            // Atualizar no banco
            await _authService.supabase
                .from('vacinas_aplicadas')
                .update({'data_aplicacao': dataController.text})
                .eq('id', aplicacao['id']);
            
            _carregarDados();
            _mostrarMensagem('Data atualizada');
          },
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
}

Future<void> _removerAplicacao(dynamic aplicacaoId) async {
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirmar'),
      content: const Text('Deseja marcar esta vacina como não aplicada?'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Remover'),
        ),
      ],
    ),
  );

  if (confirmar == true) {
    try {
      await _authService.supabase
          .from('vacinas_aplicadas')
          .update({'aplicada': false, 'data_aplicacao': null})
          .eq('id', aplicacaoId);

      await _carregarDados();
      if (mounted) {
        _mostrarSucesso('Aplicação marcada como não aplicada');
      }
    } catch (e) {
      print('Erro ao remover aplicação: $e');
      if (mounted) {
        _mostrarMensagem('Erro ao remover aplicação');
      }
    }
  }
}

  @override
  Widget build(BuildContext context) {
    final idadeMeses = _calcularIdadeMeses(widget.crianca['data_nascimento']);
    final anos = (idadeMeses / 12).floor();
    final meses = idadeMeses % 12;
    
    String idadeTexto = '';
    if (anos > 0) {
      idadeTexto += '$anos ano${anos > 1 ? 's' : ''}';
    }
    if (meses > 0) {
      if (anos > 0) idadeTexto += ' e ';
      idadeTexto += '$meses mês${meses > 1 ? 'es' : ''}';
    }
    if (idadeMeses == 0) {
      idadeTexto = 'Recém-nascido';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.crianca['nome']),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _carregarDados,
          ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Card de informações da criança
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue.shade50,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.blue,
                        child: Text(
                          widget.crianca['nome'][0].toUpperCase(),
                          style: const TextStyle(fontSize: 30, color: Colors.white),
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
                            Text('Data nasc: ${widget.crianca['data_nascimento']}'),
                            Text('Idade: $idadeTexto'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Estatísticas
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _buildStatCard(
                        'Aplicadas',
                        _vacinasAplicadas.where((v) => v['aplicada'] == true).length.toString(),
                        Colors.green,
                      ),
                      const SizedBox(width: 8),
                      _buildStatCard(
                        'Pendentes',
                        _vacinas.where((v) => _vacinaPendente(v, idadeMeses)).length.toString(),
                        Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      _buildStatCard(
                        'Futuras',
                        _vacinas.where((v) => _vacinaFutura(v, idadeMeses)).length.toString(),
                        Colors.grey,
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
                      final pendente = _vacinaPendente(vacina, idadeMeses);
                      final futura = _vacinaFutura(vacina, idadeMeses);
                      final aplicada = _vacinaAplicada(vacina['id'], vacina['dose']);
                      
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

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: cor.withOpacity(0.2),
                            child: Icon(icone, color: cor),
                          ),
                          title: Text(vacina['nome']),
                          subtitle: Text('${vacina['dose']}ª dose - ${vacina['idade_meses']} meses'),
                          trailing: aplicada
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Data da aplicação (visível)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        _formatarData(_getDataAplicacao(vacina)),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.green.shade700,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Botão Editar (visível)
                                    IconButton(
                                      icon: Icon(Icons.edit, size: 18, color: Colors.blue.shade700),
                                      onPressed: () async {
                                        final aplicacao = _getAplicacao(vacina);
                                        if (aplicacao != null) await _editarDataAplicacao(aplicacao);
                                      },
                                    ),
                                    
                                    // Botão Excluir (visível)
                                    IconButton(
                                      icon: Icon(Icons.delete, size: 18, color: Colors.red.shade700),
                                      onPressed: () async {
                                        final aplicacao = _getAplicacao(vacina);
                                        if (aplicacao != null) await _removerAplicacao(aplicacao['id']);
                                      },
                                    ),
                                  ],
                                )
                              : (pendente
                                  ? ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => RegistrarVacinaScreen(
                                              criancaId: widget.crianca['id'],
                                              vacina: vacina,
                                              dataNascimentoCrianca: widget.crianca['data_nascimento'], 
                                            ),
                                          ),
                                        ).then((_) => _carregarDados());
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                      ),
                                      child: const Text('Aplicar'),
                                    )
                                  : null),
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
                                _carregarDados(); // Recarrega se uma vacina foi aplicada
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
    );
  }

  Widget _buildStatCard(String titulo, String valor, Color cor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: cor.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              valor,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: cor,
              ),
            ),
            Text(
              titulo,
              style: TextStyle(color: cor),
            ),
          ],
        ),
      ),
    );
  }
}