import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invoice_maker/utils/invoice_type.dart';
import '../../../models/InvoiceItem.dart';
import '../../../models/invoice_data.dart';
import '../CreateInvoiceScreen.dart';
import '../../../widgets/downloadPDF.dart';
import '../../../controllers/currency_tax_controller.dart';

// Improved Business Invoice Template (ID: 2) - More Understandable
class BusinessInvoiceTemplate extends StatelessWidget {
  final InvoiceData invoiceData;
  final bool isInvoice;
  final String? inVoiceType;

  const BusinessInvoiceTemplate({
    super.key,
    this.isInvoice =false,
    this.inVoiceType,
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
        title: Text('Business Invoice'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => downloadInvoicePDF(context, invoiceData),
            icon: Icon(Icons.download),
            tooltip: 'Download PDF',
          ),
          IconButton(
            onPressed: () => _sharePDF(),
            icon: Icon(Icons.share),
            tooltip: 'Share Invoice',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Container(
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
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildClearHeader(),
                SizedBox(height: 30),
                _buildBusinessInfo(),
                SizedBox(height: 30),
                _buildInvoiceInfo(),
                SizedBox(height: 30),
                _buildProductsAndServices(),
                SizedBox(height: 20),
                _buildPaymentSummary(),
                SizedBox(height: 30),
                _buildPaymentInfo(),
                SizedBox(height: 20),
                _buildThankYouNote(),
                SizedBox(height: 20),

                isInvoice?Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF667EEA),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: (){
                      Get.to(()=>CreateInvoiceScreen(invoiceType: InvoiceType.business,));
                    },
                    label: Text("Create Invoice"),
                  ),
                ):const SizedBox.shrink(),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClearHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Company Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.blue[600],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.business,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FROM',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue[700],
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          invoiceData.companyName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // Invoice Badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.blue[600],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    'INVOICE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    '#${invoiceData.invoiceNumber}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessInfo() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Billing Information
        Expanded(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person, color: Colors.green[600], size: 20),
                    SizedBox(width: 8),
                    Text(
                      'BILL TO',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  invoiceData.clientName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  invoiceData.clientAddress.replaceAll('\n', ', '),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Email: ${invoiceData.clientEmail}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(width: 20),

        // Company Information
        Expanded(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.business, color: Colors.blue[600], size: 20),
                    SizedBox(width: 8),
                    Text(
                      'FROM',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  invoiceData.companyName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  invoiceData.companyAddress.replaceAll('\n', ', '),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Phone: ${invoiceData.companyPhone}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  'Email: ${invoiceData.companyEmail}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceInfo() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.orange[600], size: 20),
                SizedBox(width: 8),
                Text(
                  'INVOICE DETAILS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem('Invoice Number', invoiceData.invoiceNumber),
              ),
              Expanded(
                child: _buildInfoItem('Issue Date', invoiceData.invoiceDate),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem('Due Date', invoiceData.dueDate),
              ),
              Expanded(
                child: _buildInfoItem('Payment Terms', invoiceData.paymentTerms),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.orange[600],
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildProductsAndServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.shopping_cart, color: Colors.grey[700], size: 20),
              SizedBox(width: 8),
              Text(
                'PRODUCTS & SERVICES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),

        // Table Header
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[600],
            border: Border.all(color: Colors.blue[600]!),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'QTY',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'DESCRIPTION',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'PRICE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                child: Text(
                  'TOTAL',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),

        // Items
        ...invoiceData.items.asMap().entries.map((entry) {
          int index = entry.key;
          InvoiceItem item = entry.value;
          bool isEven = index % 2 == 0;

          return Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isEven ? Colors.white : Colors.grey[50],
              border: Border(
                left: BorderSide(color: Colors.grey[300]!),
                right: BorderSide(color: Colors.grey[300]!),
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${item.quantity}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      if (item.details.isNotEmpty) ...[
                        SizedBox(height: 4),
                        Text(
                          item.details,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Text(
                    _formatInvoiceCurrency(item.rate),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                Expanded(
                  child: Text(
                    _formatInvoiceCurrency(item.quantity * item.rate),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildPaymentSummary() {
    final subtotal = invoiceData.items.fold<double>(
      0.0,
          (sum, item) => sum + (item.quantity * item.rate),
    );
    final tax = subtotal * (invoiceData.taxRate / 100);
    final total = subtotal + tax;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.calculate, color: Colors.grey[700], size: 20),
                SizedBox(width: 8),
                Text(
                  'PAYMENT SUMMARY',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      _formatInvoiceCurrency(subtotal),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${invoiceData.taxName} (${invoiceData.taxRate}%)',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      _formatInvoiceCurrency(tax),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Divider(thickness: 2, color: Colors.blue[600]),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[600],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AMOUNT DUE',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _formatInvoiceCurrency(total),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInfo() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        border: Border.all(color: Colors.amber[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payment, color: Colors.amber[700], size: 20),
              SizedBox(width: 8),
              Text(
                'PAYMENT INFORMATION',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[700],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            '• Payment is due within ${invoiceData.paymentTerms}',
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
          Text(
            '• Late payments may incur additional charges',
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
          Text(
            '• Please include invoice number in payment reference',
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
          SizedBox(height: 12),
          Text(
            'Bank Details:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.amber[700],
            ),
          ),
          Text(
            'Account: 1234567890 | Routing: 098765432',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildThankYouNote() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green[50],
        border: Border.all(color: Colors.green[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.favorite, color: Colors.green[600], size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thank you for your business!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'We appreciate your trust in our services and look forward to working with you again.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),


              ],
            ),
          ),
        ],
      ),
    );
  }



  void _sharePDF() {
    print('Sharing Business Invoice PDF...');
  }
}