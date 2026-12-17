// ignore_for_file: avoid_print
import 'package:laptop_rental/rental_logic.dart';

// Prints all 160 combinations, in the same order and columns as the table
// in the guide: computers, hours, charger, bag, before discount,
// accessories, %, discount, total.
// Run: dart run tool/cases.dart
void main() {
  for (var pcs = 1; pcs <= 5; pcs++) {
    for (var hrs = 1; hrs <= 8; hrs++) {
      for (final charger in [false, true]) {
        for (final bag in [false, true]) {
          final q = calculate(RentalRequest('case', pcs, hrs, charger, bag));
          final c = charger ? '✓' : '—';
          final b = bag ? '✓' : '—';
          print(
            '$pcs\t$hrs\t$c\t$b\t${money(q.laptops)}\t'
            '${money(q.accessories)}\t${q.percent}\t'
            '${money(q.discount)}\t${money(q.total)}',
          );
        }
      }
    }
  }
}
