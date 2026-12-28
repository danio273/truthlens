import 'dart:math';

import 'package:flutter/material.dart';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: min(420, MediaQuery.sizeOf(context).width - 32),
        content: Text(text),
      ),
    );
}
