import 'dart:math' as math;

class CalculatorState {
  final parts = <String>[];
  String input = '';
  String lastExample = '';
  String error = '';

  String get display {
    if (error.isNotEmpty) return error;
    if (input.isEmpty) return '0';
    return localize(input);
  }

  String get expression {
    if (lastExample.isNotEmpty) return lastExample;
    String previous = parts.join(' ');
    return localize('$previous $input'.trim());
  }

  String localize(String text) {
    return text.replaceAll('.', ',').replaceAll('-', '−');
  }

  void clear() {
    parts.clear();
    input = '';
    lastExample = '';
    error = '';
  }

  void enterCharacter(String digit) {
    if (lastExample.isNotEmpty || error.isNotEmpty) clear();
    if (input.contains('e')) input = '';

    String digits = input.replaceAll('-', '').replaceAll('.', '');
    if (digits.length >= 15) return;
    if (digit == '.') {
      if (input.contains('.')) return;
      if (input.isEmpty) input = '0';
    } else {
      if (input == '0') input = '';
      if (input == '-0') input = '-';
    }
    input += digit;
  }

  void selectOperation(String sign) {
    if (error.isNotEmpty) clear();
    lastExample = '';
    if (input.isEmpty && parts.isNotEmpty) {
      parts.last = sign;
      return;
    }
    parts.add(input.isEmpty ? '0' : input);
    parts.add(sign);
    input = '';
  }

  void toggleSign() {
    if (error.isNotEmpty) clear();
    lastExample = '';
    if (input.isEmpty) input = '0';
    if (input.startsWith('-')) {
      input = input.substring(1);
    } else {
      input = '-$input';
    }
  }

  void backspace() {
    if (error.isNotEmpty || lastExample.isNotEmpty) {
      clear();
    } else if (input.isNotEmpty) {
      input = input.substring(0, input.length - 1);
      if (input == '-' || input.contains('e')) input = '';
    } else if (parts.isNotEmpty) {
      parts.removeLast();
      input = parts.removeLast();
    }
  }

  void calculate() {
    if (error.isNotEmpty || lastExample.isNotEmpty) return;
    if (input.isEmpty) {
      if (parts.isNotEmpty) error = 'Введите второе число';
      return;
    }

    lastExample = '$expression =';
    parts.add(input);
    calculatePowers();
    if (error.isNotEmpty) return;
    calculateSum();
  }

  void calculatePowers() {
    for (int i = parts.length - 2; i > 0; i -= 2) {
      if (parts[i] != '^') continue;
      double base = double.parse(parts[i - 1]);
      double exponent = double.parse(parts[i + 1]);
      double power = math.pow(base, exponent).toDouble();
      if (base == 0 && exponent < 0) {
        error = 'Деление на ноль';
      } else if (power.isNaN) {
        error = 'Степень не определена';
      } else if (!power.isFinite) {
        error = 'Результат слишком большой';
      }
      if (error.isNotEmpty) return;
      parts[i - 1] = power.toString();
      parts.removeRange(i, i + 2);
    }
  }

  void calculateSum() {
    double sum = 0;
    double term = double.parse(parts.first);
    for (int i = 1; i < parts.length; i += 2) {
      String sign = parts[i];
      double next = double.parse(parts[i + 1]);
      if (sign == '×') {
        term *= next;
      } else if (sign == '÷') {
        if (next == 0) {
          error = 'Деление на ноль';
          return;
        }
        term /= next;
      } else {
        sum += term;
        term = sign == '+' ? next : -next;
      }
    }

    double result = sum + term;
    if (!result.isFinite) {
      error = 'Результат слишком большой';
      return;
    }
    input = formatResult(result);
    parts.clear();
  }

  String formatResult(double number) {
    if (number == 0) return '0';
    double rounded = double.parse(number.toStringAsPrecision(15));
    if (!rounded.isFinite) return number.toString();
    String text = rounded.toString();
    if (text.endsWith('.0')) return text.substring(0, text.length - 2);
    return text;
  }
}
