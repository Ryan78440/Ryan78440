import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class PdfViewerPage extends StatelessWidget {
  final Uint8List pdfData;
  final VoidCallback onFinalize;

  const PdfViewerPage({super.key, required this.pdfData, required this.onFinalize});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aperçu du Contrat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => Printing.layoutPdf(onLayout: (_) => pdfData),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => Printing.sharePdf(bytes: pdfData, filename: 'contrat_de_licence.pdf'),
          ),
        ],
      ),
      body: PdfPreview(
        build: (format) => pdfData,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onFinalize,
        label: const Text('Finaliser l\'achat'),
        icon: const Icon(Icons.check),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
