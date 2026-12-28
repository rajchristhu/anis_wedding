/// Every fact shown on the invitation. Edit this file to change names,
/// dates, times or venues.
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

/// One celebration (reception or wedding).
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
    required this.mapsQuery,
    required this.kind,
    this.followedBy = '',
  });

  /// Heading of the event card.
  final String title;

  /// Short line under the heading.
  final String subtitle;

  /// Start instant in UTC (India is UTC+05:30). For an event without a
  /// time, the start of its day in India.
  final DateTime startUtc;

  /// End instant in UTC, used for calendar entries.
  final DateTime endUtc;

  /// Local time as printed on the invitation; empty when the invitation
  /// gives no time (the calendar entry is then all-day).
  final String timeLabel;

  /// Venue name.
  final String venue;

  /// Town of the venue.
  final String address;

  /// Text searched on Google Maps for directions.
  final String mapsQuery;

  /// Which icon and accent the card uses.
  final EventKind kind;

  /// Second venue that follows the ceremony; may be empty.
  final String followedBy;

  /// Whether the invitation gives a time for this event.
  bool get hasTime => timeLabel.isNotEmpty;

  /// Local (IST) calendar day of the event.
  DateTime get localDate => startUtc.add(const Duration(hours: 5, minutes: 30));

  /// Local weekday name, e.g. "Monday".
  String get weekday => Wedding.weekdays[localDate.weekday - 1];

  /// "4 January 2027".
  String get dateLong =>
      '${localDate.day} ${Wedding.months[localDate.month - 1]} '
      '${localDate.year}';

  /// "Monday · 4 January 2027", with the time when there is one.
  String get dateLine =>
      [weekday, dateLong, if (hasTime) timeLabel].join(' · ');
}

/// The two kinds of celebration.
enum EventKind {
  /// Evening reception.
  reception,

  /// Church wedding ceremony.
  wedding,
}

/// All details of Renish & Sheena's wedding.
abstract final class Wedding {
  /// Short groom name.
  static const String groomShort = 'Renish';

  /// Short bride name.
  static const String brideShort = 'Sheena';

  /// Full groom name.
  static const String groomFull = 'Renish';

  /// Full bride name.
  static const String brideFull = 'Sheena';

  /// Honorific above the groom's name; empty for none.
  static const String groomTitle = '';

  /// Honorific above the bride's name; empty for none.
  static const String brideTitle = '';

  /// Groom's degree; empty for none.
  static const String groomDegree = '';

  /// Bride's degree; empty for none.
  static const String brideDegree = '';

  /// Seal monogram.
  static const String monogram = 'R&S';

  /// Groom's family; null hides the parents block.
  static const Family? groomFamily = null;

  /// Bride's family; null hides the parents block.
  static const Family? brideFamily = null;

  /// Reception, Sunday 3 January 2027, 4:00 PM IST onwards.
  static final WeddingEvent reception = WeddingEvent(
    title: 'Reception',
    subtitle: 'An evening of love, music & feast',
    startUtc: DateTime.utc(2027, 1, 3, 10, 30),
    endUtc: DateTime.utc(2027, 1, 3, 14, 30),
    timeLabel: '4:00 PM onwards',
    venue: 'St. Peter Auditorium',
    address: 'Kadiapattanam',
    mapsQuery: 'St. Peter Auditorium, Kadiapattanam, Kanyakumari',
    kind: EventKind.reception,
  );

  /// Holy matrimony, Monday 4 January 2027. The invitation gives no time,
  /// so it starts at the beginning of the day in India and is all-day in
  /// calendars; set [WeddingEvent.timeLabel] and the UTC times to add one.
  static final WeddingEvent wedding = WeddingEvent(
    title: 'Wedding',
    subtitle: 'Holy Matrimony',
    startUtc: DateTime.utc(2027, 1, 3, 18, 30),
    endUtc: DateTime.utc(2027, 1, 4, 18, 30),
    timeLabel: '',
    venue: 'St. Ignatius Church',
    address: 'Kurumbanai',
    mapsQuery: 'St. Ignatius Church, Kurumbanai, Kanyakumari',
    kind: EventKind.wedding,
    followedBy: 'St. Ignatius Auditorium',
  );

  /// Events in the order they happen.
  static final List<WeddingEvent> events = [reception, wedding];

  /// The moment the countdown runs to.
  static DateTime get weddingMomentUtc => wedding.startUtc;

  /// Invitation line above the couple's names.
  static const String inviteLine =
      'With joy in our hearts, we invite you\n'
      'to celebrate the marriage of';

  /// Closing line.
  static const String presenceLine =
      'Your presence and blessings would be the greatest gift for us!';

  /// "With best compliments from" names; empty hides the block.
  static const List<String> compliments = [];

  /// Hashtag shown in the footer.
  static const String hashtag = '#RenishWedsSheena';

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
