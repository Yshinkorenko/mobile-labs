import 'dart:convert';

import 'package:http/http.dart' as http;

const currencies = {
  'EUR': 'Евро',
  'RUB': 'Российский рубль',
  'USD': 'Доллар США',
  'CNY': 'Китайский юань',
  'GBP': 'Фунтов стерлингов',
  'JPY': 'Японская иена',
  'KZT': 'Казахских тенге',
  'CHF': 'Швейцарский франк',
};

class Rates {
  DateTime? updatedAt;

  double price(Map currencies, String code) {
    if (code == 'RUB') return 1;
    final item = currencies[code];
    num value = item['Value'];
    num nominal = item['Nominal'];
    if (value <= 0 || nominal <= 0) throw FormatException();
    return value / nominal;
  }

  Future<double?> load(String from, String to) async {
    final url = Uri.parse('https://www.cbr-xml-daily.ru/daily_json.js');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      final prices = data['Valute'];
      updatedAt = DateTime.parse(data['Timestamp'] ?? data['Date']).toLocal();
      return price(prices, from) / price(prices, to);
    } catch (e) {
      return null;
    }
  }
}
