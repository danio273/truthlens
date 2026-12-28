import 'package:flutter/material.dart';

import 'dart:convert';
import 'dart:ui_web' as ui;

import 'package:universal_html/html.dart' as html;

class HtmlEmbed extends StatefulWidget {
  final String html;
  final double width;
  final double height;
  final bool autoHeight;
  final bool ignorePointer;

  const HtmlEmbed({
    super.key,
    required this.html,
    required this.width,
    this.height = 80,
    this.autoHeight = false,
    this.ignorePointer = false,
  });

  @override
  HtmlEmbedState createState() => HtmlEmbedState();
}

class HtmlEmbedState extends State<HtmlEmbed> {
  late String viewId;
  late double _height;
  html.IFrameElement? _iframe;

  late final void Function(html.Event) _listener;

  @override
  void initState() {
    super.initState();

    _height = widget.height;
    viewId = "iframe_${UniqueKey()}";

    if (widget.autoHeight) {
      _listener = (html.Event event) {
        if (event is html.MessageEvent) {
          final msgData = event.data;
          if (msgData is String) {
            try {
              final data = jsonDecode(msgData);
              if (data["iframeId"] == viewId) {
                final newHeight = (data["height"] as num).toDouble() + 20;

                if (mounted && newHeight != _height) {
                  setState(() => _height = newHeight);
                }

                if (_iframe != null) {
                  _iframe!.style.height = "${newHeight}px";
                }
              }
            } catch (_) {}
          }
        }
      };

      html.window.addEventListener('message', _listener);
    }

    ui.platformViewRegistry.registerViewFactory(
      viewId,
      (int _) {
        _iframe = html.IFrameElement()
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '${_height}px'
          ..srcdoc =
              widget.autoHeight ? _wrapHtmlWithAuto(widget.html) : widget.html;

        if (widget.ignorePointer) {
          _iframe!.style.pointerEvents = 'none';
        } else {
          _iframe!.style.pointerEvents = 'auto';
        }

        return _iframe!;
      },
    );
  }

  @override
  void dispose() {
    if (widget.autoHeight) {
      html.window.removeEventListener('message', _listener);
    }
    super.dispose();
  }

  String _wrapHtmlWithAuto(String innerHtml) {
    return """
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body { margin: 0; }
  </style>
</head>
<body>
  $innerHtml

  <script>
    const iframeId = "$viewId";
    function sendHeight() {
      const h = document.body.scrollHeight;
      parent.postMessage(JSON.stringify({ iframeId: iframeId, height: h }), "*");
    }

    new ResizeObserver(sendHeight).observe(document.body);
    window.onload = sendHeight;
    setInterval(sendHeight, 200);
  </script>

</body>
</html>
""";
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: _height,
      child: HtmlElementView(
        viewType: viewId,
        key: ValueKey(viewId),
      ),
    );
  }
}

class TwitterEmbed extends StatelessWidget {
  final String url;

  const TwitterEmbed({
    super.key,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = cs.brightness.name;

    return HtmlEmbed(
      key: ValueKey('$url $theme'),
      html: """
<!DOCTYPE html>
<html>
  <head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
      html { overflow: hidden; }
      blockquote.twitter-tweet {
        margin: 10px 0;
        padding: 20px;
        border-radius: 12px;
        background: ${_css(cs.surfaceContainerLow)};
        font: 14px Roboto, system-ui, sans-serif;
      }
      blockquote.twitter-tweet a { color: ${_css(cs.primary)}; }
    </style>
  </head>
  <body>
    <blockquote class="twitter-tweet" data-lang="pl" data-dnt="true" data-theme="$theme">
      <a href="$url">Wczytywanie wpisu z platformy X…</a>
    </blockquote>
    <script async src="https://platform.twitter.com/widgets.js"></script>
  </body>
</html>
""",
      width: 500,
      autoHeight: true,
      ignorePointer: true,
    );
  }

  static String _css(Color color) {
    final rgb = color.toARGB32() & 0xffffff;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }
}
