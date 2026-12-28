import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../utils/show_message.dart';

class StepItem extends StatelessWidget {
  final int number;
  final String text;

  final String? copyText;

  const StepItem({
    super.key,
    required this.number,
    required this.text,
    this.copyText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          radius: 16,
          child: Text('$number', style: const TextStyle(fontSize: 14)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: theme.textTheme.bodyLarge),
                if (copyText != null) ...[
                  const SizedBox(height: 8),
                  ActionChip(
                    avatar: const Icon(Icons.copy),
                    label: Text(copyText!),
                    tooltip: 'Kopiuj adres',
                    onPressed: () => _copy(context, copyText!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _copy(BuildContext context, String value) async {
    String message;

    try {
      await Clipboard.setData(ClipboardData(text: value));
      message = 'Skopiowano $value';
    } on PlatformException {
      message = 'Nie udało się skopiować. Wpisz adres ręcznie: $value';
    }

    if (context.mounted) showMessage(context, message);
  }
}

class StepGroup extends StatelessWidget {
  final List<({String text, String? copyText})> steps;

  const StepGroup({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (i, step) in steps.indexed)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: groupRadius(
                isFirst: i == 0,
                isLast: i == steps.length - 1,
              ),
            ),
            child: StepItem(
              number: i + 1,
              text: step.text,
              copyText: step.copyText,
            ),
          ),
      ],
    );
  }
}
