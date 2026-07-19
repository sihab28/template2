import 'package:pdf/pdf.dart';

enum PaperSize { f4 }

extension PaperSizeExtension on PaperSize {
  PdfPageFormat get format {
    switch (this) {
      case PaperSize.f4:
        return PdfPageFormat(210 * PdfPageFormat.mm, 330 * PdfPageFormat.mm);
    }
  }

  String get title {
    switch (this) {
      case PaperSize.f4:
        return "F4";
    }
  }
}
