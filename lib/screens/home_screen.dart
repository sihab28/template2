import 'dart:io';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import 'package:template2/core/paper_size.dart';

import '../models/template_model.dart';
import '../services/pdf_service.dart';
import '../services/template_storage_service.dart';
import '../widgets/template_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _generatingId;

  List<TemplateModel> _templates = [];

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    final customTemplates = await TemplateStorageService.loadCustomTemplates();

    setState(() {
      _templates = [...TemplateCatalog.templates, ...customTemplates];
    });
  }

  Future<void> _addTemplate() async {
    final template = await TemplateStorageService.pickAndSaveTemplate();

    if (template != null) {
      await _loadTemplates();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Template berhasil ditambahkan")),
      );
    }
  }

  Future<void> _renameTemplate(TemplateModel template) async {
    final controller = TextEditingController(text: template.name);

    final String? newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Rename Template"),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Masukkan nama template",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, controller.text.trim());
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );

    if (newName == null || newName.isEmpty) {
      return;
    }

    await TemplateStorageService.renameTemplate(template.assetPath, newName);

    await _loadTemplates();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Nama template berhasil diubah")),
    );
  }

  Future<void> _deleteTemplate(TemplateModel template) async {
    await TemplateStorageService.deleteTemplate(template);

    await _loadTemplates();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Template berhasil dihapus")));
  }

  Future<void> _generatePdf(TemplateModel template) async {
    setState(() {
      _generatingId = template.id;
    });

    try {
      final File pdf = await PdfService.generateStickerPdf(
        templateAssetPath: template.assetPath,
        templateName: template.name,
        paperSize: PaperSize.f4,
        isAsset: template.isAsset,
      );

      if (!mounted) return;

      await Printing.layoutPdf(
        onLayout: (_) async => pdf.readAsBytes(),
        name: "${template.name}.pdf",
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Gagal membuat PDF\n$e"),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _generatingId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: const Column(
          children: [
            Text(
              "Sticker Printer",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 2),
            Text("Template Siap Cetak", style: TextStyle(fontSize: 12)),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTemplate,
        icon: const Icon(Icons.add_photo_alternate),
        label: const Text("Tambah"),
      ),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Cara Menggunakan",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  "1. Pilih template bawaan atau tambahkan sendiri.\n"
                  "2. Tekan Download PDF.\n"
                  "3. Langsung cetak.",
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 90),
              itemCount: _templates.length,
              itemBuilder: (context, index) {
                final template = _templates[index];

                return TemplateCard(
                  template: template,
                  isGenerating: _generatingId == template.id,
                  onDownload: () => _generatePdf(template),
                  onDelete: template.id.startsWith("custom_")
                      ? () => _deleteTemplate(template)
                      : null,
                  onRename: template.id.startsWith("custom_")
                      ? () => _renameTemplate(template)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
