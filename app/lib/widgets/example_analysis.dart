import 'package:flutter/material.dart';

import '../models/check.dart';
import '../theme.dart';
import 'status_icon.dart';
import 'toggle_selector.dart';

typedef _Finding = ({String title, String note, CheckStatus status});

const _titles = [
  'Wiarygodność źródła',
  'Jakość logiki',
  'Presja emocjonalna',
  'Struktura manipulacyjna',
];

const _neutral = [
  (text: 'W ankiecie kawiarni ', finding: 0),
  (text: '8 z 10 gości ', finding: 3),
  (text: 'stwierdziło, że ', finding: 2),
  (text: 'po kawie czuje się lepiej.', finding: 1),
];

const _dramatic = [
  (text: 'Naukowcy potwierdzają', finding: 0),
  (text: ': kawa ', finding: null),
  (text: 'leczy wszystkie choroby', finding: 1),
  (text: '! ', finding: null),
  (text: 'Media o tym milczą', finding: 3),
  (text: '. ', finding: null),
  (text: 'Udostępnij, zanim to usuną!', finding: 2),
];

const _neutralNotes = [
  'Podano, kto przeprowadził ankietę.',
  'Goście opisują własne samopoczucie.',
  'Autor spokojnie relacjonuje odpowiedzi.',
  'Widać, ile osób wzięło udział.',
];

const _dramaticNotes = [
  'Ankietę kawiarni przypisano naukowcom.',
  'Lepsze samopoczucie nie dowodzi wyleczenia.',
  'Presja czasu zachęca do wysłania wpisu bez sprawdzania.',
  'Autor sugeruje, że media ukrywają wyniki.',
];

class ExampleAnalysis extends StatefulWidget {
  const ExampleAnalysis({super.key});

  @override
  State<ExampleAnalysis> createState() => _ExampleAnalysisState();
}

class _ExampleAnalysisState extends State<ExampleAnalysis> {
  int _selected = 1;
  bool _manipulation = true;

  _Finding _finding(int index) {
    if (!_manipulation) {
      return (
        title: _titles[index],
        note: _neutralNotes[index],
        status: CheckStatus.verified
      );
    }

    final status =
        index == 0 ? CheckStatus.questionable : CheckStatus.falseInfo;
    return (title: _titles[index], note: _dramaticNotes[index], status: status);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Przykładowy wpis',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  ToggleSelector(
                    options: const ['Informacja', 'Manipulacja'],
                    selectedIndex: _manipulation ? 1 : 0,
                    onChanged: (i) => setState(() => _manipulation = i == 1),
                  ),
                  const SizedBox(height: 12),
                  Text.rich(
                    TextSpan(
                      children: [
                        for (final part
                            in (_manipulation ? _dramatic : _neutral))
                          TextSpan(
                            text: part.text,
                            style: _phraseStyle(context, part.finding),
                          ),
                      ],
                    ),
                    style: theme.textTheme.titleLarge?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < _titles.length; i++)
              _findingTile(theme, i, _finding(i)),
          ],
        ),
      ),
    );
  }

  TextStyle? _phraseStyle(BuildContext context, int? finding) {
    if (finding == null) return null;

    final colors = statusColors(context, _finding(finding).status);

    return TextStyle(
      backgroundColor: finding == _selected ? colors.container : null,
      decoration: TextDecoration.underline,
      decorationColor: colors.accent,
      decorationThickness: 2,
    );
  }

  Widget _findingTile(ThemeData theme, int index, _Finding finding) {
    final cs = theme.colorScheme;
    final selected = index == _selected;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? cs.secondaryContainer : cs.surfaceContainerLow,
          borderRadius: groupRadius(
            isFirst: index == 0,
            isLast: index == _titles.length - 1,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => setState(() => _selected = index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  StatusIcon(finding.status),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          finding.title,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          finding.note,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
