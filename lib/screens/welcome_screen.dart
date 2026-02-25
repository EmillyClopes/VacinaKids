import 'package:flutter/material.dart';
import 'add_child_screen.dart';
import '../widgets/custom_button.dart';
import 'dashboard_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ícone de boas-vindas
              Container(
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.family_restroom,
                  size: 80,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 40),
              
              // Texto de boas-vindas
              const Text(
                'Bem-vindo ao Vacina+!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 16),
              
              const Text(
                'Para começar a acompanhar o calendário vacinal, '
                'adicione uma criança.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 48),
              
              // Ilustração passo a passo
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStepItem('1', 'Adicionar criança'),
                  const SizedBox(width: 20),
                  _buildStepItem('2', 'Visualizar vacinas'),
                  const SizedBox(width: 20),
                  _buildStepItem('3', 'Receber lembretes'),
                ],
              ),
              const SizedBox(height: 60),
              
              // Botão para adicionar criança
              CustomButton(
                text: 'Adicionar Criança',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddChildScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              
              // Opção de pular (se quiser)
              TextButton(
                onPressed: () {
                  // Pular e ir direto para dashboard vazio
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DashboardScreen(),
                    ),
                  );
                },
                child: const Text('Agora não'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepItem(String number, String label) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}