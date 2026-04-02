import 'package:flutter/material.dart';

/// A compact, pill-shaped add button designed to sit in an AppBar's actions.
///
/// Keeps the UI consistent across pages ("+ Ekle" pattern).
class AppBarAddButton extends StatelessWidget {
  const AppBarAddButton({super.key, required this.onPressed, this.label = 'Ekle', this.icon = Icons.add});
  final VoidCallback? onPressed;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: cs.primaryContainer,
          foregroundColor: cs.onPrimaryContainer,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          visualDensity: VisualDensity.compact,
        ),
        icon: Icon(icon, size: 18, color: cs.onPrimaryContainer),
        label: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: cs.onPrimaryContainer)),
      ),
    );
  }
}
