import 'package:flutter/widgets.dart';

class PageLink extends StatelessWidget {
  final String route;
  final Widget child;

  const PageLink({super.key, required this.route, required this.child});

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(link: true, linkUrl: Uri.parse(route), child: child),
    );
  }
}

class Heading extends StatelessWidget {
  final String text;
  final int level;
  final TextStyle? style;

  const Heading(this.text, {super.key, this.level = 2, this.style});

  @override
  Widget build(BuildContext context) {
    return Semantics(headingLevel: level, child: Text(text, style: style));
  }
}
