import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';
import 'package:nfc_mobile_app/main.dart';
import 'package:nfc_mobile_app/nfc_service.dart';

class ReadPage extends StatefulWidget {
  const ReadPage({super.key});

  @override
  State<ReadPage> createState() => _ReadPageState();
}

class _ReadPageState extends State<ReadPage> {
  String? cardData;

  @override
  void initState() {
    super.initState();
    _readCard(context);
  }

  @override
  void dispose() {
    NfcManager.instance.stopSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Scann Kartu")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            cardData ?? "Tap Kartu NFC",
            style: TextStyle(height: 2.0),
          ),
        ),
      ),
    );
  }

  void _readCard(BuildContext context) async {
    await NfcManager.instance.startSession(
      pollingOptions: {.iso14443, .iso15693, .iso18092},
      onDiscovered: (tag) {
        try {
          final ndef = Ndef.from(tag);
          if (ndef == null || ndef.cachedMessage == null) {
            throw Exception("This tag is not compatible with NDEF.");
          }
          final ndefRecords = ndef.cachedMessage!.records;
          if (ndefRecords.isEmpty) throw Exception("Tag is empty");
          final snapshot = ndefRecords.first.payload;
          cardData = NFCService.decode(snapshot);
          setState(() {});
        } catch (error) {
          log("$error");
          if (!context.mounted) return;
          displayInfoDialog(
            context,
            message: "$error".replaceAll("Exception: ", ""),
            title: "⚠️ WARNING",
          );
        }
      },
    );
  }
}
