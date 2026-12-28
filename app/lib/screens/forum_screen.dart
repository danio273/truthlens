import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/post.dart';
import '../services/mock_posts.dart';
import '../theme.dart';
import '../utils/plural.dart';
import '../widgets/new_post_button.dart';
import '../widgets/page_layout.dart';

enum _Sort { recent, popular }

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  _Sort _sort = _Sort.recent;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < mobileBreakpoint;
    final sorted = [...posts]..sort(
        (a, b) => switch (_sort) {
          _Sort.recent => b.date.compareTo(a.date),
          _Sort.popular => b.comments.compareTo(a.comments),
        },
      );

    return ToolPage(
      title: 'Forum Społeczności',
      lead: 'Przeglądaj wpisy, dziel się analizami i uczestnicz w dyskusjach.',
      maxWidth: 840,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              SegmentedButton<_Sort>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: _Sort.recent, label: Text('Najnowsze')),
                  ButtonSegment(
                    value: _Sort.popular,
                    label: Text('Najpopularniejsze'),
                  ),
                ],
                selected: {_sort},
                onSelectionChanged: (value) =>
                    setState(() => _sort = value.first),
              ),
              if (!isMobile) const NewPostButton(),
            ],
          ),
          const SizedBox(height: 22),
          for (final (i, post) in sorted.indexed)
            _PostTile(
              post: post,
              borderRadius:
                  groupRadius(isFirst: i == 0, isLast: i == sorted.length - 1),
            ),
          if (isMobile) const SizedBox(height: 64),
        ],
      ),
    );
  }
}

class _PostTile extends StatelessWidget {
  final Post post;
  final BorderRadius borderRadius;

  const _PostTile({required this.post, required this.borderRadius});

  String get _meta =>
      '${post.author}, ${DateFormat('dd.MM.yyyy').format(post.date)}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted =
        theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: cs.surfaceContainerLow,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: cs.secondaryContainer,
                  foregroundColor: cs.onSecondaryContainer,
                  child: Text(post.author.characters.first.toUpperCase()),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(_meta, style: muted),
                      const SizedBox(height: 10),
                      Text(post.summary, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 16,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Text(commentsLabel(post.comments), style: muted),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);

        return AlertDialog(
          title: Text(post.title),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _meta,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    post.content,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Zamknij'),
            ),
          ],
        );
      },
    );
  }
}
