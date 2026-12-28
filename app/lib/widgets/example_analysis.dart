import 'package:flutter/material.dart';

import '../models/check.dart';
import '../theme.dart';
import 'status_icon.dart';

typedef _Finding = ({String title, String note, CheckStatus status});

const List<_Finding> _findings = [
  (
    title: 'Wiarygodność źródła',
    note: 'Nie podano nazwisk ani badań.',
    status: CheckStatus.questionable,
  ),
  (
    title: 'Jakość logiki',
    note: 'Jeden napój nie leczy wszystkiego.',
    status: CheckStatus.falseInfo,
  ),
  (
    title: 'Presja emocjonalna',
    note: 'Pośpiech zamiast argumentów.',
    status: CheckStatus.falseInfo,
  ),
  (
    title: 'Struktura manipulacyjna',
    note: 'Sugeruje spisek bez kontekstu.',
    status: CheckStatus.questionable,
  ),
];

const List<({String text, int? finding})> _passage = [
  (text: 'Naukowcy potwierdzają', finding: 0),
  (text: ': kawa ', finding: null),
  (text: 'leczy wszystkie choroby', finding: 1),
  (text: '! ', finding: null),
  (text: 'Media o tym milczą', finding: 3),
  (text: '. Udostępnij, ', finding: null),
  (text: 'zanim to usuną', finding: 2),
  (text: '!', finding: null),
];

class ExampleAnalysis extends StatefulWidget {
  const ExampleAnalysis({super.key});

  @override
  State<ExampleAnalysis> createState() => _ExampleAnalysisState();
}

class _ExampleAnalysisState extends State<ExampleAnalysis> {
  int _selected = 1;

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
                  Text.rich(
                    TextSpan(
                      children: [
                        for (final part in _passage)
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
            for (final (i, finding) in _findings.indexed)
              _findingTile(theme, i, finding),
          ],
        ),
      ),
    );
  }

  TextStyle? _phraseStyle(BuildContext context, int? finding) {
    if (finding == null) return null;

    final colors = statusColors(context, _findings[finding].status);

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
            isLast: index == _findings.length - 1,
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
