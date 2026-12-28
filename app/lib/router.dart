import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'widgets/root_scaffold.dart';

import 'screens/home_screen.dart' show HomeScreen;
import 'screens/check_screen.dart' show CheckScreen;
import 'screens/educate_screen.dart' show EducateScreen;
import 'screens/forum_screen.dart' show ForumScreen;
import 'screens/extension_screen.dart' show ExtensionScreen;

GoRoute _route(String path, Widget screen) => GoRoute(
      path: path,
      pageBuilder: (context, state) => NoTransitionPage(child: screen),
    );

final GoRouter router = GoRouter(
  routes: [
    ShellRoute(
      pageBuilder: (context, state, child) => NoTransitionPage(
        child: RootScaffold(location: state.uri.path, child: child),
      ),
      routes: [
        _route('/', const HomeScreen()),
        _route('/check', const CheckScreen()),
        _route('/educate', const EducateScreen()),
        _route('/forum', const ForumScreen()),
        _route('/extension', const ExtensionScreen()),
      ],
    ),
  ],
);
