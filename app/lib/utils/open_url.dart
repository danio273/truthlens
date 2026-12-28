import 'package:universal_html/html.dart' as html;

const repoUrl = "https://github.com/danio273/truthlens";

void openUrl(String url) {
  final anchor = html.AnchorElement(href: url)
    ..target = '_blank';
  anchor.click();
}
