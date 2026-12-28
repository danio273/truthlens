import 'package:flutter/material.dart';

import '../theme.dart';

class ToggleSelector extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const ToggleSelector({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < mobileBreakpoint;

    return SegmentedButton<int>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      emptySelectionAllowed: true,
      style: SegmentedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 2 : 6),
        textStyle: isMobile ? Theme.of(context).textTheme.labelMedium : null,
      ),
      segments: [
        for (final (i, label) in options.indexed)
          ButtonSegment(
            value: i,
            label: Text(label, textAlign: TextAlign.center),
          ),
      ],
      selected: {if (selectedIndex >= 0) selectedIndex},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) onChanged(selection.first);
      },
    );
  }
}
