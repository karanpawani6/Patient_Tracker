import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/l10n/l10n.dart';
import 'package:patient_tracker/utils/dates.dart';

void main() {
  test('times are shown on the 12-hour clock with AM/PM', () {
    L10n.use('en');
    expect(Dates.clock(0, 0), '12:00 AM');
    expect(Dates.clock(9, 30), '9:30 AM');
    expect(Dates.clock(12, 0), '12:00 PM');
    expect(Dates.clock(17, 0), '5:00 PM');
    expect(Dates.clock(23, 0), '11:00 PM');
    expect(Dates.time(DateTime(2026, 11, 30, 22, 30)), '10:30 PM');
  });

  test('in Urdu the time stays one left-to-right piece', () {
    L10n.use('ur');
    expect(Dates.clock(17, 0), '⁦5:00 PM⁩');
    L10n.use('en');
  });
}
