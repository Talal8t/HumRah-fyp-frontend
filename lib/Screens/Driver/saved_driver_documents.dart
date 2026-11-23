import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:fyp/services/humrah_api.dart';

Future<List<Map<String, dynamic>>> loadDriverDocuments() async {
  final data =
      await HumrahApi.instance.request('GET', '/api/driver/documents') as List;
  return data.cast<Map<String, dynamic>>()..sort(
    (a, b) => (b['documentId'] as int).compareTo(a['documentId'] as int),
  );
}

Future<void> openSavedDriverDocument(
  BuildContext context,
  int documentId,
  String label,
) => Navigator.push<void>(
  context,
  MaterialPageRoute(
    builder: (_) => _SavedDriverDocument(documentId: documentId, label: label),
  ),
);

class _SavedDriverDocument extends StatefulWidget {
  const _SavedDriverDocument({required this.documentId, required this.label});
  final int documentId;
  final String label;

  @override
  State<_SavedDriverDocument> createState() => _SavedDriverDocumentState();
}

class _SavedDriverDocumentState extends State<_SavedDriverDocument> {
  // Private file ko JWT ke saath lo. Image disk par copy nahi hoti.
  late Future<Uint8List> _image = _download();

  Future<Uint8List> _download() =>
      HumrahApi.instance.downloadDriverDocument(widget.documentId);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.label)),
    body: Center(
      child: FutureBuilder<Uint8List>(
        future: _image,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const CircularProgressIndicator();
          }
          if (!snapshot.hasData) {
            return TextButton(
              onPressed: () => setState(() => _image = _download()),
              child: const Text('Unable to load the saved file. Retry'),
            );
          }
          return InteractiveViewer(
            child: Image.memory(
              snapshot.data!,
              errorBuilder: (_, _, _) =>
                  const Text('This file could not be displayed as an image.'),
            ),
          );
        },
      ),
    ),
  );
}
