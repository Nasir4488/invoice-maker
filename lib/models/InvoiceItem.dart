class InvoiceItem {
  final String description;
  final String details;
  final int quantity;
  final double rate;

  InvoiceItem({
    required this.description,
    this.details = '',
    required this.quantity,
    required this.rate,
  });
}