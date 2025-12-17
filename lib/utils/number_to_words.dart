class NumberToWords {
  static const List<String> _ones = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];

  static const List<String> _tens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];

  static String convert(double amount) {
    if (amount == 0) return 'Zero Rupees Only';

    int rupees = amount.truncate();
    int paise = ((amount - rupees) * 100).round();

    String result = '';

    if (rupees > 0) {
      result = '${_convertNumber(rupees)} Rupees';
    }

    if (paise > 0) {
      if (result.isNotEmpty) result += ' and ';
      result += '${_convertNumber(paise)} Paise';
    }

    return '$result Only';
  }

  static String _convertNumber(int number) {
    if (number == 0) return '';
    if (number < 0) return 'Minus ${_convertNumber(-number)}';

    String words = '';

    if (number >= 10000000) {
      words += '${_convertNumber(number ~/ 10000000)} Crore ';
      number %= 10000000;
    }

    if (number >= 100000) {
      words += '${_convertNumber(number ~/ 100000)} Lakh ';
      number %= 100000;
    }

    if (number >= 1000) {
      words += '${_convertNumber(number ~/ 1000)} Thousand ';
      number %= 1000;
    }

    if (number >= 100) {
      words += '${_ones[number ~/ 100]} Hundred ';
      number %= 100;
    }

    if (number > 0) {
      if (number < 20) {
        words += _ones[number];
      } else {
        words += _tens[number ~/ 10];
        if (number % 10 > 0) {
          words += ' ${_ones[number % 10]}';
        }
      }
    }

    return words.trim();
  }
}
