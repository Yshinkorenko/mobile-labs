import 'package:flutter/material.dart';

import '../logic/calculator_state.dart';
import 'layout.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final calc = CalculatorState();

  static const rows = [
    ['AC', '±', '^', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', ',', '⌫', '='],
  ];

  static const labels = {
    'AC': 'Очистить',
    '±': 'Изменить знак',
    '^': 'Степень',
    '÷': 'Разделить',
    '×': 'Умножить',
    '−': 'Вычесть',
    '+': 'Сложить',
    ',': 'Десятичная запятая',
    '⌫': 'Удалить последний символ',
    '=': 'Вычислить',
  };

  static const operations = ['+', '−', '×', '÷', '^'];

  void press(String key) {
    setState(() {
      if (key == '=') {
        calc.calculate();
      } else if (key == 'AC') {
        calc.clear();
      } else if (key == '±') {
        calc.toggleSign();
      } else if (key == '⌫') {
        calc.backspace();
      } else if (operations.contains(key)) {
        calc.selectOperation(key);
      } else {
        calc.enterCharacter(key == ',' ? '.' : key);
      }
    });
  }

  @override
  Widget build(BuildContext context) => LabScreen(
    title: 'Калькулятор',
    children: [
      displayPanel(),
      const SizedBox(height: 14),
      Panel(
        child: Column(
          spacing: 8,
          children: [
            for (final row in rows)
              Row(
                spacing: 8,
                children: [
                  for (final key in row) Expanded(child: keyButton(key)),
                ],
              ),
          ],
        ),
      ),
    ],
  );

  Widget displayPanel() {
    final noError = calc.error.isEmpty;
    return Panel(
      dark: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            calc.expression,
            key: const Key('expression'),
            textAlign: TextAlign.end,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 17),
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: SizedBox(
              height: 60,
              child: FittedBox(
                alignment: Alignment.centerRight,
                fit: BoxFit.scaleDown,
                child: Text(
                  calc.display,
                  key: const Key('display'),
                  style: TextStyle(
                    color: noError ? Colors.white : lime,
                    fontSize: noError ? 52 : 26,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget keyButton(String key) {
    final label = labels[key];
    final operation = operations.contains(key);
    var color = background;
    if (key == '=') {
      color = lime;
    } else if (operation) {
      color = violet;
    } else if (label != null) {
      color = lilac;
    }
    final button = FilledButton(
      onPressed: () => press(key),
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 58),
        padding: const EdgeInsets.all(4),
        foregroundColor: operation ? Colors.white : ink,
        backgroundColor: color,
        side: BorderSide(color: label == null ? line : Colors.transparent),
      ),
      child: Text(
        key,
        maxLines: 1,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 21),
      ),
    );
    if (label == null) return button;
    return Tooltip(message: label, child: button);
  }
}
