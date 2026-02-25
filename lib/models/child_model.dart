class Child {
  final String id;
  final String name;
  final DateTime birthDate;
  final String sex;
  
  Child({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.sex,
  });

  // Calcular idade
  String get age {
    final now = DateTime.now();
    final difference = now.difference(birthDate);
    final years = (difference.inDays / 365).floor();
    
    if (years > 0) {
      return '$years ${years == 1 ? 'ano' : 'anos'}';
    } else {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'mês' : 'meses'}';
    }
  }

  // Formatar data
  String get formattedBirthDate {
    return '${birthDate.day.toString().padLeft(2, '0')}/'
           '${birthDate.month.toString().padLeft(2, '0')}/'
           '${birthDate.year}';
  }
}