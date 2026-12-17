import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_rental/rental_logic.dart';

void main() {
  group('discountPercent', () {
    test('no discount below thresholds', () {
      expect(discountPercent(3, 2), 0); // 3 hours, 2 computers
    });
    test('4+ hours -> 10%', () {
      expect(discountPercent(4, 2), 10);
    });
    test('3+ computers -> 15%', () {
      expect(discountPercent(2, 3), 15);
    });
    test('both -> only the higher (15%)', () {
      expect(discountPercent(4, 3), 15); // not 15 + 10
    });
  });

  group('calculate', () {
    test('2 laptops x 3 hours, no extras', () {
      final q = calculate(const RentalRequest('Roy', 2, 3, false, false));
      expect(q.laptops, 6000);
      expect(q.accessories, 0);
      expect(q.discount, 0);
      expect(q.total, 6000); // 60.00
    });
    test('discount applies to laptops only, not accessories', () {
      final q = calculate(const RentalRequest('Keren', 3, 4, true, true));
      expect(q.laptops, 12000);
      expect(q.accessories, 3900);
      expect(q.discount, 1800); // 15% of 12000 only
      expect(q.total, 14100); // 141.00
    });
    test('accessories do not depend on hours', () {
      final short = calculate(const RentalRequest('Rachel', 2, 1, true, true));
      final long = calculate(const RentalRequest('Yaccob', 2, 8, true, true));
      expect(short.accessories, 2600);
      expect(long.accessories, 2600);
    });
    test('1 laptop x 5 hours, charger', () {
      final q = calculate(const RentalRequest('Shlomo', 1, 5, true, false));
      expect(q.percent, 10);
      expect(q.total, 5000); // 50.00
    });
  });

  group('parseWhole', () {
    test('accepts whole numbers', () {
      expect(parseWhole('3'), 3);
      expect(parseWhole(' 5 '), 5); // spaces at the edges are ok
    });
    test('rejects ""', () {
      expect(parseWhole(''), isNull);
    });
    test('rejects "  "', () {
      expect(parseWhole('  '), isNull);
    });
    test('rejects "2.5"', () {
      expect(parseWhole('2.5'), isNull);
    });
    test('rejects "3.0"', () {
      expect(parseWhole('3.0'), isNull);
    });
    test('rejects "-1"', () {
      expect(parseWhole('-1'), isNull);
    });
    test('rejects "abc"', () {
      expect(parseWhole('abc'), isNull);
    });
    test('rejects "1e2"', () {
      expect(parseWhole('1e2'), isNull);
    });
    test('rejects "٣"', () {
      expect(parseWhole('٣'), isNull); // Arabic-Indic digit 3
    });
  });

  group('personalLimit', () {
    test('last digit + 20', () {
      expect(personalLimit('204567893', ''), 23);
    });
    test('pair: uses the numerically lower ID', () {
      // 200000007 is the lower ID
      expect(personalLimit('300000004', '200000007'), 27);
    });
    test('lower by value, not by string', () {
      // as text "9" > "1", but as numbers 99999995 is lower
      expect(personalLimit('99999995', '100000003'), 25);
    });
  });

  // order of parseRequest: name, computers, hours, limit, charger, bag
  group('parseRequest', () {
    test('valid', () {
      final r = parseRequest('Rivka', '2', '3', 29, true, false);
      expect(r.errors, isEmpty);
      expect(r.req, const RentalRequest('Rivka', 2, 3, true, false));
    });
    test('empty name', () {
      final r = parseRequest('  ', '2', '3', 29, false, false);
      expect(r.errors.containsKey('name'), isTrue);
      expect(r.req, isNull);
    });
    test('computers out of range', () {
      final r = parseRequest('Dana', '6', '3', 29, false, false);
      expect(r.errors.containsKey('Computer'), isTrue);
      expect(r.req, isNull);
    });
    test('hours not whole', () {
      final r = parseRequest('Shlomit', '2', '2.5', 29, false, false);
      expect(r.errors.containsKey('Hours'), isTrue);
      expect(r.req, isNull);
    });
    test('personal limit', () {
      // 5 x 6 = 30 > 29
      final r = parseRequest('Miriam', '5', '6', 29, false, false);
      expect(r.errors.containsKey('Limit'), isTrue);
      expect(r.req, isNull);
    });
    test('exactly at the limit is allowed', () {
      // 4 x 7 = 28 = limit
      final r = parseRequest('Osnat', '4', '7', 28, false, false);
      expect(r.errors, isEmpty);
      expect(r.req, isNotNull);
    });
  });
}
