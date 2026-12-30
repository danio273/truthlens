import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../models/check.dart';
import 'page_semantics.dart';

Future<Map<String, int>> _load() async {
  final response = await http
      .get(Uri.parse('https://api.truthlens.com.pl/stats'))
      .timeout(const Duration(seconds: 20));
  if (response.statusCode != 200) throw const FormatException();
  final json = jsonDecode(response.body) as Map<String, dynamic>;
  final total = json['total'] as int;
  final counts = {'total': total};
  for (final name in checkTitles.keys) {
    final count = json[name] as int;
    if (count < 0 || count > total) {
      throw const FormatException();
    }
    counts[name] = count;
  }
  return counts;
}

class Barometer extends StatefulWidget {
  const Barometer({super.key});

  @override
  State<Barometer> createState() => _BarometerState();
}

class _BarometerState extends State<Barometer> {
  late Future<Map<String, int>> _stats = _load();
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 5), (_) => _refresh());
  }

  void _refresh() => setState(() => _stats = _load());

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 18 : 32),
      decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(28)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.insights, color: cs.primary),
          const SizedBox(width: 8),
          Flexible(
              child: Text('Ostatnie 7 dni',
                  style:
                      theme.textTheme.labelLarge?.copyWith(color: cs.primary))),
        ]),
        const SizedBox(height: 8),
        Heading('Statystyki TruthLens', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 16),
        FutureBuilder<Map<String, int>>(
          future: _stats,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('Statystyki są chwilowo niedostępne.'),
                    TextButton(
                        onPressed: _refresh,
                        child: const Text('Spróbuj ponownie')),
                  ]);
            }
            final data = snapshot.data;
            if (data == null) return const LinearProgressIndicator();
            final total = data['total']!;
            if (total == 0) {
              return const Text(
                  'Czekamy na pierwszą pełną analizę. Wybierz „Sprawdź tekst”, a potem wróć na stronę główną.');
            }
            final share = data['manipulative_structure']! / total;
            final percent = NumberFormat('0.#%', 'pl').format(share);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                    spacing: 20,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(percent,
                          style: theme.textTheme.displayMedium?.copyWith(
                              color: cs.primary, fontWeight: FontWeight.w800)),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Text(
                            'Taki odsetek analizowanych tekstów AI oznaczyła jako potencjalnie manipulacyjne.',
                            style: theme.textTheme.titleMedium),
                      ),
                    ]),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 8),
                Text('Jak często AI zgłaszała zastrzeżenia?',
                    style: theme.textTheme.titleMedium),
                for (final entry in checkTitles.entries)
                  _Bar(
                      label: entry.value,
                      count: data[entry.key]!,
                      total: total),
                const SizedBox(height: 12),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text('Jak liczymy wyniki?'),
                  children: [
                    Text(
                        'Liczba pełnych analiz w ostatnich 7 dniach: ${NumberFormat.decimalPattern("pl").format(total)}. Główny wynik to odsetek żółtych i czerwonych ocen w kategorii „Struktura manipulacyjna”. Pozostałe paski pokazują takie oceny w innych kategoriach. Jeden tekst może mieć kilka ostrzeżeń. Liczymy także ponowne analizy tego samego tekstu. Pomijamy automatyczne skanowanie postów. Wyniki dotyczą tylko materiałów przesłanych do analizy.',
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                  ],
                ),
              ],
            );
          },
        ),
      ]),
    );
  }
}

class _Bar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  const _Bar({required this.label, required this.count, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = count / total;
    final percent = NumberFormat('0.#%', 'pl').format(share);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
          const SizedBox(width: 8),
          Tooltip(
              message: '$count z $total',
              child: Text(percent,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: theme.colorScheme.primary))),
        ]),
        const SizedBox(height: 6),
        LinearProgressIndicator(
            value: share,
            minHeight: 9,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: label),
      ]),
    );
  }
}
