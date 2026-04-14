import 'package:flutter/material.dart';

class DateUtils {
  // ==================== FORMATAÇÃO ====================
  
  /// Converte DateTime para string no formato DD/MM/AAAA
  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
           '${date.month.toString().padLeft(2, '0')}/'
           '${date.year}';
  }

  /// Converte string DD/MM/AAAA para DateTime
  static DateTime parseDate(String dateStr) {
    try {
      List<String> parts = dateStr.split('/');
      if (parts.length != 3) throw Exception('Formato inválido');
      
      return DateTime(
        int.parse(parts[2]), // ano
        int.parse(parts[1]), // mês
        int.parse(parts[0]), // dia
      );
    } catch (e) {
      throw Exception('Data inválida: $dateStr');
    }
  }

  /// Converte string DD/MM/AAAA para formato ISO (YYYY-MM-DD) para o banco
  static String toIsoFormat(String dateStr) {
    try {
      List<String> parts = dateStr.split('/');
      return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
    } catch (e) {
      return dateStr; // retorna original se der erro
    }
  }

  /// Converte string ISO (YYYY-MM-DD) para DD/MM/AAAA
  static String fromIsoFormat(String isoDate) {
    try {
      if (isoDate.contains('-')) {
        List<String> parts = isoDate.split('-');
        return '${parts[2]}/${parts[1]}/${parts[0]}';
      }
      return isoDate;
    } catch (e) {
      return isoDate;
    }
  }

  /// Exibe data para o usuário: aceita ISO (YYYY-MM-DD ou com hora) ou DD/MM/AAAA.
  static String displayDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    String s = dateStr.contains('T') ? dateStr.substring(0, dateStr.indexOf('T')) : dateStr;
    if (s.contains('-')) return fromIsoFormat(s);
    return dateStr;
  }

  // ==================== CÁLCULO DE IDADE ====================

  /// Calcula idade em meses a partir da data de nascimento
  static int calculateAgeInMonths(String birthDate) {
    try {
      final birth = parseDate(birthDate); 
      final now = DateTime.now(); 
      
      int months = (now.year - birth.year) * 12 + // calcula anos em meses
                   (now.month - birth.month); // adiciona meses do ano atual
      
      // Ajuste: se dia atual < dia do nascimento, subtrai 1 mês
      if (now.day < birth.day) {
        months--; 
      }
      
      return months;
    } catch (e) {
      return 0;
    }
  }

  /// Calcula idade em anos e meses a partir da data de nascimento
  static Map<String, int> calculateAgeDetailed(String birthDate) {
    try {
      final birth = parseDate(birthDate);
      final now = DateTime.now();
      
      int years = now.year - birth.year;
      int months = now.month - birth.month;
      int days = now.day - birth.day;
      
      if (days < 0) {
        months--;
        // dias negativos já foram contabilizados
      }
      
      if (months < 0) {
        years--;
        months += 12;
      }
      
      return {
        'years': years,
        'months': months,
        'days': days >= 0 ? days : 30 + days, // aproximado
      };
    } catch (e) {
      return {'years': 0, 'months': 0, 'days': 0};
    }
  }

  /// Formata idade por extenso
  static String formatAge(String birthDate) {
    final age = calculateAgeDetailed(birthDate);
    final years = age['years']!;
    final months = age['months']!;
    
    if (years == 0 && months == 0) {
      return 'Recém-nascido';
    }
    
    String result = '';
    if (years > 0) {
      result += '$years ${_pluralize(years, 'ano', 'anos')}';
    }
    if (months > 0) {
      if (years > 0) result += ' e ';
      result += '$months ${_pluralize(months, 'mês', 'meses')}';
    }
    
    return result;
  }

  /// Formata idade em meses (para vacinas)
  static String formatAgeMonths(int months) {
    if (months < 12) {
      return '$months ${_pluralize(months, 'mês', 'meses')}';
    }
    
    int years = months ~/ 12;
    int remainingMonths = months % 12;
    
    if (remainingMonths == 0) {
      return '$years ${_pluralize(years, 'ano', 'anos')}';
    }
    
    return '$years ${_pluralize(years, 'ano', 'anos')} e $remainingMonths ${_pluralize(remainingMonths, 'mês', 'meses')}';
  }

  // ==================== VALIDAÇÃO ====================

  /// Valida se uma string é uma data válida no formato DD/MM/AAAA
  static bool isValidDate(String dateStr) {
    try {
      if (dateStr.length != 10) return false;
      
      List<String> parts = dateStr.split('/');
      if (parts.length != 3) return false;
      
      int day = int.parse(parts[0]);
      int month = int.parse(parts[1]);
      int year = int.parse(parts[2]);
      
      // Validações básicas
      if (year < 1900 || year > DateTime.now().year) return false;
      if (month < 1 || month > 12) return false;
      if (day < 1 || day > 31) return false;
      
      // Valida dias por mês
      if (day > _getDaysInMonth(month, year)) return false;
      
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Valida se a data não é futura
  static bool isNotFuture(String dateStr) {
    try {
      final date = parseDate(dateStr);
      final now = DateTime.now();
      return !date.isAfter(now);
    } catch (_) {
      return false;
    }
  }

  /// Valida se a data é anterior ao nascimento
  static bool isAfterBirth(String dateStr, String birthDateStr) {
    try {
      final date = parseDate(dateStr);
      final birth = parseDate(birthDateStr);
      return !date.isBefore(birth);
    } catch (_) {
      return false;
    }
  }

  /// Valida se a idade é suficiente para uma vacina
  static bool hasMinimumAge(String birthDate, int requiredMonths, {int tolerance = 1}) {
    try {
      final ageMonths = calculateAgeInMonths(birthDate);
      return ageMonths >= (requiredMonths - tolerance);
    } catch (_) {
      return false;
    }
  }

  // ==================== SELECIONADOR DE DATA (UI) ====================

  /// Exibe o calendário nativo de forma simplificada e retorna a data formatada
  static Future<String?> pickDate(
    BuildContext context, {
    String? initialDateStr,
    DateTime? firstDate,
    DateTime? lastDate,
    String? helpText,
  }) async {
    DateTime initial = DateTime.now();
    if (initialDateStr != null && initialDateStr.length == 10) {
      try {
        final partes = initialDateStr.split('/');
        if (partes.length == 3) {
          initial = DateTime(
            int.parse(partes[2]),
            int.parse(partes[1]),
            int.parse(partes[0]),
          );
        }
      } catch (_) {}
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate ?? DateTime(1900),
      lastDate: lastDate ?? DateTime.now(),
      helpText: helpText ?? 'Selecione a data',
    );

    if (picked != null) {
      return formatDate(picked);
    }
    return null;
  }

  // ==================== UTILITÁRIOS ====================

  /// Retorna a data atual formatada
  static String getCurrentFormattedDate() {
    final now = DateTime.now();
    return formatDate(now);
  }

  /// Compara se duas datas são iguais (ignorando hora)
  static bool isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  // ==================== FUNÇÕES PRIVADAS ====================

  static String _pluralize(int value, String singular, String plural) {
    return value == 1 ? singular : plural;
  }

  static int _getDaysInMonth(int month, int year) {
    if (month == 2) {
      // Verifica ano bissexto
      if ((year % 4 == 0 && year % 100 != 0) || year % 400 == 0) {
        return 29;
      }
      return 28;
    }
    if ([4, 6, 9, 11].contains(month)) return 30;
    return 31;
  }
}