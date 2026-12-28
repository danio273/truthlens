import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/open_url.dart';
import '../widgets/page_layout.dart';
import '../widgets/page_semantics.dart';
import '../widgets/step_item.dart';

const _extensionUrl =
    "https://github.com/danio273/truthlens/releases/latest/download/truthlens-extension.zip";

const _howItWorks = [
  (
    icon: Icons.bolt_outlined,
    text:
        'Lokalne AI automatycznie wykrywa i podświetla manipulacje na przeglądanej stronie w czasie rzeczywistym.',
  ),
  (
    icon: Icons.ads_click,
    text:
        'Zaznacz tekst na dowolnej stronie internetowej i kliknij ikonę rozszerzenia.',
  ),
  (
    icon: Icons.cloud_outlined,
    text:
        'Zobacz pełną analizę z chmury: wiarygodność źródła, logika, presja emocjonalna oraz struktura manipulacyjna.',
  ),
  (
    icon: Icons.school_outlined,
    text: 'Ucz się na fiszkach lub dziel się analizami w społeczności.',
  ),
];

const List<({String text, String? copyText})> _installSteps = [
  (text: 'Pobierz plik .zip na swój komputer.', copyText: null),
  (text: 'Rozpakuj plik .zip w wybranej lokalizacji.', copyText: null),
  (
    text:
        'Otwórz Chrome, kliknij trzy kropki > Rozszerzenia > Zarządzaj rozszerzeniami. Możesz też wkleić w pasku adresu:',
    copyText: 'chrome://extensions/',
  ),
  (
    text: 'Włącz tryb deweloperski (Developer mode) w prawym górnym rogu.',
    copyText: null,
  ),
  (
    text:
        'Kliknij "Load unpacked" i wskaż folder rozszerzenia, który rozpakowałeś z .zip.',
    copyText: null,
  ),
  (
    text: 'Rozszerzenie powinno pojawić się w pasku narzędzi przeglądarki.',
    copyText: null,
  ),
];

const List<({String text, String? copyText})> _localAiSteps = [
  (
    text: 'Otwórz Chrome i przejdź do flag konfiguracji:',
    copyText: 'chrome://flags',
  ),
  (
    text: 'Wyszukaj "Prompt API for Gemini Nano" i ustaw na Enabled.',
    copyText: null,
  ),
  (
    text:
        'Wyszukaj "Enables optimization guide on device" i ustaw na Enabled BypassPrefRequirement.',
    copyText: null,
  ),
  (text: 'Uruchom ponownie przeglądarkę Chrome.', copyText: null),
];

class ExtensionScreen extends StatelessWidget {
  const ExtensionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isMobile = MediaQuery.sizeOf(context).width < mobileBreakpoint;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: cs.primaryContainer,
            child: ContentWidth(
              vertical: isMobile ? 32 : 64,
              child: TwoColumns(
                gap: isMobile ? 32 : 56,
                alignment: CrossAxisAlignment.center,
                first: _intro(theme, isMobile),
                second: _features(theme),
              ),
            ),
          ),
          ContentWidth(
            vertical: isMobile ? 48 : 80,
            child: TwoColumns(
              gap: isMobile ? 48 : 40,
              first: _guide(
                theme,
                title: 'Instalacja z pliku ZIP',
                lead:
                    'Rozszerzenie działa w Chrome i innych przeglądarkach opartych na Chromium.',
                steps: _installSteps,
              ),
              second: _guide(
                theme,
                title: 'Konfiguracja lokalnego AI',
                lead:
                    'Aby wykrywać manipulacje na urządzeniu, włącz obsługę Gemini Nano w Chrome.',
                steps: _localAiSteps,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _intro(ThemeData theme, bool isMobile) {
    final color = theme.colorScheme.onPrimaryContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Heading(
          'Rozszerzenie TruthLens',
          level: 1,
          style: (isMobile
                  ? theme.textTheme.displaySmall
                  : theme.textTheme.displayMedium)
              ?.copyWith(color: color),
        ),
        const SizedBox(height: 16),
        Text(
          'Analizuj teksty bezpośrednio w przeglądarce za pomocą lokalnego modelu AI oraz chmury',
          style: theme.textTheme.titleLarge?.copyWith(color: color),
        ),
        const SizedBox(height: 32),
        FilledButton.icon(
          icon: const Icon(Icons.download),
          label: const Text('Pobierz rozszerzenie (ZIP)'),
          onPressed: () => openUrl(_extensionUrl),
        ),
      ],
    );
  }

  Widget _features(ThemeData theme) {
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Heading('Jak to działa', style: theme.textTheme.headlineSmall),
          for (final item in _howItWorks)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(item.icon, color: cs.primary),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(item.text, style: theme.textTheme.bodyLarge),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _guide(
    ThemeData theme, {
    required String title,
    required String lead,
    required List<({String text, String? copyText})> steps,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Heading(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          lead,
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        StepGroup(steps: steps),
      ],
    );
  }
}
