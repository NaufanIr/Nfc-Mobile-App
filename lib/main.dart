import 'package:flutter/material.dart';
import 'package:nfc_mobile_app/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Flutter Demo', home: const HomePage());
  }
}

void displayInfoDialog(
  BuildContext context, {
  required String message,
  String? title,
}) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title ?? "Info"),
      insetPadding: const EdgeInsets.all(24),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: SizedBox(
        width: double.maxFinite,
        child: Text(
          message,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.black87, height: 1.5),
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Kembali'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}
