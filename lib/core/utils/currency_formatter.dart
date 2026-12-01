import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _plain = NumberFormat.decimalPattern('id_ID');

  /// 2000000 -> "Rp 2.000.000"
  static String format(int value, {bool hide = false}) {
    if (hide) return _hideAmount(value);
    return _rupiah.format(value);
  }

  /// 2000000 -> "2.000.000"
  static String plain(int value, {bool hide = false}) {
    if (hide) return _hideAmount(value);
    return _plain.format(value);
  }

  static String _hideAmount(int value) {
    // Fixed 7 dots, no separator - doesn't reveal amount length
    return '•••••••';
  }

  /// Key bulan: "2027-03"
  static String monthKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}';

  /// "Maret 2027"
  static String monthLabel(DateTime date) =>
      DateFormat('MMMM yyyy', 'id_ID').format(date);

  /// "5 Mar 2027"
  static String dateLabel(DateTime date) =>
      DateFormat('d MMM yyyy', 'id_ID').format(date);

  /// "5 Mar 2027 14:30"
  static String dateTimeLabel(DateTime date) =>
      DateFormat('d MMM yyyy HH:mm', 'id_ID').format(date);
}

/// Formatter input angka dengan pemisah ribuan ("2.000.000").
class RupiahInputFormatter extends TextInputFormatter {
  static final RegExp _nonDigit = RegExp(r'[^0-9]');

  /// Ambil nilai integer dari teks ber-format.
  static int parse(String text) =>
      int.tryParse(text.replaceAll(_nonDigit, '')) ?? 0;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(_nonDigit, '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final text = CurrencyFormatter.plain(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Daftar formatter siap pakai untuk TextField nominal.
List<TextInputFormatter> rupiahInputFormatters() => <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(12),
      RupiahInputFormatter(),
    ];
