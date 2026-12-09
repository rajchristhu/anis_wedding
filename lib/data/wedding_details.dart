/// Every fact shown on the invitation, taken from the current (red) wedding
/// website. Edit this file to change names, dates, times or venues.
library;

/// One family block shown above the couple's names.
class Family {
  /// Creates a family block.
  const Family({
    required this.parents,
    required this.father,
    required this.mother,
    required this.place,
  });

  /// Honorific line, e.g. "Mr. & Mrs.".
  final String parents;

  /// Father's name.
  final String father;

  /// Mother's name.
  final String mother;

  /// Home town of the family.
  final String place;
}

/// One celebration (reception or wedding).
class WeddingEvent {
  /// Creates an event.
  const WeddingEvent({
    required this.title,
    required this.subtitle,
    required this.startUtc,
    required this.endUtc,
    required this.timeLabel,
    required this.weekday,
    required this.venue,
    required this.address,
    required this.mapsQuery,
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

  /// Local start time as printed on the invitation.
  final String timeLabel;

  /// Local weekday name.
  final String weekday;

  /// Venue name.
  final String venue;

  /// Town and district of the venue.
  final String address;

  /// Text searched on Google Maps for directions.
  final String mapsQuery;

  /// Which icon and accent the card uses.
  final EventKind kind;

  /// Local (IST) calendar day of the event.
  DateTime get localDate => startUtc.add(const Duration(hours: 5, minutes: 30));
}

/// The two kinds of celebration.
enum EventKind {
  /// Evening reception.
  reception,

  /// Church wedding ceremony.
  wedding,
}

/// All details of Anish & Mejo's wedding.
abstract final class Wedding {
  /// Short groom name.
  static const String groomShort = 'Anish';

  /// Short bride name.
  static const String brideShort = 'Mejo';

  /// Full groom name.
  static const String groomFull = 'Anish Nishan Vins';

  /// Full bride name.
  static const String brideFull = 'Pishalin Mejo';

  /// Groom's family.
  static const Family groomFamily = Family(
    parents: 'Mr. & Mrs.',
    father: 'Thomas',
    mother: 'Sahaya Sumathi',
    place: 'Kadiapattanam, Kanyakumari, India',
  );

  /// Bride's family.
  static const Family brideFamily = Family(
    parents: 'Mr. & Mrs.',
    father: 'Johnson',
    mother: 'George Mary',
    place: 'Chinnavilai, Kanyakumari, India',
  );

  /// Groom's reception, 23 December 2026, 7:00 PM IST.
  static final WeddingEvent reception = WeddingEvent(
    title: "Groom's Reception",
    subtitle: 'An evening of love, music & feasting',
    startUtc: DateTime.utc(2026, 12, 23, 13, 30),
    endUtc: DateTime.utc(2026, 12, 23, 16, 30),
    timeLabel: '7:00 PM',
    weekday: 'Wednesday',
    venue: "St. Peter's Hall",
    address: 'Kadiapattanam, Kanyakumari, India',
    mapsQuery: "St. Peter's Hall, Kadiapattanam, Kanyakumari",
    kind: EventKind.reception,
  );

  /// Holy matrimony, 24 December 2026, 10:00 AM IST.
  static final WeddingEvent wedding = WeddingEvent(
    title: 'Wedding Celebration',
    subtitle: 'Holy Matrimony',
    startUtc: DateTime.utc(2026, 12, 24, 4, 30),
    endUtc: DateTime.utc(2026, 12, 24, 7, 30),
    timeLabel: '10:00 AM',
    weekday: 'Thursday',
    venue: "St. Antony's Church",
    address: 'Chinnavilai, Kanyakumari, India',
    mapsQuery: "St. Antony's Church, Chinnavilai, Kanyakumari",
    kind: EventKind.wedding,
  );

  /// Events in the order they happen.
  static final List<WeddingEvent> events = [reception, wedding];

  /// The moment the countdown runs to.
  static DateTime get weddingMomentUtc => wedding.startUtc;

  /// Closing line from the original invitation.
  static const String presenceLine =
      'Your presence would be the greatest gift we could receive!';
}
