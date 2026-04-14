import 'package:supabase_flutter/supabase_flutter.dart';

/// Classe responsável por gerenciar toda a Autenticação do usuário no aplicativo.
/// Utilizamos a classe `AuthService` para separar a lógica de banco de dados (Supabase)
/// das telas (Interface do Usuário). Isso facilita a manutenção e testes.
class AuthService {
  // Instância do cliente Supabase para acesso aos métodos de auth
  final supabase = Supabase.instance.client;

  // LOGIN (chama signInWithPassword)
  Future<AuthResponse> login(String email, String password) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // CADASTRO
  Future<AuthResponse> cadastrar(
    String email,
    String password, {
    Map<String, dynamic>? data,
  }) async {
    return await supabase.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  // RECUPERAÇÃO DE SENHA (Envia o E-mail com o código OTP)
  /// Chama a API do Supabase para enviar um e-mail de recuperação de senha.
  Future<void> recuperarSenha(String email) async {
    await supabase.auth.resetPasswordForEmail(email);
  }
  
  // VERIFICAR CÓDIGO OTP
  /// Verifica se o código de 6 dígitos que o usuário recebeu no e-mail está correto.
  Future<AuthResponse> verificarOTP(String email, String token) async {
    return await supabase.auth.verifyOTP(
      type: OtpType.recovery,
      token: token,
      email: email,
    );
  }

  // REDEFINIR SENHA
  /// Redefine a senha do usuário logado (ele fica logado após validar o OTP).
  Future<void> redefinirSenha(String novaSenha) async {
    await supabase.auth.updateUser(
      UserAttributes(password: novaSenha),
    );
  }

  // LOGOUT
  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  // USUÁRIO ATUAL
  User? get usuarioAtual => supabase.auth.currentUser;
}