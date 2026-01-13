import 'package:invoice_maker/controllers/currency_tax_controller.dart';
import 'package:get/get.dart';

String formatCurrency(double amount) {
  try {
    final controller = Get.find<CurrencyTaxController>();
    return controller.formatCurrency(amount);
  } catch (e) {
    // Fallback if controller not initialized
    return '\$${amount.toStringAsFixed(2)}';
  }
}

