import 'package:universal_html/html.dart' as html;

void keepInternalLinksInApp() {
  html.document.addEventListener('click', (event) {
    final target = event.target;
    if (target is! html.Element) return;

    if (target.closest('a[href^="/"]') != null) event.preventDefault();
  }, true);
}
