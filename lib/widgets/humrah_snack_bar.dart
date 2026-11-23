import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class HumrahSnackBar extends SnackBar {
  HumrahSnackBar({
    super.key,
    required Widget content,
    required String source,
    super.behavior,
    super.duration = const Duration(seconds: 6),
    super.action,
    super.backgroundColor,
  }) : super(
         showCloseIcon: true,
         content: _SnackBarContent(content: content, source: source),
       );
}

class _SnackBarContent extends StatelessWidget {
  const _SnackBarContent({required this.content, required this.source});

  final Widget content;
  final String source;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      content,
      // Debug build mein screen aur code line dikhao taa ke issue trace ho sake.
      if (kDebugMode) ...[
        const SizedBox(height: 6),
        Text(
          'Source: $source',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    ],
  );
}
