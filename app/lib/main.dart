import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'utils/internal_links.dart';

void main() {
  usePathUrlStrategy();
  keepInternalLinksInApp();

  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();

  runApp(const MyApp());
}
