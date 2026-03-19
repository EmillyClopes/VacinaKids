import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/date_utils.dart' as meu;
import '../widgets/date_formatter.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final supabase = Supabase.instance.client;

  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final dataController = TextEditingController();
  final senhaController = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();

    final user = supabase.auth.currentUser;

    emailController.text = user?.email ?? "";
    nomeController.text = user?.userMetadata?['nome'] ?? "";
    dataController.text = user?.userMetadata?['data_nascimento'] ?? "";
  }

  InputDecoration campo(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

Future<void> salvar() async {

  if (nomeController.text.isEmpty ||
      emailController.text.isEmpty ||
      dataController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Preencha todos os campos")),
    );
    return;
  }

  if (!meu.DateUtils.isValidDate(dataController.text)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Data inválida")),
    );
    return;
  }

  setState(() => loading = true);

  try {

    final user = supabase.auth.currentUser;

    // Atualiza AUTH
    await supabase.auth.updateUser(
      UserAttributes(
        email: emailController.text,
        password: senhaController.text.isEmpty
            ? null
            : senhaController.text,
        data: {
          "nome": nomeController.text,
          "data_nascimento": dataController.text,
        },
      ),
    );

    // Atualiza tabela do banco
    await supabase
        .from('usuarios')
        .update({
          'nome': nomeController.text,
          'email': emailController.text,
          'data_nascimento': dataController.text,
        })
        .eq('id', user!.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Perfil atualizado!")),
      );
      Navigator.pop(context);
    }

  } catch (e) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Erro: $e")),
    );

  } finally {
    if (mounted) {
      setState(() => loading = false);
    }
  }
}

  Widget campoTexto({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool senha = false,
    TextInputType? teclado,
    List<TextInputFormatter>? formatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: senha,
        keyboardType: teclado,
        inputFormatters: formatters,
        decoration: campo(label, icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar Perfil"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          campoTexto(
            controller: nomeController,
            label: "Nome",
            icon: Icons.person,
          ),

          campoTexto(
            controller: emailController,
            label: "Email",
            icon: Icons.email,
            teclado: TextInputType.emailAddress,
          ),

          campoTexto(
            controller: dataController,
            label: "Data de nascimento",
            icon: Icons.cake,
            teclado: TextInputType.number,
            formatters: [DateInputFormatter()],
          ),

          const SizedBox(height: 10),

          const Text(
            "Alterar senha",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          campoTexto(
            controller: senhaController,
            label: "Nova senha",
            icon: Icons.lock,
            senha: true,
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: loading ? null : salvar,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "SALVAR ALTERAÇÕES",
                      style: TextStyle(fontSize: 16),
                    ),
            ),
          )
        ],
      ),
    );
  }
}