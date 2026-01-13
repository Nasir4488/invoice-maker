import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../models/invoice_data.dart';
import '../../../utils/invoice_currency_formatter.dart';

class CashReceiptPDFDownloader {
  final BuildContext context;
  final InvoiceData invoiceData;

  CashReceiptPDFDownloader({
    required this.context,
    required this.invoiceData,
  });

  Future<void> downloadPDF() async {
    try {
      _showLoadingDialog();

      final pdf = await _generatePDF();

      await _savePDFToDevice(pdf);

      Navigator.of(context).pop();
      _showSuccessDialog();
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorDialog(e.toString());
    }
  }

  Future<pw.Document> _generatePDF() async {
    final pdf = pw.Document();

    final total = invoiceData.items.fold<double>(
      0.0,
          (sum, item) => sum + (item.quantity * item.rate),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) => [
          _buildHeader(),
          pw.SizedBox(height: 20),
          _buildReceiptInfo(),
          pw.SizedBox(height: 20),
          _buildItemsTable(),
          pw.SizedBox(height: 20),
          _buildTotal(total),
          pw.SizedBox(height: 40),
          _buildSignature(),
        ],
      ),
    );

    return pdf;
  }

  pw.Widget _buildHeader() {
    return pw.Container(
      width: double.infinity,
      padding: pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue600,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Center(
        child: pw.Text(
          "CASH RECEIPT",
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
    );
  }

  pw.Widget _buildReceiptInfo() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Received From:",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(invoiceData.clientName),
            pw.SizedBox(height: 5),
            pw.Text(invoiceData.clientAddress.replaceAll("\n", ", ")),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text("No: ${invoiceData.invoiceNumber}"),
            pw.Text("Date: ${invoiceData.invoiceDate}"),
            pw.Text("Payment Method: Cash"),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildItemsTable() {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.blue100),
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text("Title",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text("Qty",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text("Rate",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text("Total",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
          ],
        ),
        ...invoiceData.items.map(
              (item) => pw.TableRow(
            children: [
              pw.Padding(
                padding: pw.EdgeInsets.all(8),
                child: pw.Text(item.description),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(8),
                child: pw.Text(item.quantity.toString()),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(8),
                child: pw.Text(item.rate.toStringAsFixed(2)),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(8),
                child: pw.Text(
                    (item.quantity * item.rate).toStringAsFixed(2)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildTotal(double total) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text("Received By: ${invoiceData.companyName}"),
        pw.Container(
          padding: pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue600,
            borderRadius: pw.BorderRadius.circular(5),
          ),
          child: pw.Text(
            "Total: ${formatInvoiceCurrency(total, invoiceData.currency)}",
            style: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildSignature() {
    return pw.Column(
      children: [
        pw.SizedBox(height: 40),
        pw.Container(
          height: 1,
          color: PdfColors.black,
          width: 200,
        ),
        pw.SizedBox(height: 5),
        pw.Text("Signature",
            style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600)),
      ],
    );
  }

  Future<void> _savePDFToDevice(pw.Document pdf) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final downloadsDir = Directory('${dir.path}/Receipts');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      final fileName =
          'CashReceipt_${invoiceData.invoiceNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${downloadsDir.path}/$fileName');

      await file.writeAsBytes(await pdf.save());

      try {
        await OpenFile.open(file.path);
      } catch (e) {
        print("Could not open PDF automatically: $e");
      }
    } catch (e) {
      throw Exception("Failed to save PDF: $e");
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 15),
            Text("Generating Cash Receipt..."),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text("Success"),
          ],
        ),
        content: Text("Cash Receipt PDF has been generated successfully."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text("Error"),
          ],
        ),
        content: Text("Failed to generate PDF: $error"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }
}

// Helper
Future<void> downloadCashReceiptPDF(
    BuildContext context, InvoiceData invoiceData) async {
  final pdfDownloader = CashReceiptPDFDownloader(
    context: context,
    invoiceData: invoiceData,
  );
  await pdfDownloader.downloadPDF();
}
