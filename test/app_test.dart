import 'package:anis_wedding/data/wedding_details.dart';
import 'package:anis_wedding/services/links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('events are in IST order with the right local days', () {
    expect(Wedding.reception.localDate.day, 23);
    expect(Wedding.wedding.localDate.day, 24);
    expect(
      Wedding.reception.startUtc.isBefore(Wedding.wedding.startUtc),
      isTrue,
    );
  });

  test('calendar link carries UTC times and venue', () {
    final uri = Links.calendar(Wedding.wedding);
    expect(uri.queryParameters['dates'], '20261224T043000Z/20261224T073000Z');
    expect(uri.queryParameters['location'], contains("St. Antony's Church"));
  });
}
