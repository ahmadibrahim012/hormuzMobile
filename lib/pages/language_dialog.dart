import 'package:flutter/material.dart';

Future<String?> showLanguageDialog(BuildContext context) async {
  return showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 20,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Choose Language",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "You want to use the app in",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 20,
              children: [
                _languageItem(
                  context,
                  "assets/images/english.png",
                  "English",
                  "en",
                ),
                _languageItem(
                  context,
                  "assets/images/arabic.png",
                  "العربية",
                  "ar",
                ),
                _languageItem(
                  context,
                  "assets/images/french.png",
                  "Français",
                  "fr",
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

Widget _languageItem(
  BuildContext context,
  String iconPath,
  String label,
  String langCode,
) {
  return GestureDetector(
    onTap: () => Navigator.of(context).pop(langCode),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            iconPath,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}
