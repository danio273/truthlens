import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../models/check.dart';
import '../theme.dart';

class StatusIcon extends StatelessWidget {
  final CheckStatus status;

  const StatusIcon(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = statusColors(context, status);

    final (icon, label) = switch (status) {
      CheckStatus.verified => (Icons.check, 'Bez zastrzeżeń'),
      CheckStatus.questionable => (Icons.priority_high, 'Wątpliwe'),
      CheckStatus.falseInfo => (Icons.close, 'Poważne zastrzeżenia'),
      CheckStatus.empty => (Icons.question_mark, 'Bez oceny'),
    };

    return Skeleton.replace(
      replacement: const CircleAvatar(radius: 20),
      child: Tooltip(
        message: label,
        child: CircleAvatar(
          radius: 20,
          backgroundColor: colors.container,
          child: CircleAvatar(
            radius: 10,
            backgroundColor: colors.accent,
            child: Icon(
              icon,
              fontWeight: FontWeight.w900,
              size: 12,
              color: colors.container,
            ),
          ),
        ),
      ),
    );
  }
}
