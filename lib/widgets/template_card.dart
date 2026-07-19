import 'dart:io';

import 'package:flutter/material.dart';
import '../models/template_model.dart';

class TemplateCard extends StatelessWidget {
  final TemplateModel template;
  final bool isGenerating;
  final VoidCallback onDownload;
  final VoidCallback? onDelete;
  final VoidCallback? onRename;

  const TemplateCard({
    super.key,
    required this.template,
    required this.isGenerating,
    required this.onDownload,
    this.onDelete,
    this.onRename,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: template.assetPath.startsWith('assets/')
                  ? Image.asset(
                      template.assetPath,
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(template.assetPath),
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Text(
                    template.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                if (onRename != null)
                  IconButton(
                    tooltip: "Rename",
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: onRename,
                  ),

                if (onDelete != null)
                  IconButton(
                    tooltip: "Hapus",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
              ],
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: isGenerating ? null : onDownload,
                icon: isGenerating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.download),

                label: Text(isGenerating ? "Membuat PDF..." : "Download PDF"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
