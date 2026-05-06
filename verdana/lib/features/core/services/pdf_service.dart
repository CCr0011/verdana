import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../orders/Domain/order_model.dart';

class PdfService {
  static Future<void> generarPdf({
    required String cliente,
    required List<PedidoItem> items,
    required double total,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Cotización', style: pw.TextStyle(fontSize: 20)),
            pw.Text('Cliente: $cliente'),
            pw.SizedBox(height: 10),

            ...items.map(
              (item) => pw.Text(
                '${item.nombreProducto} - ${item.cantidad} ${item.unidad} = ${item.total}',
              ),
            ),

            pw.Divider(),
            pw.Text('Total: $total'),
          ],
        ),
      ),
    );

    final pdfBytes = await pdf.save();
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'cotizacion_$cliente.pdf',
    );
  }
}
