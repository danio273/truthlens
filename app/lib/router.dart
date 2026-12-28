import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'widgets/root_scaffold.dart';

import 'screens/home_screen.dart' show HomeScreen;
import 'screens/check_screen.dart' show CheckScreen;
import 'screens/educate_screen.dart' show EducateScreen;
import 'screens/forum_screen.dart' show ForumScreen;
import 'screens/extension_screen.dart' show ExtensionScreen;

GoRoute _route(String path, String title, Widget screen) => GoRoute(
      path: path,
      pageBuilder: (context, state) => NoTransitionPage(
        child: Title(
          title: title,
          color: Theme.of(context).colorScheme.primaryContainer,
          child: screen,
        ),
      ),
    );

final GoRouter router = GoRouter(
  routes: [
    ShellRoute(
      pageBuilder: (context, state, child) => NoTransitionPage(
        child: RootScaffold(location: state.uri.path, child: child),
      ),
      routes: [
        _route('/', 'TruthLens', const HomeScreen()),
        _route('/check', 'Sprawdź tekst – TruthLens', const CheckScreen()),
        _route('/educate', 'Ucz się – TruthLens', const EducateScreen()),
        _route('/forum', 'Społeczność – TruthLens', const ForumScreen()),
        _route(
            '/extension', 'Rozszerzenie – TruthLens', const ExtensionScreen()),
      ],
    ),
  ],
);
