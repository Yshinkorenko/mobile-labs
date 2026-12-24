import '../data/rates.dart';

class ConverterState {
  final rates = Rates();
  final history = <String>[];
  String sourceCurrency = 'EUR';
  String targetCurrency = 'RUB';
  String? inputError;
  String? rateError;
  String? result;
  String rate = '';

  void resetResult() {
    inputError = null;
    rateError = null;
    result = null;
  }

  void swap() {
    String old = sourceCurrency;
    sourceCurrency = targetCurrency;
    targetCurrency = old;
    resetResult();
  }

  Future<void> convert(String input) async {
    resetResult();
    String text = input.trim().replaceAll(',', '.');
    if (text.isEmpty) {
      inputError = 'Введите сумму';
      return;
    }

    double? amount = double.tryParse(text);
    if (amount == null || !amount.isFinite) {
      inputError = 'Введите число';
      return;
    }
    if (amount < 0) {
      inputError = 'Сумма не может быть отрицательной';
      return;
    }

    double? price = await rates.load(sourceCurrency, targetCurrency);
    if (price == null) {
      rateError = 'Не удалось загрузить курсы';
      return;
    }

    double total = amount * price;
    if (!total.isFinite) {
      inputError = 'Слишком большая сумма';
      return;
    }

    result = total.toStringAsFixed(2).replaceAll('.', ',');
    rate = price.toStringAsFixed(4).replaceAll('.', ',');
    String from = text.replaceAll('.', ',');
    history.insert(0, '$from $sourceCurrency → $result $targetCurrency');
    if (history.length > 5) history.removeLast();
  }
}
