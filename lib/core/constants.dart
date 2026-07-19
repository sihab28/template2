import 'package:pdf/pdf.dart';

class AppConstants {
  AppConstants._();

  static const double stickerWidthCm = 6.87;
  static const double stickerHeightCm = 3.92;
  static const double gapCm = 0.1;
  static const double minimumMarginCm = 0.5;
  static const int portraitColumns = 3;
  static const int portraitRows = 7;

  static double get stickerWidth => stickerWidthCm * PdfPageFormat.cm;

  static double get stickerHeight => stickerHeightCm * PdfPageFormat.cm;

  static double get gap => gapCm * PdfPageFormat.cm;

  static double get minimumMargin => minimumMarginCm * PdfPageFormat.cm;
  static const double safeMarginCm = 0.0;

  static double get safeMargin => safeMarginCm * PdfPageFormat.cm;
  static const int landscapeColumns = 4;
  static const int landscapeRows = 5;
}
