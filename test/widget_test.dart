import 'package:flashcards_app/services/txt_preview_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TxtPreviewParser parses multiple headers and separators', () {
    const raw = '''
# Temat: Niemiecki A1
Guten Morgen ; Dzień dobry
Danke schön - Dziękuję bardzo

# Historia
Bitwa pod Grunwaldem ; 15 lipca 1410
''';

    final cards = TxtPreviewParser.parse(raw, defaultCategory: 'Angielski B2');
    expect(cards.length, 3);
    expect(cards[0].categoryName, 'Niemiecki A1');
    expect(cards[0].question, 'Guten Morgen');
    expect(cards[1].answer, 'Dziękuję bardzo');
    expect(cards[2].categoryName, 'Historia');
  });
}
