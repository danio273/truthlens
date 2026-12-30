import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import '../utils/open_url.dart';
import '../widgets/example_analysis.dart';
import '../widgets/barometer.dart';
import '../widgets/github_icon.dart';
import '../widgets/page_layout.dart';
import '../widgets/page_semantics.dart';

const _apiDocsUrl = "https://api.truthlens.com.pl/docs";

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isMobile = MediaQuery.sizeOf(context).width < mobileBreakpoint;
    final double sectionSpace = isMobile ? 48 : 80;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: cs.primaryContainer,
            child: SafeArea(
              bottom: false,
              child: ContentWidth(
                vertical: isMobile ? 40 : 64,
                child: TwoColumns(
                  gap: isMobile ? 32 : 56,
                  alignment: CrossAxisAlignment.center,
                  first: _intro(context, isMobile),
                  second: const ExampleAnalysis(),
                ),
              ),
            ),
          ),
          ContentWidth(
            vertical: sectionSpace,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Heading('Funkcje', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 24),
                const _FeatureGrid(),
                SizedBox(height: sectionSpace),
                const Barometer(),
              ],
            ),
          ),
          if (isMobile)
            Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Center(
                child: FilledButton.tonalIcon(
                  icon: const GitHubIcon(),
                  label: const Text('Repozytorium GitHub'),
                  onPressed: () => openUrl(repoUrl),
                ),
              ),
            )
          else
            ColoredBox(
              color: cs.surfaceContainerHigh,
              child: ContentWidth(
                vertical: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('TruthLens', style: theme.textTheme.titleMedium),
                    TextButton.icon(
                      icon: const GitHubIcon(),
                      label: const Text('Repozytorium GitHub'),
                      onPressed: () => openUrl(repoUrl),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _intro(BuildContext context, bool isMobile) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isMobile) ...[
          Text(
            'TruthLens',
            style: theme.textTheme.displayMedium
                ?.copyWith(color: color, fontSize: 56, letterSpacing: -2),
          ),
          const SizedBox(height: 12),
        ],
        Heading(
          'Twoje narzędzie do analizy tekstów',
          level: 1,
          style: (isMobile
                  ? theme.textTheme.headlineSmall
                  : theme.textTheme.displayMedium)
              ?.copyWith(color: color),
        ),
        SizedBox(height: isMobile ? 8 : 16),
        Text(
          'Sprawdzaj, ucz się, dziel się faktami',
          style: (isMobile
                  ? theme.textTheme.bodyLarge
                  : theme.textTheme.titleLarge)
              ?.copyWith(color: color),
        ),
        SizedBox(height: isMobile ? 24 : 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            PageLink(
              route: '/check',
              child: FilledButton.icon(
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Sprawdź tekst'),
                onPressed: () => context.go('/check'),
              ),
            ),
            PageLink(
              route: '/educate',
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: color,
                  side: BorderSide(color: color.withValues(alpha: 0.5)),
                ),
                onPressed: () => context.go('/educate'),
                child: const Text('Ucz się'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid();

  @override
  Widget build(BuildContext context) {
    final features = [
      (
        title: 'Rozszerzenie',
        description: 'Analizuj teksty bezpośrednio w przeglądarce.',
        icon: Icons.extension_outlined,
        route: '/extension',
      ),
      (
        title: 'Ucz się',
        description: 'Rozpoznawaj fake newsy za pomocą fiszek.',
        icon: Icons.school_outlined,
        route: '/educate',
      ),
      (
        title: 'Społeczność',
        description: 'Dziel się odkryciami, dyskutuj i weryfikuj wpisy.',
        icon: Icons.people_outline,
        route: '/forum',
      ),
      (
        title: 'API dla developerów',
        description: 'Samodzielne API gotowe do integracji w każdej aplikacji.',
        icon: Icons.api,
        route: null,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 640 ? 1 : 2;
        final rows = features.length ~/ columns;

        Radius corner(bool outer) => Radius.circular(outer ? 28 : 4);

        Widget cell(int row, int column) {
          final feature = features[row * columns + column];
          final top = row == 0, bottom = row == rows - 1;
          final left = column == 0, right = column == columns - 1;

          return _FeatureCard(
            title: feature.title,
            description: feature.description,
            icon: feature.icon,
            route: feature.route,
            borderRadius: BorderRadius.only(
              topLeft: corner(top && left),
              topRight: corner(top && right),
              bottomLeft: corner(bottom && left),
              bottomRight: corner(bottom && right),
            ),
          );
        }

        return Column(
          spacing: 4,
          children: [
            for (var row = 0; row < rows; row++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    for (var column = 0; column < columns; column++)
                      Expanded(child: cell(row, column)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final String? route;
  final BorderRadius borderRadius;

  const _FeatureCard({
    required this.title,
    required this.description,
    required this.icon,
    this.route,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;
    final route = this.route;

    final card = Material(
      color: theme.colorScheme.secondaryContainer,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => route == null ? openUrl(_apiDocsUrl) : context.go(route),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: theme.textTheme.bodyLarge?.copyWith(color: color),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.arrow_forward, size: 20, color: color),
            ],
          ),
        ),
      ),
    );

    return route == null ? card : PageLink(route: route, child: card);
  }
}
