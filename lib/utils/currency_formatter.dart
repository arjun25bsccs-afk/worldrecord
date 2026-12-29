/// Pure-Dart currency formatting helpers with zero external dependencies.
///
/// Works 100% offline without `intl` locale data downloads. Uses Indian digit
/// grouping and lakh/crore suffixes for INR, and western grouping with K/M
/// suffixes for other currencies.
abstract final class CurrencyFormatter {
  static String symbolFor(String currencyCode) {
    switch (currencyCode.toUpperCase()) {
      case 'INR':
        return '₹';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      default:
        final String code = currencyCode.trim().toUpperCase();
        return code.isEmpty ? '' : '$code ';
    }
  }

  /// Full grouped amount, e.g. `₹16,50,000` or `$148,000`.
  static String full(double amount, String currencyCode) {
    final String symbol = symbolFor(currencyCode);
    final bool negative = amount < 0;
    final String digits = amount.abs().round().toString();
    final bool isInr = currencyCode.toUpperCase() == 'INR';
    final String grouped = isInr ? _groupIndian(digits) : _groupWestern(digits);
    return '${negative ? '-' : ''}$symbol$grouped';
  }

  /// Compact amount for cards/lists, e.g. `₹16.4L`, `₹1.2Cr`, `$148K`, `$1.2M`.
  static String compact(double amount, String currencyCode) {
    final String symbol = symbolFor(currencyCode);
    final double abs = amount.abs();
    final String sign = amount < 0 ? '-' : '';
    final bool isInr = currencyCode.toUpperCase() == 'INR';

    if (isInr) {
      if (abs >= 10000000) {
        return '$sign$symbol${_compactNumber(abs / 10000000)}Cr';
      }
      if (abs >= 100000) {
        return '$sign$symbol${_compactNumber(abs / 100000)}L';
      }
      if (abs >= 1000) {
        return '$sign$symbol${_compactNumber(abs / 1000)}K';
      }
    } else {
      if (abs >= 1000000000) {
        return '$sign$symbol${_compactNumber(abs / 1000000000)}B';
      }
      if (abs >= 1000000) {
        return '$sign$symbol${_compactNumber(abs / 1000000)}M';
      }
      if (abs >= 1000) {
        return '$sign$symbol${_compactNumber(abs / 1000)}K';
      }
    }

    return full(amount, currencyCode);
  }

  static String _compactNumber(double value) {
    final String fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }

  static String _groupWestern(String digits) {
    return _groupFromRight(digits, 3);
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final String lastThree = digits.substring(digits.length - 3);
    final String rest = digits.substring(0, digits.length - 3);
    return '${_groupFromRight(rest, 2)},$lastThree';
  }

  static String _groupFromRight(String digits, int groupSize) {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int remaining = digits.length - i;
      if (i > 0 && remaining % groupSize == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
