import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../../../models/invoice_data.dart';
import '../../../utils/invoice_currency_formatter.dart';

class BusinessInvoicePDFDownloader {
  final BuildContext context;
  final InvoiceData invoiceData;
  BusinessInvoicePDFDownloader({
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

  // ✅ Generate Business Invoice PDF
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
        build: (context) => [
          _buildHeader(),
          pw.SizedBox(height: 25),
          _buildCompanyAndClientInfo(),
          pw.SizedBox(height: 25),
          _buildInvoiceDetails(),
          pw.SizedBox(height: 20),
          _buildItemsTable(),
          pw.SizedBox(height: 20),
          _buildSummarySection(total),
          pw.SizedBox(height: 40),
          _buildFooter(),
        ],
      ),
    );

    return pdf;
  }

  // 🏢 Header
  pw.Widget _buildHeader() {
    return pw.Container(
      width: double.infinity,
      padding: pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue700,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Center(
        child: pw.Text(
          "BUSINESS INVOICE",
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  // 👥 Company and Client Information
  pw.Widget _buildCompanyAndClientInfo() {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        // Company Info
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(invoiceData.companyName,
                style: pw.TextStyle(
                    fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 5),
            pw.Text(invoiceData.companyAddress),
            pw.SizedBox(height: 5),
            pw.Text("Email: ${invoiceData.companyEmail}"),
            pw.Text("Phone: ${invoiceData.companyPhone}"),
          ],
        ),

        // Client Info
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Bill To:",
                style: pw.TextStyle(
                    fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 5),
            pw.Text(invoiceData.clientName),
            pw.Text(invoiceData.clientAddress.replaceAll("\n", ", ")),
            if (invoiceData.clientEmail.isNotEmpty)
              pw.Text("Email: ${invoiceData.clientEmail}"),
          ],
        ),
      ],
    );
  }

  // 🧾 Invoice Details
  pw.Widget _buildInvoiceDetails() {
    return pw.Container(
      padding: pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text("Invoice No: ${invoiceData.invoiceNumber}",
              style: pw.TextStyle(fontSize: 12)),
          pw.Text("Date: ${invoiceData.invoiceDate}",
              style: pw.TextStyle(fontSize: 12)),
          pw.Text("Payment Terms: ${invoiceData.paymentTerms ?? 'N/A'}",
              style: pw.TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // 📦 Items Table
  pw.Widget _buildItemsTable() {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      children: [
        // Table Header
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.blue100),
          children: [
            _tableHeaderCell("Description"),
            _tableHeaderCell("Qty"),
            _tableHeaderCell("Rate"),
            _tableHeaderCell("Total"),
          ],
        ),
        // Table Rows
        ...invoiceData.items.map(
              (item) => pw.TableRow(
            children: [
              _tableCell(item.description),
              _tableCell(item.quantity.toString()),
              _tableCell(formatInvoiceCurrency(item.rate, invoiceData.currency)),
              _tableCell(formatInvoiceCurrency(item.quantity * item.rate, invoiceData.currency)),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _tableHeaderCell(String text) => pw.Padding(
    padding: pw.EdgeInsets.all(8),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.blue900,
      ),
    ),
  );

  pw.Widget _tableCell(String text) => pw.Padding(
    padding: pw.EdgeInsets.all(8),
    child: pw.Text(text),
  );

  // 💰 Summary Section
  pw.Widget _buildSummarySection(double total) {
    final tax = total * (invoiceData.taxRate / 100);
    final grandTotal = total + tax;

    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          _summaryRow("Subtotal", total),
          _summaryRow("${invoiceData.taxName} (${invoiceData.taxRate}%)", tax),
          pw.Divider(),
          pw.Container(
            padding: pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue600,
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Text(
              "Grand Total: ${formatInvoiceCurrency(grandTotal, invoiceData.currency)}",
              style: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _summaryRow(String label, double value) => pw.Padding(
    padding: pw.EdgeInsets.symmetric(vertical: 4),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label),
        pw.Text(formatInvoiceCurrency(value, invoiceData.currency)),
      ],
    ),
  );

  // ✍️ Footer with Signature and Brand
  pw.Widget _buildFooter() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.SizedBox(height: 40),
        pw.Container(
          height: 1,
          color: PdfColors.black,
          width: 200,
        ),
        pw.SizedBox(height: 5),
        pw.Text("Authorized Signature",
            style: pw.TextStyle(color: PdfColors.grey600, fontSize: 12)),
        pw.SizedBox(height: 30),
        pw.Text(
          "Thank you for your business!",
          style: pw.TextStyle(
              fontStyle: pw.FontStyle.italic,
              color: PdfColors.blueGrey800,
              fontSize: 12),
        ),
        pw.SizedBox(height: 10),
        pw.Text("Generated by Nasir Khan Business Services",
            style: pw.TextStyle(
                color: PdfColors.grey600,
                fontSize: 10,
                letterSpacing: 0.5)),
      ],
    );
  }

  // 💾 Save PDF to Device
  Future<void> _savePDFToDevice(pw.Document pdf) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final invoicesDir = Directory('${dir.path}/BusinessInvoices');
      if (!await invoicesDir.exists()) {
        await invoicesDir.create(recursive: true);
      }

      final fileName =
          'BusinessInvoice_${invoiceData.invoiceNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${invoicesDir.path}/$fileName');

      await file.writeAsBytes(await pdf.save());

      await OpenFile.open(file.path);
    } catch (e) {
      throw Exception("Failed to save PDF: $e");
    }
  }

  // 🧩 Dialogs
  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: const [
            CircularProgressIndicator(),
            SizedBox(width: 15),
            Text("Generating Business Invoice..."),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text("Success"),
          ],
        ),
        content:
        const Text("Business Invoice PDF has been generated successfully."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text("Error"),
          ],
        ),
        content: Text("Failed to generate PDF: $error"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}

// Helper function
Future<void> downloadBusinessInvoicePDF(
    BuildContext context, InvoiceData invoiceData) async {
  final pdfDownloader = BusinessInvoicePDFDownloader(
    context: context,
    invoiceData: invoiceData,
  );
  await pdfDownloader.downloadPDF();
}
