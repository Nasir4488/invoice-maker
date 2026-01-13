import 'package:invoice_maker/models/InvoiceItem.dart';

class InvoiceData {
  final String invoiceNumber;
  final String companyName;
  final String companyEmail;
  final String companyAddress;
  final String companyPhone;
  final String clientName;
  final String clientEmail;
  final String clientAddress;
  final String invoiceDate;
  final String dueDate;
  final String paymentTerms;
  final String notes;
  final double taxRate;
  final String taxName;
  final String currency; // Currency code (e.g., "USD", "EUR", "INR")
  final List<InvoiceItem> items;

  InvoiceData({
    required this.invoiceNumber,
    required this.companyName,
    required this.companyEmail,
    required this.companyAddress,
    required this.companyPhone,
    required this.clientName,
    required this.clientEmail,
    required this.clientAddress,
    required this.invoiceDate,
    required this.dueDate,
    required this.paymentTerms,
    required this.notes,
    required this.taxRate,
    this.taxName = "Tax",
    this.currency = "USD", // Default, but should be set from settings when creating
    required this.items,
  });
}