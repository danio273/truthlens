import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:universal_html/html.dart' as html;

const _embedOrigin = 'https://platform.twitter.com';
const _loadTimeout = Duration(seconds: 20);
const double _placeholderHeight = 320;

enum _EmbedStatus { loading, ready, failed }

class PostEmbed extends StatefulWidget {
  final String postId;

  const PostEmbed({super.key, required this.postId});

  @override
  State<PostEmbed> createState() => _PostEmbedState();
}

class _PostEmbedState extends State<PostEmbed> {
  static int _created = 0;

  late final StreamSubscription<html.MessageEvent> _messages;
  Timer? _timeout;

  String _embedId = '';
  Brightness? _brightness;
  _EmbedStatus _status = _EmbedStatus.loading;
  double _height = _placeholderHeight;

  @override
  void initState() {
    super.initState();
    _messages = html.window.onMessage.listen(_onMessage);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final brightness = Theme.of(context).brightness;
    if (brightness == _brightness) return;

    _brightness = brightness;
    _load();
  }

  @override
  void didUpdateWidget(PostEmbed oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId) _load();
  }

  @override
  void dispose() {
    _messages.cancel();
    _timeout?.cancel();
    super.dispose();
  }

  void _load() {
    _embedId = 'post-${_created++}';
    _status = _EmbedStatus.loading;
    _height = _placeholderHeight;

    _timeout?.cancel();
    _timeout = Timer(_loadTimeout, _fail);
  }

  void _fail() {
    _timeout?.cancel();
    setState(() {
      _status = _EmbedStatus.failed;
      _height = _placeholderHeight;
    });
  }

  void _onMessage(html.MessageEvent event) {
    if (event.origin != _embedOrigin) return;

    if (event.data
        case {
          'twttr.embed': {
            'id': final id,
            'method': final method,
            'params': final params
          },
        } when id == _embedId) {
      switch ((method, params)) {
        case ('twttr.private.results', _):
          _timeout?.cancel();
          setState(() => _status = _EmbedStatus.ready);
        case ('twttr.private.no_results', _):
          _fail();
        case ('twttr.private.resize', [{'height': final num height}, ...])
            when height > 0:
          _timeout?.cancel();
          setState(() {
            _status = _EmbedStatus.ready;
            _height = height.toDouble();
          });
      }
    }
  }

  void _setUpFrame(Object element) {
    final query = Uri(queryParameters: {
      'id': widget.postId,
      'embedId': _embedId,
      'theme': _brightness!.name,
      'lang': 'pl',
      'dnt': 'true',
    }).query;

    (element as html.IFrameElement)
      ..title = 'Wpis z platformy X'
      ..setAttribute('scrolling', 'no')
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.pointerEvents = 'none'
      ..src = '$_embedOrigin/embed/Tweet.html?$query';
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 550),
      child: SizedBox(
        width: double.infinity,
        height: _height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_status != _EmbedStatus.failed)
              HtmlElementView.fromTagName(
                key: ValueKey(_embedId),
                tagName: 'iframe',
                onElementCreated: _setUpFrame,
              ),
            if (_status == _EmbedStatus.loading) const _LoadingPost(),
            if (_status == _EmbedStatus.failed)
              _FailedPost(onRetry: () => setState(_load)),
          ],
        ),
      ),
    );
  }
}

class _PostSurface extends StatelessWidget {
  final Widget child;

  const _PostSurface({required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ColoredBox(
      color: cs.surface,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      ),
    );
  }
}

class _LoadingPost extends StatelessWidget {
  const _LoadingPost();

  @override
  Widget build(BuildContext context) {
    return _PostSurface(
      child: Semantics(
        label: 'Wczytywanie wpisu z platformy X',
        child: const ExcludeSemantics(
          child: Skeletonizer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Bone.circle(size: 48),
                    SizedBox(width: 12),
                    Expanded(child: Bone.multiText(lines: 2)),
                  ],
                ),
                SizedBox(height: 24),
                Bone.multiText(lines: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FailedPost extends StatelessWidget {
  final VoidCallback onRetry;

  const _FailedPost({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _PostSurface(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'Nie udało się wczytać wpisu',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: onRetry,
            child: const Text('Spróbuj ponownie'),
          ),
        ],
      ),
    );
  }
}
