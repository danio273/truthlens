import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../models/check.dart' show Check;
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/checks_widget.dart';
import '../widgets/page_layout.dart';
import '../widgets/page_semantics.dart';

enum Status { empty, loading, success, error }

class CheckScreen extends StatefulWidget {
  const CheckScreen({super.key});

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  final textEditingController = TextEditingController();

  List<Check>? checks;
  String? error;
  Status status = Status.empty;

  int _request = 0;
  String _checkedText = '';

  @override
  void dispose() {
    textEditingController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    setState(() {
      error = message;
      status = Status.error;
    });
  }

  void _checkText() async {
    final text = textEditingController.text.trim();

    if (text.isEmpty) {
      return;
    }

    _reset();
    _checkedText = text;
    setState(() => status = Status.loading);

    final request = _request;
    final Map<String, dynamic> result;

    try {
      result = await factCheck(text);
    } on FactCheckException catch (e) {
      if (mounted && request == _request) _showError(e.message);
      return;
    }

    if (!mounted || request != _request) return;

    if (!result["processable"]) {
      _showError(result["reason"]);
      return;
    }

    setState(() {
      checks = Check.listFromJson(result["factors"]);
      status = Status.success;
    });
  }

  void _reset() {
    setState(() {
      _request++;
      checks = null;
      error = null;
      status = Status.empty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ToolPage(
      title: 'Sprawdź tekst',
      lead:
          'Wklej dowolny tekst i zobacz, jak wiarygodny jest jego przekaz w czterech kategoriach.',
      child: TwoColumns(first: _input(), second: _results()),
    );
  }

  Widget _input() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: textEditingController,
          decoration: InputDecoration(
            hintText: 'Wklej artykuł, wpis lub wiadomość',
            error: error == null ? null : const SizedBox.shrink(),
          ),
          minLines: 9,
          maxLines: 18,
          onChanged: (value) {
            if (error != null && value.trim() != _checkedText) _reset();
          },
        ),
        const SizedBox(height: 8),
        Text(
          'W statystykach zapisujemy tylko dzienne liczniki pełnych analiz, bez treści tekstów.',
          style: theme.textTheme.bodySmall,
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        ValueListenableBuilder(
          valueListenable: textEditingController,
          builder: (context, value, _) {
            final loading = status == Status.loading;
            final hasText = value.text.trim().isNotEmpty;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.send),
                  label: Text(loading ? 'Analizuję…' : 'Sprawdź'),
                  onPressed: hasText && !loading ? _checkText : null,
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.clear),
                  label: const Text('Wyczyść'),
                  onPressed: value.text.isNotEmpty || status != Status.empty
                      ? () {
                          textEditingController.clear();
                          _reset();
                        }
                      : null,
                ),
                if (MediaQuery.sizeOf(context).width >= mobileBreakpoint)
                  PageLink(
                    route: '/extension',
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(64, 48),
                      ),
                      icon: const Icon(Icons.extension_outlined),
                      label: const Text('Pobierz rozszerzenie'),
                      onPressed: () => context.go('/extension'),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _results() {
    return Skeletonizer(
      enabled: status == Status.loading,
      child: ChecksWidget(
        key: ValueKey(_request),
        checks: checks,
      ),
    );
  }
}
