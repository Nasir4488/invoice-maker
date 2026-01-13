import 'package:invoice_maker/controllers/currency_tax_controller.dart';
import 'package:get/get.dart';

/// Formats currency for a specific invoice using its stored currency
/// Falls back to user's default currency from settings if currency is not specified
String formatInvoiceCurrency(double amount, String? invoiceCurrency) {
  try {
    final controller = Get.find<CurrencyTaxController>();
    
    // Use invoice currency if available, otherwise use user's default currency from settings
    final currencyCode = (invoiceCurrency != null && invoiceCurrency.isNotEmpty) 
        ? invoiceCurrency 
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
    // Fallback if controller not initialized
    return '\$${amount.toStringAsFixed(2)}';
  }
}

