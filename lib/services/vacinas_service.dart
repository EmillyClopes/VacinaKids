import 'package:supabase_flutter/supabase_flutter.dart';

/// Serviço de vacinas e aplicações. Concentra acesso ao banco e regras
/// de negócio (pendente / aplicada / futura)..
class VacinasService {
  final _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getVacinas() async {
    final data = await _supabase
        .from('vacinas')
        .select()
        .order('idade_meses', ascending: true)
        .order('dose', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getVacinasAplicadas(String criancaId) async {
    final data = await _supabase
        .from('vacinas_aplicadas')
        .select()
        .eq('crianca_id', criancaId)
        .order('dose')
        .order('data_aplicacao', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<Map<String, dynamic>?> getVacinaById(String vacinaId) async {
    final res = await _supabase
        .from('vacinas')
        .select()
        .eq('id', vacinaId)
        .maybeSingle();
    return res != null ? Map<String, dynamic>.from(res) : null;
  }

  Future<void> registrarAplicacao({
    required String criancaId,
    required String vacinaId,
    required String nomeVacina,
    required int dose,
    required String dataAplicacaoIso,
  }) async {
    await _supabase.from('vacinas_aplicadas').insert({
      'crianca_id': criancaId,
      'vacina_id': vacinaId,
      'dose': dose,
      'data_aplicacao': dataAplicacaoIso,
      'aplicada': true,
    });
  }

  Future<Map<String, dynamic>?> getProximaDose({
  required String nomeVacina,
  required int doseAtual,
  }) async {
    final res = await _supabase
        .from('vacinas')
        .select()
        .eq('nome', nomeVacina)
        .eq('dose', doseAtual + 1)
        .maybeSingle();

    return res;
  }

Future<void> updateDataAplicacao(String aplicacaoId, String dataAplicacaoIso) async {
  print("ID recebido: $aplicacaoId");
  print("DATA recebida: $dataAplicacaoIso");

  final response = await _supabase
      .from('vacinas_aplicadas')
      .update({'data_aplicacao': dataAplicacaoIso})
      .eq('id', aplicacaoId)
      .select();

  print("Resposta Supabase:");
  print(response);
}

  /// Marca a aplicação como não aplicada (mantém o registro).
  Future<void> removerAplicacao(String aplicacaoId) async {
    await _supabase
        .from('vacinas_aplicadas')
        .update({'aplicada': false, 'data_aplicacao': null})
        .eq('id', aplicacaoId);
  }

  /// Exclui definitivamente o registro de aplicação do banco.
  Future<void> excluirAplicacao(String aplicacaoId) async {
    await _supabase
        .from('vacinas_aplicadas')
        .delete()
        .eq('id', aplicacaoId);
  }

  // --- Regras de negócio (vacina aplicada / pendente / futura) ---

  static bool isVacinaAplicada(
    List<Map<String, dynamic>> aplicadas,
    String vacinaId,
    int dose,
  ) {
    return aplicadas.any(
      (v) => v['vacina_id'] == vacinaId && v['dose'] == dose && v['aplicada'] == true,
    );
  }

  static bool isVacinaPendente(
    Map<String, dynamic> vacina,
    int idadeMeses,
    List<Map<String, dynamic>> aplicadas,
  ) {
    return vacina['idade_meses'] <= idadeMeses &&
        !isVacinaAplicada(aplicadas, vacina['id'], vacina['dose']);
  }

  static bool isVacinaFutura(Map<String, dynamic> vacina, int idadeMeses) {
    return vacina['idade_meses'] > idadeMeses;
  }

  static Map<String, dynamic>? getAplicacao(
  List<Map<String, dynamic>> aplicadas,
  Map<String, dynamic> vacina,
  ) {
    try {
      return aplicadas.firstWhere(
        (a) =>
            a['vacina_id'] == vacina['id'] &&
            a['dose'] == vacina['dose'] &&
            a['aplicada'] == true,
      );
    } catch (_) {
      return null;
    }
  }
}
