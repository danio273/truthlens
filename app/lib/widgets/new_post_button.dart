import 'package:flutter/material.dart';

import '../utils/show_message.dart';

class NewPostButton extends StatelessWidget {
  final bool floating;

  const NewPostButton({super.key, this.floating = false});

  @override
  Widget build(BuildContext context) {
    const icon = Icon(Icons.add);
    const label = Text('Nowy post');

    void onPressed() => showMessage(
          context,
          'Forum to prototyp. Dodawanie wpisów nie jest jeszcze dostępne.',
        );

    return floating
        ? FloatingActionButton.extended(
            icon: icon,
            label: label,
            onPressed: onPressed,
          )
        : FilledButton.icon(icon: icon, label: label, onPressed: onPressed);
  }
}
