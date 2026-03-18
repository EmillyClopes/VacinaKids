import 'package:supabase_flutter/supabase_flutter.dart';

/// Serviço de usuários e crianças. Concentra todas as chamadas ao banco
/// relacionadas a usuarios e criancas (evita lógica de dados nas telas).
class CriancasService {
  final _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> getUsuario(String userId) async {
    final res = await _supabase
        .from('usuarios')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return res != null ? Map<String, dynamic>.from(res) : null;
  }

  Future<List<Map<String, dynamic>>> getCriancas(String usuarioId) async {
    final data = await _supabase
        .from('criancas')
        .select()
        .eq('usuario_id', usuarioId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> addCrianca({
    required String usuarioId,
    required String nome,
    required String dataNascimento,
  }) async {
    await _supabase.from('criancas').insert({
      'usuario_id': usuarioId,
      'nome': nome,
      'data_nascimento': dataNascimento,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateCrianca(String criancaId, {required String nome, required String dataNascimento}) async {
    await _supabase
        .from('criancas')
        .update({'nome': nome, 'data_nascimento': dataNascimento})
        .eq('id', criancaId);
  }

  Future<void> deleteCrianca(String criancaId) async {
    await _supabase.from('criancas').delete().eq('id', criancaId);
  }
}
