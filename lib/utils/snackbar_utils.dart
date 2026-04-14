import 'package:flutter/material.dart';

/// Utilitário centralizado para exibir mensagens (SnackBar) no app.
/// Evita repetição de código nas telas.
class SnackBarUtils {
  static void showError(BuildContext context, String texto) { 
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating, 
      ),
    );
  }

  static void showSuccess(BuildContext context, String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Exibe mensagem com cor verde (sucesso) ou vermelha (erro).
  static void show(BuildContext context, String texto, {bool erro = true}) {
    if (erro) {
      showError(context, texto);
    } else {
      showSuccess(context, texto);
    }
  }
}
