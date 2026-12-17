import 'package:flutter/material.dart';

void showAppSnack(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  bool aboveDock = false,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final safeBottom = MediaQuery.paddingOf(context).bottom;
  final margin = aboveDock
      ? EdgeInsets.fromLTRB(16, 0, 16, safeBottom + 104)
      : const EdgeInsets.fromLTRB(16, 0, 16, 16);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      action: action,
      margin: margin,
      duration: const Duration(seconds: 4),
    ),
  );
}
