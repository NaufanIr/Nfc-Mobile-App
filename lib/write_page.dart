import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';
import 'package:nfc_mobile_app/main.dart';
import 'package:nfc_mobile_app/nfc_service.dart';

class WritePage extends StatefulWidget {
  const WritePage({super.key});

  @override
  State<WritePage> createState() => _WritePageState();
}

class _WritePageState extends State<WritePage> {
  late final TextEditingController _input;

  @override
  void initState() {
    _input = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Input Data")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                maxLines: 50,
                minLines: 1,
                decoration: InputDecoration(
                  labelText: "Input",
                  focusedBorder: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
      persistentFooterButtons: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            onPressed: () => _save(context),
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.indigo,
              fixedSize: .fromWidth(.maxFinite),
            ),
            child: Text("SIMPAN"),
          ),
        ),
      ],
    );
  }

  void _save(BuildContext context) async {
    try {
      if (_input.text.isEmpty) throw Exception("Data tidak boleh kosong.");
      displayInfoDialog(context, message: "Tap kartu untuk simpan data");
      final inputData = NFCService.encode(_input.text);
      await NfcManager.instance.startSession(
        pollingOptions: {.iso14443, .iso15693, .iso18092},
        onDiscovered: (tag) async {
          final ndef = Ndef.from(tag);
          if (ndef == null) throw Exception("Tag is not compatible with NDEF.");
          await ndef.write(
            message: NdefMessage(
              records: [
                NdefRecord(
                  typeNameFormat: .wellKnown,
                  type: Uint8List.fromList([0x54]),
                  identifier: Uint8List.fromList([]),
                  payload: inputData,
                ),
              ],
            ),
          );
          if (!context.mounted) return;
          Navigator.pop(context);
          displayInfoDialog(context, message: "Data berhasil disimpan");
          await Future.delayed(Duration(seconds: 3));
          await NfcManager.instance.stopSession();
        },
      );
    } catch (error) {
      if (!context.mounted) return;
      displayInfoDialog(context, message: "$error");
    }
  }
}
