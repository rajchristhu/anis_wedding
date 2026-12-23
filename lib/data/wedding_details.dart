/// Every fact shown on the invitation, taken from the printed invitation
/// card. Edit this file to change names, dates, times or venues.
library;

/// One family block shown above the couple's names.
class Family {
  /// Creates a family block.
  const Family({
    required this.father,
    required this.mother,
    this.fatherNote = '',
    this.motherNote = '',
  });

  /// Father's name with honorific, e.g. "Mr. T. Ramasamy".
  final String father;

  /// Mother's name with honorific.
  final String mother;

  /// Small line under the father's name (degrees, "Late"); may be empty.
  final String fatherNote;

  /// Small line under the mother's name; may be empty.
  final String motherNote;
}

/// One celebration (betrothal or wedding).
class WeddingEvent {
  /// Creates an event.
  const WeddingEvent({
    required this.title,
    required this.subtitle,
    required this.startUtc,
    required this.endUtc,
    required this.timeLabel,
    required this.venue,
    required this.address,
    required this.mapsUrl,
    required this.kind,
  });

  /// Heading of the event card.
  final String title;

  /// Short line under the heading.
  final String subtitle;

  /// Start instant in UTC (India is UTC+05:30).
  final DateTime startUtc;

  /// End instant in UTC, used for calendar entries.
  final DateTime endUtc;

  /// Local time as printed on the invitation.
  final String timeLabel;

  /// Venue name.
  final String venue;

  /// Landmark and town of the venue.
  final String address;

  /// Google Maps link of the venue.
  final String mapsUrl;

  /// Which icon and accent the card uses.
  final EventKind kind;

  /// Local (IST) calendar day of the event.
  DateTime get localDate => startUtc.add(const Duration(hours: 5, minutes: 30));

  /// Local weekday name, e.g. "Thursday".
  String get weekday => Wedding.weekdays[localDate.weekday - 1];

  /// "18 February 2027".
  String get dateLong =>
      '${localDate.day} ${Wedding.months[localDate.month - 1]} '
      '${localDate.year}';
}

/// The two kinds of celebration.
enum EventKind {
  /// Evening betrothal (engagement).
  betrothal,

  /// Wedding ceremony (muhurtham).
  wedding,
}

/// All details of Venkatesh & Shynica's wedding.
abstract final class Wedding {
  /// Short groom name.
  static const String groomShort = 'Venkatesh';

  /// Short bride name.
  static const String brideShort = 'Shynica';

  /// Full groom name.
  static const String groomFull = 'R. Venkatesh';

  /// Full bride name.
  static const String brideFull = 'H. Shynica';

  /// Honorific before the groom's name.
  static const String groomTitle = 'Selvan';

  /// Honorific before the bride's name.
  static const String brideTitle = 'Selvi';

  /// Groom's degree.
  static const String groomDegree = 'B.E';

  /// Bride's degrees.
  static const String brideDegree = 'B.C.A., LL.B (Hons), M.B.A';

  /// Seal monogram.
  static const String monogram = 'V&S';

  /// Groom's family.
  static const Family groomFamily = Family(
    father: 'Mr. T. Ramasamy',
    fatherNote: '(Late)',
    mother: 'Mrs. R. Janaki',
  );

  /// Bride's family.
  static const Family brideFamily = Family(
    father: 'Mr. C. Haribalakrishnan',
    fatherNote: 'M.Com, B.L (Advocate)',
    mother: 'Mrs. H. Vimala',
    motherNote: 'M.A',
  );

  static const String _venue = 'P.S. Kumarasamy Raja Thirumana Mandapam';
  static const String _address = 'Near Sokkar Kovil, Rajapalayam';
  static const String _maps = 'https://maps.app.goo.gl/AbXaG2EaC6pzvTV57';

  /// Betrothal, Wednesday 17 February 2027, 7:34 PM IST onwards.
  static final WeddingEvent betrothal = WeddingEvent(
    title: 'Betrothal',
    subtitle: 'An evening of blessings',
    startUtc: DateTime.utc(2027, 2, 17, 14, 4),
    endUtc: DateTime.utc(2027, 2, 17, 16, 30),
    timeLabel: '7:34 PM onwards',
    venue: _venue,
    address: _address,
    mapsUrl: _maps,
    kind: EventKind.betrothal,
  );

  /// Wedding, Thursday 18 February 2027, 8:30 – 9:30 AM IST.
  static final WeddingEvent wedding = WeddingEvent(
    title: 'Wedding',
    subtitle: 'Muhurtham',
    startUtc: DateTime.utc(2027, 2, 18, 3),
    endUtc: DateTime.utc(2027, 2, 18, 4),
    timeLabel: '8:30 AM – 9:30 AM',
    venue: _venue,
    address: _address,
    mapsUrl: _maps,
    kind: EventKind.wedding,
  );

  /// Events in the order they happen.
  static final List<WeddingEvent> events = [betrothal, wedding];

  /// The moment the countdown runs to.
  static DateTime get weddingMomentUtc => wedding.startUtc;

  /// Invitation line from the printed card.
  static const String inviteLine =
      'Solicit your gracious presence and blessings\n'
      'on the occasion of the marriage of';

  /// Closing line.
  static const String presenceLine =
      'Your presence and blessings would be the greatest gift for us!';

  /// "With best compliments from" names.
  static const List<String> compliments = ['Relatives & Friends', 'Milo'];

  /// Hashtag shown in the footer.
  static const String hashtag = '#VenkateshWedsShynica';

  /// English month names.
  static const List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// English weekday names, Monday first.
  static const List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// "18 · 02 · 2027".
  static String get dateDots {
    final d = wedding.localDate;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)} · ${two(d.month)} · ${d.year}';
  }
}
