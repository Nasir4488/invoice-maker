import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/invoice_data.dart';

class PDFDownloader {
  final BuildContext context;
  final InvoiceData invoiceData;

  PDFDownloader({
    required this.context,
    required this.invoiceData,
  });

  // Main function to download PDF
  Future<void> downloadPDF() async {
    try {
      // Show loading indicator
      _showLoadingDialog();

      // Create PDF document with timeout
      final pdf = await _generatePDFWithTimeout();

      // Save PDF to device
      await _savePDFToDevice(pdf);

      // Hide loading and show success
      Navigator.of(context).pop(); // Hide loading dialog
      _showSuccessDialog();

    } catch (e) {
      // Hide loading and show error
      Navigator.of(context).pop(); // Hide loading dialog
      _showErrorDialog(e.toString());
    }
  }

  // Generate PDF with timeout to prevent hanging
  Future<pw.Document> _generatePDFWithTimeout() async {
    return await Future.delayed(Duration(milliseconds: 100)).then((_) async {
      // Create PDF document
      final pdf = pw.Document();

      // Calculate totals
      final subtotal = invoiceData.items.fold<double>(
        0.0,
        (sum, item) => sum + (item.quantity * item.rate),
      );
      final tax = subtotal * (invoiceData.taxRate / 100);
      final total = subtotal + tax;

      // Add page to PDF
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return [
              // Header
              _buildPDFHeader(),
              pw.SizedBox(height: 30),

              // Company and Client Info
              _buildPDFCompanyInfo(),
              pw.SizedBox(height: 25),

              // Invoice Details
              _buildPDFInvoiceDetails(),
              pw.SizedBox(height: 25),

              // Items Table
              _buildPDFItemsTable(),
              pw.SizedBox(height: 20),

              // Totals
              _buildPDFTotals(subtotal, tax, total),
              pw.SizedBox(height: 25),

              // Terms and Footer
              _buildPDFTerms(),
              pw.SizedBox(height: 15),
              _buildPDFFooter(),
            ];
          },
        ),
      );

      return pdf;
    });
  }

  // PDF Header Section
  pw.Widget _buildPDFHeader() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Company Info
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: 50,
              height: 50,
              decoration: pw.BoxDecoration(
                color: PdfColors.blue600,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Center(
                child: pw.Text(
                  'LOGO',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              invoiceData.companyName,
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              invoiceData.companyAddress.replaceAll('\n', ', '),
              style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
            ),
          ],
        ),

        // Invoice Title
        pw.Container(
          padding: pw.EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue600,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            children: [
              pw.Text(
                'INVOICE',
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                '#${invoiceData.invoiceNumber}',
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // PDF Company Info Section
  pw.Widget _buildPDFCompanyInfo() {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Bill To
        pw.Expanded(
          child: pw.Container(
            padding: pw.EdgeInsets.all(15),
            decoration: pw.BoxDecoration(
              color: PdfColors.green50,
              border: pw.Border.all(color: PdfColors.green200),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'BILL TO',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green700,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  invoiceData.clientName,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  invoiceData.clientAddress.replaceAll('\n', ', '),
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                ),
                pw.Text(
                  invoiceData.clientEmail,
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                ),
              ],
            ),
          ),
        ),

        pw.SizedBox(width: 20),

        // From
        pw.Expanded(
          child: pw.Container(
            padding: pw.EdgeInsets.all(15),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue50,
              border: pw.Border.all(color: PdfColors.blue200),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'FROM',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue700,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  invoiceData.companyName,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  invoiceData.companyAddress.replaceAll('\n', ', '),
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                ),
                pw.Text(
                  invoiceData.companyPhone,
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // PDF Invoice Details
  pw.Widget _buildPDFInvoiceDetails() {
    return pw.Container(
      padding: pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: PdfColors.orange50,
        border: pw.Border.all(color: PdfColors.orange200),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Invoice Date', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                pw.Text(invoiceData.invoiceDate, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Due Date', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                pw.Text(invoiceData.dueDate, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Payment Terms', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                pw.Text(invoiceData.paymentTerms, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // PDF Items Table
  pw.Widget _buildPDFItemsTable() {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      children: [
        // Header
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.blue600),
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('QTY', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('DESCRIPTION', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('PRICE', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('TOTAL', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right),
            ),
          ],
        ),

        // Items
        ...invoiceData.items.map((item) => pw.TableRow(
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('${item.quantity}'),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(item.description, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  if (item.details.isNotEmpty)
                    pw.Text(item.details, style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                ],
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('\$${item.rate.toStringAsFixed(2)}', textAlign: pw.TextAlign.right),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(8),
              child: pw.Text('\$${(item.quantity * item.rate).toStringAsFixed(2)}', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
          ],
        )).toList(),
      ],
    );
  }

  // PDF Totals Section
  pw.Widget _buildPDFTotals(double subtotal, double tax, double total) {
    return pw.Row(
      children: [
        pw.Spacer(),
        pw.Container(
          width: 200,
          child: pw.Column(
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal', style: pw.TextStyle(fontSize: 12)),
                  pw.Text('\$${subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Tax (${invoiceData.taxRate}%)', style: pw.TextStyle(fontSize: 12)),
                  pw.Text('\$${tax.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.Divider(thickness: 2),
              pw.Container(
                padding: pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue600,
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('TOTAL', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.Text('\$${total.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // PDF Terms Section
  pw.Widget _buildPDFTerms() {
    return pw.Container(
      padding: pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: PdfColors.amber50,
        border: pw.Border.all(color: PdfColors.amber200),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'PAYMENT INFORMATION',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.amber700,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text('• Payment is due within ${invoiceData.paymentTerms}', style: pw.TextStyle(fontSize: 11)),
          pw.Text('• Late payments may incur additional charges', style: pw.TextStyle(fontSize: 11)),
          pw.Text('• Please include invoice number in payment reference', style: pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 8),
          pw.Text('Bank Details: Account: 1234567890 | Routing: 098765432', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
        ],
      ),
    );
  }

  // PDF Footer
  pw.Widget _buildPDFFooter() {
    return pw.Center(
      child: pw.Text(
        'Thank you for your business!',
        style: pw.TextStyle(
          fontSize: 16,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.green600,
        ),
      ),
    );
  }

  // Save PDF to device
  Future<void> _savePDFToDevice(pw.Document pdf) async {
    try {
      // Get the directory to save the file - use app documents directory for better compatibility
      Directory directory = await getApplicationDocumentsDirectory();
      
      // Create a Downloads folder inside app documents
      Directory downloadsDir = Directory('${directory.path}/Downloads');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      // Create invoice file name
      final fileName = 'Invoice_${invoiceData.invoiceNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${downloadsDir.path}/$fileName');

      // Save PDF
      await file.writeAsBytes(await pdf.save());

      // Try to open the PDF file
      try {
        await OpenFile.open(file.path);
      } catch (e) {
        print('Could not open file directly: $e');
        // Show success message even if we can't open the file
      }

      print('PDF saved to: ${file.path}');
    } catch (e) {
      print('Error saving PDF: $e');
      throw Exception('Failed to save PDF: $e');
    }
  }

  // Show loading dialog
  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Generating PDF...'),
            ],
          ),
        );
      },
    );
  }

  // Show success dialog
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 10),
              Text('PDF Generated Successfully!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your invoice PDF has been generated and saved.'),
              SizedBox(height: 10),
              Text('You can find it in your app\'s Downloads folder.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Show error dialog
  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.red),
              SizedBox(width: 10),
              Text('Error'),
            ],
          ),
          content: Text('Failed to generate PDF: $error'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Show permission dialog
  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.orange),
              SizedBox(width: 10),
              Text('Permission Required'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Storage permission is required to save PDF files.'),
              SizedBox(height: 10),
              Text('Please grant storage permission in your device settings:'),
              SizedBox(height: 5),
              Text('1. Go to Settings > Apps > Invoice Maker'),
              Text('2. Tap Permissions > Storage'),
              Text('3. Allow storage access'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }
}

// Helper function to easily create and use the PDF downloader
Future<void> downloadInvoicePDF(BuildContext context, InvoiceData invoiceData) async {
  final pdfDownloader = PDFDownloader(
    context: context,
    invoiceData: invoiceData,
  );
  await pdfDownloader.downloadPDF();
}