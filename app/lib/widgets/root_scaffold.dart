import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import '../utils/open_url.dart';
import 'github_icon.dart';
import 'new_post_button.dart';
import 'page_semantics.dart';

typedef _Destination = ({String route, String label, IconData icon});

const List<_Destination> _destinations = [
  (route: '/check', label: 'Sprawdź tekst', icon: Icons.fact_check_outlined),
  (route: '/educate', label: 'Ucz się', icon: Icons.school_outlined),
  (route: '/forum', label: 'Społeczność', icon: Icons.people_outline),
];

const _Destination _home =
    (route: '/', label: 'Start', icon: Icons.home_outlined);

const _Destination _extension = (
  route: '/extension',
  label: 'Rozszerzenie',
  icon: Icons.extension_outlined,
);

class RootScaffold extends StatelessWidget {
  final String location;
  final Widget child;

  const RootScaffold({super.key, required this.location, required this.child});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < mobileBreakpoint;

    return Scaffold(
      appBar: isMobile && location == _home.route
          ? null
          : PreferredSize(
              preferredSize: const Size.fromHeight(64),
              child: _TopBar(location: location, isMobile: isMobile),
            ),
      body: child,
      floatingActionButton: isMobile && location == '/forum'
          ? const NewPostButton(floating: true)
          : const SizedBox.shrink(),
      bottomNavigationBar: isMobile ? _BottomBar(location: location) : null,
    );
  }
}

class _TopBar extends StatelessWidget {
  final String location;
  final bool isMobile;

  const _TopBar({required this.location, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Material(
      color: cs.primaryContainer,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: contentWidth + 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  PageLink(
                    route: '/',
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: cs.onPrimaryContainer,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: () => context.go('/'),
                      child: Text(
                        'TruthLens',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: cs.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isMobile)
                    IconButton(
                      tooltip: 'Repozytorium GitHub',
                      color: cs.onPrimaryContainer,
                      icon: const GitHubIcon(),
                      onPressed: () => openUrl(repoUrl),
                    )
                  else
                    for (final item in [..._destinations, _extension])
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: _NavButton(
                          item: item,
                          selected: location == item.route,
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

class _NavButton extends StatelessWidget {
  final _Destination item;
  final bool selected;

  const _NavButton({required this.item, required this.selected});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Semantics(
      selected: selected,
      child: PageLink(
        route: item.route,
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: selected ? cs.onSurface : cs.onPrimaryContainer,
            backgroundColor: selected ? cs.surface : null,
            minimumSize: const Size(48, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          onPressed: () => context.go(item.route),
          child: Text(item.label),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final String location;

  const _BottomBar({required this.location});

  @override
  Widget build(BuildContext context) {
    final items = [_home, ..._destinations];
    final index = items.indexWhere((item) => item.route == location);

    return NavigationBar(
      selectedIndex: index < 0 ? 0 : index,
      indicatorColor: index < 0 ? Colors.transparent : null,
      onDestinationSelected: (i) => context.go(items[i].route),
      destinations: [
        for (final item in items)
          NavigationDestination(icon: Icon(item.icon), label: item.label),
      ],
    );
  }
}
