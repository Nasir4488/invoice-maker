import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyTaxController extends GetxController {
  // Currency Settings
  RxString selectedCurrency = "USD".obs;
  RxString currencyPosition = "before".obs; // before, after
  RxBool showCurrencySymbol = true.obs;
  RxString thousandsSeparator = ",".obs;
  RxString decimalSeparator = ".".obs;
  RxInt decimalPlaces = 2.obs;

  // Tax Settings
  RxDouble defaultTaxRate = 8.5.obs;
  RxString defaultTaxName = "Sales Tax".obs;

  // Currency list
  final List<Map<String, String>> currencies = [
    {"code": "AED", "name": "UAE Dirham", "symbol": "د.إ"},
    {"code": "AFN", "name": "Afghan Afghani", "symbol": "؋"},
    {"code": "ARS", "name": "Argentine Peso", "symbol": "\$"},
    {"code": "AUD", "name": "Australian Dollar", "symbol": "A\$"},
    {"code": "BDT", "name": "Bangladeshi Taka", "symbol": "৳"},
    {"code": "BGN", "name": "Bulgarian Lev", "symbol": "лв"},
    {"code": "BHD", "name": "Bahraini Dinar", "symbol": ".د.ب"},
    {"code": "BND", "name": "Brunei Dollar", "symbol": "B\$"},
    {"code": "BTN", "name": "Bhutanese Ngultrum", "symbol": "Nu."},
    {"code": "BRL", "name": "Brazilian Real", "symbol": "R\$"},
    {"code": "CAD", "name": "Canadian Dollar", "symbol": "C\$"},
    {"code": "CHF", "name": "Swiss Franc", "symbol": "Fr"},
    {"code": "CLP", "name": "Chilean Peso", "symbol": "\$"},
    {"code": "CNY", "name": "Chinese Yuan", "symbol": "¥"},
    {"code": "COP", "name": "Colombian Peso", "symbol": "\$"},
    {"code": "CZK", "name": "Czech Koruna", "symbol": "Kč"},
    {"code": "DKK", "name": "Danish Krone", "symbol": "kr"},
    {"code": "EGP", "name": "Egyptian Pound", "symbol": "£"},
    {"code": "EUR", "name": "Euro", "symbol": "€"},
    {"code": "GBP", "name": "British Pound", "symbol": "£"},
    {"code": "HKD", "name": "Hong Kong Dollar", "symbol": "HK\$"},
    {"code": "HUF", "name": "Hungarian Forint", "symbol": "Ft"},
    {"code": "IDR", "name": "Indonesian Rupiah", "symbol": "Rp"},
    {"code": "ILS", "name": "Israeli Shekel", "symbol": "₪"},
    {"code": "INR", "name": "Indian Rupee", "symbol": "₹"},
    {"code": "IQD", "name": "Iraqi Dinar", "symbol": "ع.د"},
    {"code": "IRR", "name": "Iranian Rial", "symbol": "﷼"},
    {"code": "JOD", "name": "Jordanian Dinar", "symbol": "د.ا"},
    {"code": "JPY", "name": "Japanese Yen", "symbol": "¥"},
    {"code": "KGS", "name": "Kyrgyzstani Som", "symbol": "лв"},
    {"code": "KHR", "name": "Cambodian Riel", "symbol": "៛"},
    {"code": "KPW", "name": "North Korean Won", "symbol": "₩"},
    {"code": "KRW", "name": "South Korean Won", "symbol": "₩"},
    {"code": "KWD", "name": "Kuwaiti Dinar", "symbol": "د.ك"},
    {"code": "KZT", "name": "Kazakhstani Tenge", "symbol": "₸"},
    {"code": "LAK", "name": "Lao Kip", "symbol": "₭"},
    {"code": "LBP", "name": "Lebanese Pound", "symbol": "£"},
    {"code": "LKR", "name": "Sri Lankan Rupee", "symbol": "Rs"},
    {"code": "MMK", "name": "Myanmar Kyat", "symbol": "K"},
    {"code": "MNT", "name": "Mongolian Tugrik", "symbol": "₮"},
    {"code": "MOP", "name": "Macanese Pataca", "symbol": "MOP\$"},
    {"code": "MVR", "name": "Maldivian Rufiyaa", "symbol": "Rf"},
    {"code": "MXN", "name": "Mexican Peso", "symbol": "\$"},
    {"code": "MYR", "name": "Malaysian Ringgit", "symbol": "RM"},
    {"code": "NOK", "name": "Norwegian Krone", "symbol": "kr"},
    {"code": "NPR", "name": "Nepalese Rupee", "symbol": "₨"},
    {"code": "NZD", "name": "New Zealand Dollar", "symbol": "NZ\$"},
    {"code": "OMR", "name": "Omani Rial", "symbol": "﷼"},
    {"code": "PEN", "name": "Peruvian Sol", "symbol": "S/"},
    {"code": "PHP", "name": "Philippine Peso", "symbol": "₱"},
    {"code": "PKR", "name": "Pakistani Rupee", "symbol": "₨"},
    {"code": "PLN", "name": "Polish Zloty", "symbol": "zł"},
    {"code": "QAR", "name": "Qatari Riyal", "symbol": "﷼"},
    {"code": "RON", "name": "Romanian Leu", "symbol": "lei"},
    {"code": "RUB", "name": "Russian Ruble", "symbol": "₽"},
    {"code": "SAR", "name": "Saudi Riyal", "symbol": "﷼"},
    {"code": "SEK", "name": "Swedish Krona", "symbol": "kr"},
    {"code": "SGD", "name": "Singapore Dollar", "symbol": "S\$"},
    {"code": "SYP", "name": "Syrian Pound", "symbol": "£"},
    {"code": "THB", "name": "Thai Baht", "symbol": "฿"},
    {"code": "TJS", "name": "Tajikistani Somoni", "symbol": "ЅМ"},
    {"code": "TMT", "name": "Turkmenistani Manat", "symbol": "m"},
    {"code": "TRY", "name": "Turkish Lira", "symbol": "₺"},
    {"code": "TWD", "name": "Taiwan Dollar", "symbol": "NT\$"},
    {"code": "USD", "name": "US Dollar", "symbol": "\$"},
    {"code": "UZS", "name": "Uzbekistani Som", "symbol": "лв"},
    {"code": "VND", "name": "Vietnamese Dong", "symbol": "₫"},
    {"code": "YER", "name": "Yemeni Rial", "symbol": "﷼"},
    {"code": "ZAR", "name": "South African Rand", "symbol": "R"},
  ];

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    selectedCurrency.value = prefs.getString('currency_code') ?? "USD";
    currencyPosition.value = prefs.getString('currency_position') ?? "before";
    showCurrencySymbol.value = prefs.getBool('show_currency_symbol') ?? true;
    thousandsSeparator.value = prefs.getString('thousands_separator') ?? ",";
    decimalSeparator.value = prefs.getString('decimal_separator') ?? ".";
    decimalPlaces.value = prefs.getInt('decimal_places') ?? 2;
    defaultTaxRate.value = prefs.getDouble('default_tax_rate') ?? 8.5;
    defaultTaxName.value = prefs.getString('default_tax_name') ?? "Sales Tax";
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency_code', selectedCurrency.value);
    await prefs.setString('currency_position', currencyPosition.value);
    await prefs.setBool('show_currency_symbol', showCurrencySymbol.value);
    await prefs.setString('thousands_separator', thousandsSeparator.value);
    await prefs.setString('decimal_separator', decimalSeparator.value);
    await prefs.setInt('decimal_places', decimalPlaces.value);
    await prefs.setDouble('default_tax_rate', defaultTaxRate.value);
    await prefs.setString('default_tax_name', defaultTaxName.value);
  }

  String formatCurrency(double amount) {
    final currency = currencies.firstWhere(
      (c) => c["code"] == selectedCurrency.value,
      orElse: () => currencies.firstWhere((c) => c["code"] == "USD"),
    );
    final symbol = showCurrencySymbol.value ? currency['symbol']! : '';

    // Format the number with separators
    String formattedAmount = amount.toStringAsFixed(decimalPlaces.value);

    // Split into whole and decimal parts
    List<String> parts = formattedAmount.split('.');
    String wholePart = parts[0];
    String decimalPart = parts.length > 1 ? parts[1] : '';

    // Add thousands separators
    String reversedWhole = wholePart.split('').reversed.join('');
    String formattedWhole = '';
    for (int i = 0; i < reversedWhole.length; i++) {
      if (i > 0 && i % 3 == 0) {
        formattedWhole += thousandsSeparator.value;
      }
      formattedWhole += reversedWhole[i];
    }
    formattedWhole = formattedWhole.split('').reversed.join('');

    // Combine parts
    String result = formattedWhole;
    if (decimalPlaces.value > 0 && decimalPart.isNotEmpty) {
      result += decimalSeparator.value + decimalPart;
    }

    // Add currency symbol
    if (currencyPosition.value == 'before') {
      return '$symbol$result';
    } else {
      return '$result $symbol';
    }
  }

  Map<String, String> getCurrentCurrency() {
    return currencies.firstWhere(
      (c) => c["code"] == selectedCurrency.value,
      orElse: () => currencies.firstWhere((c) => c["code"] == "USD"),
    );
  }
}

