import 'package:url_launcher/url_launcher.dart';

import '../data/wedding_details.dart';

/// Builds and opens outside links: maps, calendars and WhatsApp.
abstract final class Links {
  /// Google Maps search for the event venue.
  static Uri directions(WeddingEvent event) => Uri.https(
    'www.google.com',
    '/maps/search/',
    {'api': '1', 'query': event.mapsQuery},
  );

  /// Google Calendar "add event" page pre-filled with the event.
  static Uri calendar(WeddingEvent event) {
    String stamp(DateTime d) =>
        '${d.year}${_two(d.month)}${_two(d.day)}T${_two(d.hour)}${_two(d.minute)}00Z';
    // All-day entries use local dates without a time.
    String day(DateTime d) => '${d.year}${_two(d.month)}${_two(d.day)}';
    return Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': '${event.title} · ${Wedding.groomShort} & ${Wedding.brideShort}',
      'dates': event.hasTime
          ? '${stamp(event.startUtc)}/${stamp(event.endUtc)}'
          : '${day(event.localDate)}/'
                '${day(event.localDate.add(const Duration(days: 1)))}',
      'details':
          'You are warmly invited to celebrate with '
          '${Wedding.groomFull} & ${Wedding.brideFull}.',
      'location': '${event.venue}, ${event.address}',
    });
  }

  /// WhatsApp share sheet with [text] pre-filled.
  static Uri whatsApp(String text) => Uri.https('wa.me', '/', {'text': text});

  /// Opens [uri] in a new tab.
  static Future<void> open(Uri uri) async {
    await launchUrl(uri, webOnlyWindowName: '_blank');
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}
