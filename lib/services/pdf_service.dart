import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/constants.dart';
import '../core/page_orientation.dart';
import '../core/paper_size.dart';

class PdfService {
  PdfService._();

  /// [templateAssetPath]
  /// [templateName]
  /// [paperSize]
  /// [orientation]
  static Future<File> generateStickerPdf({
    required String templateAssetPath,
    required bool isAsset,
    required String templateName,
    PaperSize paperSize = PaperSize.f4,
    PageOrientation orientation = PageOrientation.portrait,
  }) async {
    // 1. Load PNG template
    final Uint8List imageBytes = await _loadImage(templateAssetPath);

    final pw.MemoryImage stickerImage = pw.MemoryImage(imageBytes);

    // 2. Buat document PDF
    final pdf = pw.Document();

    // 3. Tentukan ukuran kertas
    final PdfPageFormat pageFormat = _getPageFormat(paperSize, orientation);

    // 4. Hitung layout
    final layout = _calculateLayout(pageFormat);

    // 5. Tambahkan halaman
    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: pw.EdgeInsets.zero,
        build: (context) {
          return _buildStickerGrid(image: stickerImage, layout: layout);
        },
      ),
    );

    // 6. Simpan PDF
    return await _savePdf(pdf, templateName);
  }

  static Future<Uint8List> _loadImage(String path) async {
    if (path.startsWith("assets/")) {
      final data = await rootBundle.load(path);
      return data.buffer.asUint8List();
    }

    final file = File(path);

    return await file.readAsBytes();
  }

  /// GET PAGE FORMAT

  static PdfPageFormat _getPageFormat(
    PaperSize paper,
    PageOrientation orientation,
  ) {
    final format = paper.format;

    if (orientation == PageOrientation.landscape) {
      return format.landscape;
    }

    return format;
  }

  /// CALCULATE LAYOUT
  static StickerLayout _calculateLayout(PdfPageFormat pageFormat) {
    final int columns = AppConstants.portraitColumns;
    final int rows = AppConstants.portraitRows;

    const double marginMm = 3;

    final double margin = marginMm * PdfPageFormat.mm;

    const double gapMm = 2;

    final double horizontalGap = gapMm * PdfPageFormat.mm;
    final double verticalGap = gapMm * PdfPageFormat.mm;

    final double printableWidth = pageFormat.width - (margin * 2);

    final double printableHeight = pageFormat.height - (margin * 2);

    double stickerWidth =
        (printableWidth - ((columns - 1) * horizontalGap)) / columns;

    double stickerHeight = stickerWidth * (4 / 7);

    while ((rows * stickerHeight) + ((rows - 1) * verticalGap) >
        printableHeight) {
      stickerWidth -= 0.2;
      stickerHeight = stickerWidth * (4 / 7);
    }

    final double gridWidth =
        (columns * stickerWidth) + ((columns - 1) * horizontalGap);

    final double gridHeight =
        (rows * stickerHeight) + ((rows - 1) * verticalGap);

    final double marginLeft = (pageFormat.width - gridWidth) / 2;

    final double marginTop = (pageFormat.height - gridHeight) / 2;

    return StickerLayout(
      pageFormat: pageFormat,

      columns: columns,
      rows: rows,

      stickerWidth: stickerWidth,
      stickerHeight: stickerHeight,

      horizontalGap: horizontalGap,
      verticalGap: verticalGap,

      marginLeft: marginLeft,
      marginRight: marginLeft,

      marginTop: marginTop,
      marginBottom: marginTop,

      gridWidth: gridWidth,
      gridHeight: gridHeight,
    );
  }

  /// BUILD GRID

  static pw.Widget _buildStickerGrid({
    required pw.MemoryImage image,
    required StickerLayout layout,
  }) {
    final List<pw.Widget> children = [];

    children.add(_buildCropMarks(layout: layout));
    for (int row = 0; row < layout.rows; row++) {
      for (int col = 0; col < layout.columns; col++) {
        final double left =
            layout.marginLeft +
            (col * (layout.stickerWidth + layout.horizontalGap));

        final double top =
            layout.marginTop +
            (row * (layout.stickerHeight + layout.verticalGap));

        children.add(
          pw.Positioned(
            left: left,
            top: top,
            child: pw.SizedBox(
              width: layout.stickerWidth,
              height: layout.stickerHeight,
              child: pw.Image(image, fit: pw.BoxFit.fill),
            ),
          ),
        );
      }
    }

    return pw.Stack(children: children);
  }

  /// DRAW SINGLE STICKER

  static pw.Widget _drawSticker({
    required pw.MemoryImage image,
    required double width,
    required double height,
  }) {
    return pw.SizedBox(
      width: width,
      height: height,
      child: pw.Image(image, fit: pw.BoxFit.fill),
    );
  }

  /// BUILD CROP MARKS
  static pw.Widget _buildCropMarks({required StickerLayout layout}) {
    const double lineLength = 8;
    const double lineWidth = 0.5;

    final List<pw.Widget> marks = [];

    for (int row = 0; row <= layout.rows; row++) {
      final double y =
          layout.marginTop +
          row * (layout.stickerHeight + layout.verticalGap) -
          layout.verticalGap / 2;
      for (int col = 0; col <= layout.columns; col++) {
        final double x =
            layout.marginLeft +
            col * (layout.stickerWidth + layout.horizontalGap) -
            layout.horizontalGap / 2;

        marks.add(
          pw.Positioned(
            left: x - lineLength / 2,
            top: y,
            child: pw.Container(
              width: lineLength,
              height: lineWidth,
              color: PdfColors.grey700,
            ),
          ),
        );

        marks.add(
          pw.Positioned(
            left: x,
            top: y - lineLength / 2,
            child: pw.Container(
              width: lineWidth,
              height: lineLength,
              color: PdfColors.grey700,
            ),
          ),
        );
      }
    }

    return pw.Stack(children: marks);
  }

  /// SAVE PDF
  static Future<File> _savePdf(pw.Document pdf, String templateName) async {
    final Directory directory = await getApplicationDocumentsDirectory();

    final now = DateTime.now();

    final String date =
        '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';

    final String time =
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';

    final String safeName = templateName.replaceAll(
      RegExp(r'[^A-Za-z0-9_-]'),
      '_',
    );

    final String fileName = '${safeName}_$date\_$time.pdf';

    final File file = File('${directory.path}/$fileName');

    await file.writeAsBytes(await pdf.save(), flush: true);

    return file;
  }
}

class StickerLayout {
  final PdfPageFormat pageFormat;
  final int columns;
  final int rows;

  final double stickerWidth;
  final double stickerHeight;

  final double horizontalGap;
  final double verticalGap;

  final double marginLeft;
  final double marginRight;
  final double marginTop;
  final double marginBottom;

  final double gridWidth;
  final double gridHeight;

  const StickerLayout({
    required this.pageFormat,

    required this.columns,
    required this.rows,

    required this.stickerWidth,
    required this.stickerHeight,

    required this.horizontalGap,
    required this.verticalGap,

    required this.marginLeft,
    required this.marginRight,

    required this.marginTop,
    required this.marginBottom,

    required this.gridWidth,
    required this.gridHeight,
  });

  int get totalSticker => rows * columns;
}
