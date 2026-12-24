import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/rates.dart';
import '../logic/conversion.dart';
import 'layout.dart';

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  String amount = '';
  final state = ConverterState();
  bool loading = false;

  Future<void> convert() async {
    if (loading) return;
    setState(() => loading = true);
    await state.convert(amount);
    if (mounted) setState(() => loading = false);
  }

  void swapCurrencies() {
    bool recalculate = state.result != null;
    setState(state.swap);
    if (recalculate) convert();
  }

  @override
  Widget build(BuildContext context) {
    final status = statusPanel();
    return LabScreen(
      title: 'Конвертер валют',
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              TextField(
                key: const Key('amount'),
                enabled: !loading,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => convert(),
                onChanged: (text) {
                  amount = text;
                  setState(state.resetResult);
                },
                decoration: InputDecoration(
                  labelText: 'Сумма',
                  hintText: '100,00',
                  errorText: state.inputError,
                  errorMaxLines: 2,
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 8,
                children: [
                  Expanded(child: currencyField(true)),
                  IconButton(
                    onPressed: loading ? null : swapCurrencies,
                    tooltip: 'Поменять валюты местами',
                    style: IconButton.styleFrom(
                      backgroundColor: lilac,
                      foregroundColor: violet,
                      minimumSize: const Size.square(48),
                    ),
                    icon: const Icon(Icons.swap_horiz_rounded),
                  ),
                  Expanded(child: currencyField(false)),
                ],
              ),
              FilledButton.icon(
                onPressed: loading ? null : convert,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Конвертировать'),
              ),
            ],
          ),
        ),
        if (status != null) ...[const SizedBox(height: 14), status],
        if (state.history.isNotEmpty) ...[
          const SizedBox(height: 14),
          historyPanel(),
        ],
      ],
    );
  }

  Widget historyPanel() {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'История',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => setState(state.history.clear),
                child: const Text('Очистить'),
              ),
            ],
          ),
          for (String line in state.history) Text(line),
        ],
      ),
    );
  }

  Widget? statusPanel() {
    if (loading) {
      return const Panel(
        child: LinearProgressIndicator(semanticsLabel: 'Загрузка курсов'),
      );
    }

    final error = state.rateError;
    if (error != null) {
      return Panel(
        child: Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton.icon(
                onPressed: convert,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Повторить'),
              ),
            ],
          ),
        ),
      );
    }

    final result = state.result;
    if (result == null) return null;
    return resultPanel(result);
  }

  Widget currencyField(bool source) {
    final value = source ? state.sourceCurrency : state.targetCurrency;
    return DropdownButtonFormField<String>(
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: source ? 'Из' : 'В',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 13,
        ),
      ),
      selectedItemBuilder: (_) => [
        for (final item in currencies.keys) Text(item),
      ],
      items: [
        for (final item in currencies.keys)
          DropdownMenuItem(
            value: item,
            child: Text(
              '$item · ${currencies[item]}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: loading
          ? null
          : (next) {
              if (next == null) return;
              setState(() {
                if (source) {
                  state.sourceCurrency = next;
                } else {
                  state.targetCurrency = next;
                }
                state.resetResult();
              });
            },
    );
  }

  Widget resultPanel(String result) {
    final source = state.sourceCurrency;
    final target = state.targetCurrency;
    final date = DateFormat('dd.MM.yyyy, HH:mm').format(state.rates.updatedAt!);

    return Panel(
      dark: true,
      child: Semantics(
        liveRegion: true,
        child: Column(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Результат', style: TextStyle(color: Colors.white70)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$result $target',
                key: const Key('result'),
                style: const TextStyle(
                  color: lime,
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '1 $source = ${state.rate} $target',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(date, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
