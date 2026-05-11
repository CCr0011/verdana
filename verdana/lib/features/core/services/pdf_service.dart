import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../orders/Domain/order_model.dart';

class PdfService {
  static Future<void> generarPdf({
    required String cliente,
    required List<PedidoItem> items,
    required double total,
    required String nombreArchivo,
  }) async {
    try {
      final pdf = pw.Document();
      final logoBytes = await rootBundle.load('assets/logo_principal.jpeg');
      final logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());

      pdf.addPage(
        pw.MultiPage(
          pageTheme: pw.PageTheme(
            margin: const pw.EdgeInsets.fromLTRB(32, 32, 32, 50),
          ),
          footer: (context) => pw.Container(
            alignment: pw.Alignment.bottomCenter,
            padding: const pw.EdgeInsets.only(top: 20),
            child: pw.Text(
              'Verdana',
              style: pw.TextStyle(
                fontSize: 10,
                color: PdfColors.grey500,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          build: (context) => [
            pw.Center(
              child: pw.Container(
                height: 80,
                child: pw.Image(logoImage, fit: pw.BoxFit.contain),
              ),
            ),

            pw.SizedBox(height: 20),

            pw.Text('Cliente: $cliente'),

            pw.SizedBox(height: 20),

            // 🔥 TABLA
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              columnWidths: const {
                0: pw.FlexColumnWidth(3),
                1: pw.FlexColumnWidth(1.2),
                2: pw.FlexColumnWidth(1),
                3: pw.FlexColumnWidth(1.8),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.green700),
                  children: [
                    _header('Producto'),
                    _header('Cantidad'),
                    _header('Unidad'),
                    _header('Total'),
                  ],
                ),

                ...items.map(
                  (item) => pw.TableRow(
                    children: [
                      _cell(item.nombreProducto),
                      _cell('${item.cantidad}', align: pw.TextAlign.center),
                      _cell(item.unidad, align: pw.TextAlign.center),
                      _cell(
                        '\$ ${item.total.toStringAsFixed(0)}',
                        align: pw.TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 20),

            // 🔥 TOTAL DESTACADO
            pw.Container(
              alignment: pw.Alignment.centerRight,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColors.green100,
                borderRadius: pw.BorderRadius.circular(5),
              ),
              child: pw.Text(
                'TOTAL: \$ ${total.toStringAsFixed(0)}',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.green900,
                ),
              ),
            ),
          ],
        ),
      );

      final bytes = await pdf.save();

      // 🔥 AQUÍ ESTÁ LA CLAVE → COMPARTE DIRECTO (NO IMPRIME)
      await Printing.sharePdf(bytes: bytes, filename: '$nombreArchivo.pdf');

      print("✅ PDF compartido correctamente");
    } catch (e) {
      print("❌ ERROR PDF: $e");
    }
  }

  static pw.Widget _header(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          color: PdfColors.white,
          fontWeight: pw.FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  static pw.Widget _cell(String text, {pw.TextAlign? align}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: align ?? pw.TextAlign.left,
        style: const pw.TextStyle(fontSize: 11),
      ),
    );
  }
}
