import 'package:anis_wedding/data/wedding_details.dart';
import 'package:anis_wedding/services/links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('events are in IST order with the right local days', () {
    expect(Wedding.betrothal.localDate.day, 17);
    expect(Wedding.betrothal.weekday, 'Wednesday');
    expect(Wedding.wedding.localDate.day, 18);
    expect(Wedding.wedding.weekday, 'Thursday');
    expect(Wedding.wedding.dateLong, '18 February 2027');
    expect(Wedding.dateDots, '18 · 02 · 2027');
    expect(
      Wedding.betrothal.startUtc.isBefore(Wedding.wedding.startUtc),
      isTrue,
    );
  });

  test('betrothal is at 7:34 PM IST', () {
    expect(
      Links.calendar(Wedding.betrothal).queryParameters['dates'],
      startsWith('20270217T140400Z/'),
    );
  });

  test('wedding calendar link is 8:30-9:30 AM IST at the mandapam', () {
    final uri = Links.calendar(Wedding.wedding);
    expect(uri.queryParameters['dates'], '20270218T030000Z/20270218T040000Z');
    expect(uri.queryParameters['location'], contains('Kumarasamy Raja'));
  });

  test('directions open the shared Google Maps link', () {
    expect(
      Links.directions(Wedding.wedding).toString(),
      'https://maps.app.goo.gl/AbXaG2EaC6pzvTV57',
    );
  });
}
