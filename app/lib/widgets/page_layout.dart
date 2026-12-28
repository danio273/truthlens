import 'package:flutter/material.dart';

import '../theme.dart';
import 'page_semantics.dart';

class ContentWidth extends StatelessWidget {
  final double maxWidth;
  final double vertical;
  final Widget child;

  const ContentWidth({
    super.key,
    this.maxWidth = contentWidth,
    this.vertical = 0,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < mobileBreakpoint;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: vertical,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

class ToolPage extends StatelessWidget {
  final String title;
  final String lead;
  final double maxWidth;
  final Widget child;

  const ToolPage({
    super.key,
    required this.title,
    required this.lead,
    this.maxWidth = contentWidth,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < mobileBreakpoint;

    return SingleChildScrollView(
      child: ContentWidth(
        maxWidth: maxWidth,
        vertical: isMobile ? 24 : 40,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Heading(title, level: 1, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(
                lead,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            SizedBox(height: isMobile ? 24 : 32),
            child,
          ],
        ),
      ),
    );
  }
}

class TwoColumns extends StatelessWidget {
  final Widget first;
  final Widget second;
  final double gap;
  final CrossAxisAlignment alignment;

  const TwoColumns({
    super.key,
    required this.first,
    required this.second,
    this.gap = 24,
    this.alignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 840) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, SizedBox(height: gap), second],
          );
        }

        return Row(
          crossAxisAlignment: alignment,
          children: [
            Expanded(child: first),
            SizedBox(width: gap),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
