import 'package:anis_wedding/data/wedding_details.dart';
import 'package:anis_wedding/services/links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('events are in IST order with the right local days', () {
    expect(Wedding.reception.localDate.day, 3);
    expect(Wedding.reception.weekday, 'Sunday');
    expect(Wedding.wedding.localDate.day, 4);
    expect(Wedding.wedding.weekday, 'Monday');
    expect(Wedding.wedding.dateLong, '4 January 2027');
    expect(Wedding.dateDots, '04 · 01 · 2027');
    expect(
      Wedding.reception.startUtc.isBefore(Wedding.wedding.startUtc),
      isTrue,
    );
  });

  test('reception is at 4:00 PM IST', () {
    expect(
      Links.calendar(Wedding.reception).queryParameters['dates'],
      '20270103T103000Z/20270103T143000Z',
    );
  });

  test('wedding has no time yet, so its calendar entry is all-day', () {
    expect(Wedding.wedding.dateLine, 'Monday · 4 January 2027');
    final uri = Links.calendar(Wedding.wedding);
    expect(uri.queryParameters['dates'], '20270104/20270105');
    expect(uri.queryParameters['location'], contains('St. Ignatius Church'));
  });
}
