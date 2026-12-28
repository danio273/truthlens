import 'package:flutter/material.dart';

import '../models/check.dart';
import '../models/criteria_data.dart';
import '../models/flashcard.dart';
import '../services/mock_flashcards.dart';
import '../utils/open_url.dart';
import '../widgets/check_tile.dart';
import '../widgets/page_layout.dart';
import '../widgets/post_embed.dart';
import '../widgets/toggle_selector.dart';

enum CardStatus { solve, answer }

class EducateScreen extends StatefulWidget {
  const EducateScreen({super.key});

  @override
  State<EducateScreen> createState() => _EducateScreenState();
}

class _EducateScreenState extends State<EducateScreen> {
  final List<Flashcard> cards = flashcards;
  final List<CheckStatus> userAnswers =
      List.filled(criteria.length, CheckStatus.empty);

  int currentCardIndex = 0;
  CardStatus status = CardStatus.solve;

  Flashcard get card => cards[currentCardIndex];

  int get answeredCount =>
      userAnswers.where((answer) => answer != CheckStatus.empty).length;

  void clear() {
    setState(() {
      userAnswers.fillRange(0, userAnswers.length, CheckStatus.empty);
      status = CardStatus.solve;
    });
  }

  void showCard(int index) {
    currentCardIndex = index;
    clear();
  }

  int get points {
    var sum = 0;

    for (final (i, check) in card.answer.indexed) {
      final diff = (check.status.index - userAnswers[i].index).abs();

      if (diff == 0) sum += 3;
      if (diff == 1) sum += 1;
    }

    return sum;
  }

  @override
  Widget build(BuildContext context) {
    return ToolPage(
      title: 'Ucz się z nami',
      lead:
          'Analizuj krótkie teksty i ćwicz rozpoznawanie manipulacji, presji emocjonalnej i jakości źródeł.',
      child: TwoColumns(
        first: _cardColumn(),
        second: status == CardStatus.solve ? _solveColumn() : _answerColumn(),
      ),
    );
  }

  Widget _cardColumn() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'Fiszka ${currentCardIndex + 1} z ${cards.length}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: LinearProgressIndicator(
                value: (currentCardIndex + 1) / cards.length,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: PostEmbed(postId: card.postId),
        ),
        const SizedBox(height: 12),
        _cardButtons(),
      ],
    );
  }

  Widget _cardButtons() {
    final isLast = currentCardIndex == cards.length - 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 440;
        final padding =
            compact ? const EdgeInsets.symmetric(horizontal: 12) : null;

        final previous = OutlinedButton.icon(
          style: OutlinedButton.styleFrom(padding: padding),
          icon: const Icon(Icons.skip_previous),
          label: const Text('Poprzedni'),
          onPressed: currentCardIndex > 0
              ? () => showCard(currentCardIndex - 1)
              : null,
        );
        final next = FilledButton.tonalIcon(
          style: FilledButton.styleFrom(padding: padding),
          icon: const Icon(Icons.skip_next),
          label: const Text('Następny'),
          onPressed: isLast ? null : () => showCard(currentCardIndex + 1),
        );

        if (compact) {
          return Row(
            spacing: 8,
            children: [
              Expanded(child: previous),
              Expanded(child: next),
              IconButton(
                tooltip: 'Otwórz na X',
                color: Theme.of(context).colorScheme.primary,
                icon: const Icon(Icons.open_in_new),
                onPressed: () => openUrl(card.url),
              ),
            ],
          );
        }

        return Row(
          spacing: 12,
          children: [
            previous,
            next,
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Otwórz na X'),
              onPressed: () => openUrl(card.url),
            ),
          ],
        );
      },
    );
  }

  Widget _solveColumn() {
    final theme = Theme.of(context);
    final complete = answeredCount == criteria.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, criterion) in criteria.indexed)
          CheckTile(
            key: ValueKey('solve-$currentCardIndex-$i'),
            check: Check(
              title: criterion.title,
              shortDescription: criterion.shortDescription,
              description: criterion.description,
              status: userAnswers[i],
            ),
            isFirst: i == 0,
            isLast: i == criteria.length - 1,
            footer: ToggleSelector(
              options: criterion.options,
              selectedIndex: userAnswers[i].index - 1,
              onChanged: (option) => setState(
                () => userAnswers[i] = CheckStatus.values[option + 1],
              ),
            ),
          ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.send),
              label: const Text('Sprawdź'),
              onPressed: complete
                  ? () => setState(() => status = CardStatus.answer)
                  : null,
            ),
            if (!complete)
              Text(
                'Oceniono $answeredCount z ${criteria.length} kryteriów',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        ),
      ],
    );
  }

  Widget _answerColumn() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _scoreCard(theme),
        const SizedBox(height: 10),
        for (final (i, check) in card.answer.indexed)
          CheckTile(
            key: ValueKey('answer-$currentCardIndex-$i'),
            check: check,
            isFirst: i == 0,
            isLast: i == card.answer.length - 1,
            footer: Padding(
              padding: const EdgeInsets.only(left: 56),
              child: Text(
                'Twoja odpowiedź: ${criteria[i].options[userAnswers[i].index - 1]}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: userAnswers[i] == check.status
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          icon: const Icon(Icons.replay),
          label: const Text('Spróbuj ponownie'),
          onPressed: clear,
        ),
      ],
    );
  }

  Widget _scoreCard(ThemeData theme) {
    final cs = theme.colorScheme;
    final maxPoints = card.answer.length * 3;
    final percentage = points / maxPoints * 100;

    final (icon, message) = switch (percentage) {
      >= 75 => (Icons.emoji_events_outlined, 'Świetna analiza!'),
      >= 50 => (Icons.trending_up, 'Jesteś blisko. Porównaj odpowiedzi.'),
      _ => (Icons.menu_book_outlined, 'Zobacz, na co warto zwrócić uwagę.'),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 40, color: cs.onPrimaryContainer),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$points / $maxPoints pkt (${percentage.toStringAsFixed(0)}%)',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(color: cs.onPrimaryContainer),
                ),
                Text(
                  message,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: cs.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
