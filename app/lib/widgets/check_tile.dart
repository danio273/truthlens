import 'package:flutter/material.dart';

import '../models/check.dart';
import '../models/source.dart';
import '../theme.dart';
import '../utils/open_url.dart';
import '../utils/plural.dart';
import 'status_icon.dart';

class CheckTile extends StatefulWidget {
  final Check check;
  final bool isFirst;
  final bool isLast;

  final Widget? footer;

  const CheckTile({
    super.key,
    required this.check,
    this.isFirst = true,
    this.isLast = true,
    this.footer,
  });

  @override
  State<CheckTile> createState() => CheckTileState();
}

class CheckTileState extends State<CheckTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final check = widget.check;
    final sources = check.sources ?? const <Source>[];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: cs.surfaceContainerLow,
        borderRadius:
            groupRadius(isFirst: widget.isFirst, isLast: widget.isLast),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: check.description != null
                  ? () => setState(() => _expanded = !_expanded)
                  : null,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                child: Row(
                  children: [
                    StatusIcon(check.status),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(check.title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            check.shortDescription,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                          if (!_expanded && sources.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              sourcesLabel(sources.length),
                              style: theme.textTheme.labelLarge
                                  ?.copyWith(color: cs.primary),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (check.description != null) ...[
                      const SizedBox(width: 8),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.expand_more,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _expanded && check.description != null
                  ? _details(theme, check.description!, sources)
                  : const SizedBox(width: double.infinity),
            ),
            if (widget.footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: widget.footer,
              ),
          ],
        ),
      ),
    );
  }

  Widget _details(ThemeData theme, String description, List<Source> sources) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          if (sources.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final source in sources)
                  ActionChip(
                    avatar: const Icon(Icons.link),
                    label: Text(_textLimit(source.title, 32)),
                    tooltip:
                        "${_textLimit(source.snippet, 50)} ${source.displayLink}",
                    onPressed: () => openUrl(source.link),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _textLimit(String text, int max) {
    return text.length <= max ? text : "${text.substring(0, max)}...";
  }
}
