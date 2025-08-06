import 'package:flutter/material.dart';

Future<void> showAppDialog({
  required BuildContext context,
  required String title,
  required String message,
  String buttonText = "OK",
}) {
  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(buttonText),
        ),
      ],
    ),
  );
}
