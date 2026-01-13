import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/InvoiceItem.dart';
import '../models/invoice_data.dart';
import '../controllers/firebase_data_controller.dart';
import '../screens/settings/CreateInvoiceScreen.dart';
import '../screens/settings/createCashReceipt/downloadCashRecipt.dart';
import '../utils/invoice_type.dart';
import '../controllers/currency_tax_controller.dart';

class CashReceiptTemplate extends StatelessWidget {
  final firebase_controller = Get.put(FirebaseDataController());
  final InvoiceData invoiceData;

   CashReceiptTemplate({
    super.key,
    required this.invoiceData,
  });

  String _formatInvoiceCurrency(double amount) {
    try {
      final controller = Get.find<CurrencyTaxController>();
      
      // Use invoice currency if available, otherwise use user's default currency
      final currencyCode = (invoiceData.currency.isNotEmpty) 
          ? invoiceData.currency 
          : controller.selectedCurrency.value;
      
      final currency = controller.currencies.firstWhere(
        (c) => c["code"] == currencyCode,
        orElse: () => controller.currencies.firstWhere((c) => c["code"] == "USD"),
      );
      final symbol = controller.showCurrencySymbol.value ? currency['symbol']! : '';

      // Format the number with separators
      String formattedAmount = amount.toStringAsFixed(controller.decimalPlaces.value);

      // Split into whole and decimal parts
      List<String> parts = formattedAmount.split('.');
      String wholePart = parts[0];
      String decimalPart = parts.length > 1 ? parts[1] : '';

      // Add thousands separators
      String reversedWhole = wholePart.split('').reversed.join('');
      String formattedWhole = '';
      for (int i = 0; i < reversedWhole.length; i++) {
        if (i > 0 && i % 3 == 0) {
          formattedWhole += controller.thousandsSeparator.value;
        }
        formattedWhole += reversedWhole[i];
      }
      formattedWhole = formattedWhole.split('').reversed.join('');

      // Combine parts
      String result = formattedWhole;
      if (controller.decimalPlaces.value > 0 && decimalPart.isNotEmpty) {
        result += controller.decimalSeparator.value + decimalPart;
      }

      // Add currency symbol
      if (controller.currencyPosition.value == 'before') {
        return '$symbol$result';
      } else {
        return '$result $symbol';
      }
    } catch (e) {
      return '\$${amount.toStringAsFixed(2)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Cash Receipt Preview'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _downloadPDF(context),
            icon: Icon(Icons.download),
          ),
          IconButton(
            onPressed: () => _sharePDF(),
            icon: Icon(Icons.share),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 500,
              minWidth: 300,
            ),
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxWidth: 500,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildReceiptContent(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptContent() {
    final total = invoiceData.items.fold<double>(
      0.0,
          (sum, item) => sum + (item.quantity * item.rate),
    );

    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Receipt Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            decoration: BoxDecoration(
              color: Color(0xFF1565C0), // Blue color from the image
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                'CASH RECEIPT',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),

          SizedBox(height: 24),

          // Receipt Details Section
          Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final isSmallScreen = constraints.maxWidth < 400;
                  if (isSmallScreen) {
                    // Stack vertically on small screens
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildReceiptField('Received From', invoiceData.clientName),
                        SizedBox(height: 8),
                        _buildReceiptAddress(invoiceData.clientAddress),
                        SizedBox(height: 16),
                        _buildReceiptField('For:', _getReceiptDescription()),
                        SizedBox(height: 16),
                        _buildReceiptField('No.', invoiceData.invoiceNumber),
                        SizedBox(height: 8),
                        _buildReceiptField('Date', invoiceData.invoiceDate),
                        SizedBox(height: 8),
                        _buildReceiptField('Payment Method', 'Cash'),
                      ],
                    );
                  } else {
                    // Side by side on larger screens
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left side - Receipt info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildReceiptField('Received From', invoiceData.clientName),
                              SizedBox(height: 8),
                              _buildReceiptAddress(invoiceData.clientAddress),
                              SizedBox(height: 24),
                              _buildReceiptField('For:', _getReceiptDescription()),
                            ],
                          ),
                        ),
                        SizedBox(width: 16),
                        // Right side - Amount and details
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildReceiptField('No.', invoiceData.invoiceNumber),
                            SizedBox(height: 8),
                            _buildReceiptField('Date', invoiceData.invoiceDate),
                            SizedBox(height: 8),
                            _buildReceiptField('Payment Method', 'Cash'),
                          ],
                        ),
                      ],
                    );
                  }
                },
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          "Title",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                      ),
                      SizedBox(width: 8),
                      SizedBox(
                        width: 50,
                        child: Text(
                          "Qty",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(width: 8),
                      SizedBox(
                        width: 70,
                        child: Text(
                          "Rate",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      SizedBox(width: 8),
                      SizedBox(
                        width: 70,
                        child: Text(
                          "Total",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  const Divider(), // separator line

                  // Items
                  for (var item in invoiceData.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              item.description,
                              style: TextStyle(fontSize: 14),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8),
                          SizedBox(
                            width: 50,
                            child: Text(
                              item.quantity.toString(),
                              style: TextStyle(fontSize: 14),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(width: 8),
                          SizedBox(
                            width: 70,
                            child: Text(
                              item.rate.toStringAsFixed(2),
                              style: TextStyle(fontSize: 14),
                              textAlign: TextAlign.right,
                            ),
                          ),
                          SizedBox(width: 8),
                          SizedBox(
                            width: 70,
                            child: Text(
                              (item.quantity * item.rate).toStringAsFixed(2),
                              style: TextStyle(fontSize: 14),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isSmallScreen = constraints.maxWidth < 400;
                      if (isSmallScreen) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildReceiptField('Issued By:', invoiceData.companyName),
                            SizedBox(height: 16),
                            _buildAmountField('Total Amount', total),
                          ],
                        );
                      } else {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildReceiptField('Issued By:', invoiceData.companyName),
                            ),
                            SizedBox(width: 16),
                            _buildAmountField('Total Amount', total),
                          ],
                        );
                      }
                    },
                  ),
                ],
              )



            ],
          ),

          SizedBox(height: 24),

          // Signature Line
          Container(
            width: 200,
            child: Column(
              children: [
                Container(
                  height: 60,
                  child: CustomPaint(
                    size: Size(200, 60),
                    painter: SignaturePainter(),
                  ),
                ),
                Container(
                  height: 2,
                  color: Colors.black,
                  margin: EdgeInsets.only(top: 8),
                ),
                SizedBox(height: 8),
                Text(
                  'Signature',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 20,),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF667EEA),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: (){
                    Get.to(()=>CreateInvoiceScreen(invoiceType: InvoiceType.cash,));
                  },

                  label: Text("Create Invoice"),
                )

              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1565C0),
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildReceiptAddress(String address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: address.split('\n').map((line) =>
          Text(
            line,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
      ).toList(),
    );
  }

  Widget _buildAmountField(String label, double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1565C0),
          ),
        ),
        SizedBox(height: 4),
        Text(
          _formatInvoiceCurrency(amount),
          style: TextStyle(
            fontSize: 18,
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _getReceiptDescription() {
    if (invoiceData.items.isNotEmpty) {
      return invoiceData.items.first.description;
    }
    return 'Payment received';
  }

  void _downloadPDF(BuildContext context) {
    CashReceiptPDFDownloader(context: context, invoiceData: invoiceData);
  }

  void _sharePDF() {
    print('Sharing Cash Receipt PDF...');
  }
}

// Custom painter for signature
class SignaturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Draw a simple signature-like curve
    final path = Path();
    path.moveTo(20, size.height * 0.7);
    path.quadraticBezierTo(
      size.width * 0.3, size.height * 0.3,
      size.width * 0.6, size.height * 0.6,
    );
    path.quadraticBezierTo(
      size.width * 0.8, size.height * 0.8,
      size.width * 0.9, size.height * 0.4,
    );

    // Add a small loop
    path.moveTo(size.width * 0.7, size.height * 0.5);
    path.quadraticBezierTo(
      size.width * 0.75, size.height * 0.3,
      size.width * 0.85, size.height * 0.5,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// Sample data specifically for cash receipt
final cashReceiptSampleData = InvoiceData(
  invoiceNumber: 'INT-001',
  companyName: 'John Smith',
  companyEmail: 'john@business.com',
  companyAddress: '4400 Oak Drive\nAlbany, NY 12210',
  companyPhone: '+1 (555) 123-4567',
  clientName: 'Jessie M Home',
  clientEmail: 'jessie@home.com',
  clientAddress: '4312 Wood Road\nNew York, NY 10031',
  invoiceDate: '10/02/2019',
  dueDate: '10/02/2019',
  paymentTerms: 'Cash Payment',
  notes: 'Cash payment received',
  taxRate: 0.0,
  items: [
    InvoiceItem(
      description: 'Labor 3hrs',
      details: '',
      quantity: 3,
      rate: 68.25,
    ),
  ],
);

// Data Models

final sampleData = InvoiceData(
  invoiceNumber: 'INV-2025-001',
  companyName: 'TechSolutions Inc.',
  companyEmail: 'contact@techsolutions.com',
  companyAddress: '123 Business Street\nSuite 100\nNew York, NY 10001',
  companyPhone: '+1 (555) 123-4567',
  clientName: 'Acme Corporation',
  clientEmail: 'billing@acme.com',
  clientAddress: '456 Client Avenue\nFloor 5\nLos Angeles, CA 90210',
  invoiceDate: 'January 15, 2025',
  dueDate: 'February 14, 2025',
  paymentTerms: 'Net 30 days',
  notes: 'Thank you for choosing our services. Payment is due within 30 days.',
  taxRate: 8.5,
  items: [
    InvoiceItem(
      description: 'Web Development Services',
      details: 'Frontend and backend development',
      quantity: 1,
      rate: 2500.00,
    ),
    InvoiceItem(
      description: 'UI/UX Design',
      details: 'Complete design system and prototypes',
      quantity: 1,
      rate: 1500.00,
    ),
    InvoiceItem(
      description: 'Project Management',
      details: 'Agile project management and coordination',
      quantity: 40,
      rate: 85.00,
    ),
  ],
);
