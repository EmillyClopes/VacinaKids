// lib/models/vacinas_data.dart

class Vacina {
  final String nome;
  final String dose;
  final int idadeMeses; // idade recomendada em meses
  final String doencasEvitadas;
  
  Vacina({
    required this.nome,
    required this.dose,
    required this.idadeMeses,
    required this.doencasEvitadas,
  });
}

final List<Vacina> calendarioVacinas = [
  // AO NASCER
  Vacina(
    nome: 'BCG', 
    dose: 'Única', 
    idadeMeses: 0,
    doencasEvitadas: 'Formas graves de tuberculose e hanseníase'
  ),
  
  // 2 MESES
  Vacina(
    nome: 'Hepatite B', 
    dose: '1 dose', 
    idadeMeses: 2,
    doencasEvitadas: 'Hepatite B'
  ),
  Vacina(
    nome: 'Penta (DTP + Hib + HB)', 
    dose: '1ª dose', 
    idadeMeses: 2,
    doencasEvitadas: 'Difteria, tétano, coqueluche, hepatite B'
  ),
  Vacina(
    nome: 'Poliomielite inativada VIP', 
    dose: '1ª dose', 
    idadeMeses: 2,
    doencasEvitadas: 'Poliomielite (paralisia infantil)'
  ),
  Vacina(
    nome: 'Pneumocócica 10-valente', 
    dose: '1ª dose', 
    idadeMeses: 2,
    doencasEvitadas: 'Doenças pneumocócicas'
  ),
  Vacina(
    nome: 'Rotavírus', 
    dose: '1ª dose', 
    idadeMeses: 2,
    doencasEvitadas: 'Gastrenterite viral (diarreia, vômito)'
  ),
  
  // 3 MESES
  Vacina(
    nome: 'Meningocócica C', 
    dose: '1ª dose', 
    idadeMeses: 3,
    doencasEvitadas: 'Doenças meningocócicas (meningite)'
  ),
  
  // 4 MESES
  Vacina(
    nome: 'Penta (DTP + Hib + HB)', 
    dose: '2ª dose', 
    idadeMeses: 4,
    doencasEvitadas: 'Difteria, tétano, coqueluche, hepatite B'
  ),
  Vacina(
    nome: 'VIP (Poliomielite inativada VIP)', 
    dose: '2ª dose', 
    idadeMeses: 4,
    doencasEvitadas: 'Poliomielite (paralisia infantil)'
  ),
  Vacina(
    nome: 'Pneumocócica 10-valente', 
    dose: '2ª dose', 
    idadeMeses: 4,
    doencasEvitadas: 'Doenças pneumocócicas'
  ),
  Vacina(
    nome: 'Rotavírus humano', 
    dose: '2ª dose', 
    idadeMeses: 4,
    doencasEvitadas: 'Gastrenterite viral (diarreia, vômito)'
  ),
  
  // 5 MESES
  Vacina(
    nome: 'Meningocócica C', 
    dose: '2ª dose', 
    idadeMeses: 5,
    doencasEvitadas: 'Doenças meningocócicas'
  ),
  
  // 6 MESES
  Vacina(
    nome: 'Penta (DTP + Hib + HB)', 
    dose: '3ª dose', 
    idadeMeses: 6,
    doencasEvitadas: 'Difteria, tétano, coqueluche, hepatite B'
  ),
  Vacina(
    nome: 'Poliomielite inativada VIP', 
    dose: '3ª dose', 
    idadeMeses: 6,
    doencasEvitadas: 'Poliomielite (paralisia infantil)'
  ),
  Vacina(
    nome: 'Influenza trivalente', 
    dose: '1ª dose', 
    idadeMeses: 6,
    doencasEvitadas: 'penta (DTP + Hib + HB)'
  ),
  Vacina(
    nome: 'COVID-19', 
    dose: '1ª dose', 
    idadeMeses: 6,
    doencasEvitadas: 'Formas graves da COVID-19'
  ),
  
  // 7 MESES
  Vacina(
    nome: 'COVID-19', 
    dose: '2ª dose', 
    idadeMeses: 7,
    doencasEvitadas: 'Formas graves da COVID-19'
  ),
  
  // 9 MESES
  Vacina(
    nome: 'COVID-19', 
    dose: '3ª dose', 
    idadeMeses: 9,
    doencasEvitadas: 'Formas graves da COVID-19'
  ),
  Vacina(
    nome: 'Febre Amarela', 
    dose: '1 dose', 
    idadeMeses: 9,
    doencasEvitadas: 'Febre amarela'
  ),
  
  // 12 MESES (1 ANO)
  Vacina(
    nome: 'Pneumocócica 10-valente', 
    dose: '1 dose de reforço', 
    idadeMeses: 12,
    doencasEvitadas: 'Doenças pneumocócicas'
  ),
  Vacina(
    nome: 'Meningocócica ACWY', 
    dose: '1 dose', 
    idadeMeses: 12,
    doencasEvitadas: 'Meningite (tipos A, C, W, Y)'
  ),
  Vacina(
    nome: 'Tríplice Viral', 
    dose: '1ª dose', 
    idadeMeses: 12,
    doencasEvitadas: 'Sarampo, caxumba, rubéola'
  ),
  
  // 15 MESES
  Vacina(
    nome: 'DTP', 
    dose: '1º dose reforço', 
    idadeMeses: 15,
    doencasEvitadas: 'Difteria, tétano, coqueluche'
  ),
  Vacina(
    nome: 'Poliomielite inativada VIP', 
    dose: '1 dose de reforço', 
    idadeMeses: 15,
    doencasEvitadas: 'Poliomielite (paralisia infantil)'
  ),
  Vacina(
    nome: 'Tríplice Viral SCR', 
    dose: '2ª dose', 
    idadeMeses: 15,
    doencasEvitadas: 'Sarampo, caxumba, rubéola'
  ),
  Vacina(
    nome: 'Varicela', 
    dose: '1ª dose', 
    idadeMeses: 15,
    doencasEvitadas: 'Varicela (catapora)'
  ),
  Vacina(
    nome: 'Hepatite A', 
    dose: '1 dose', 
    idadeMeses: 15,
    doencasEvitadas: 'Hepatite A'
  ),
  
  // 4 ANOS (48 MESES)
  Vacina(
    nome: 'DTP', 
    dose: '2º reforço', 
    idadeMeses: 48,
    doencasEvitadas: 'Difteria, tétano, coqueluche'
  ),
  Vacina(
    nome: 'Febre amarela', 
    dose: '2ª dose', 
    idadeMeses: 48,
    doencasEvitadas: 'Febre amarela'
  ),
  Vacina(
    nome: 'Varicela', 
    dose: '2ª dose', 
    idadeMeses: 48,
    doencasEvitadas: 'Varicela (catapora)'
  ),
  
  // 5 ANOS (60 MESES) - Indígena
  //Vacina(
  //  nome: 'Pneumocócica 10-valente', 
  //  dose: '1 dose (indígena)', 
  //  idadeMeses: 60,
  //  doencasEvitadas: 'Doenças pneumocócicas'
  //),
  
  // A PARTIR DE 7 ANOS (84 MESES)
  Vacina(
    nome: 'dT (dupla adulto)', 
    dose: '3 doses (conforme histórico vacinal)', 
    idadeMeses: 84,
    doencasEvitadas: 'Difteria, tétano'
  ),
  
  // 9 A 14 ANOS (108 A 168 MESES)
  Vacina(
    nome: 'HPV4', 
    dose: '1 dose', 
    idadeMeses: 108,
    doencasEvitadas: 'Infecções por papilomavírus humano'
  ),
];

// Função para calcular status da vacina
String calcularStatusVacina(Vacina vacina, DateTime dataNascimento) {
  final hoje = DateTime.now();
  final idadeMeses = (hoje.difference(dataNascimento).inDays / 30).floor();
  
  if (idadeMeses >= vacina.idadeMeses) {
    // Se já tem idade pra tomar
    if (idadeMeses > vacina.idadeMeses + 12) { // 1 ano de atraso
      return 'Atrasada';
    } else {
      return 'Em dia';
    }
  } else {
    // Ainda não tem idade
    final mesesFaltando = vacina.idadeMeses - idadeMeses;
    if (mesesFaltando <= 3) {
      return 'Próxima dose';
    } else {
      return 'Agendada';
    }
  }
}