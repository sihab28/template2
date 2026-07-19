import 'dart:io';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/template_model.dart';

class PreviewScreen extends StatelessWidget {
  final TemplateModel template;
  final File? pdfFile;

  const PreviewScreen({
    super.key,
    required this.template,
    this.pdfFile,
  });

  Future<void> _openPdf() async {
    if (pdfFile == null) return;

    await Printing.layoutPdf(
      onLayout: (_) async => pdfFile!.readAsBytes(),
      name: pdfFile!.path.split('/').last,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPdf = pdfFile != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(template.name),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Card(
                  elevation: 3,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 5,
                    child: Center(
                      child: Image.asset(
                        template.assetPath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: hasPdf ? _openPdf : null,
                  icon: const Icon(Icons.picture_as_pdf),
                  label: Text(
                    hasPdf
                        ? 'Buka PDF'
                        : 'PDF Belum Dibuat',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}