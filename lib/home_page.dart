import 'package:flutter/material.dart';
import 'package:nfc_mobile_app/read_page.dart';
import 'package:nfc_mobile_app/write_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (AppBar(title: Text("NFC APP"))),
      body: Center(
        child: Column(
          spacing: 24,
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          children: [
            ElevatedButton.icon(
              label: Text("Read"),
              icon: Icon(Icons.document_scanner_outlined),
              onPressed: () => _goToSelectedPage(context),
            ),
            ElevatedButton.icon(
              label: Text("Write"),
              icon: Icon(Icons.edit),
              onPressed: () => _goToSelectedPage(context, isRead: false),
            ),
          ],
        ),
      ),
    );
  }

  void _goToSelectedPage(BuildContext context, {bool isRead = true}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => isRead ? ReadPage() : WritePage()),
    );
  }
}
