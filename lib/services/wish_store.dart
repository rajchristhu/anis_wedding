import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A guest's RSVP and wish.
class Wish {
  /// Creates a wish.
  const Wish({
    required this.name,
    required this.message,
    required this.attending,
    required this.guests,
    required this.createdAtUtc,
  });

  /// Restores a wish saved by [toJson]; returns null for malformed data.
  static Wish? fromJson(Object? json) {
    if (json is! Map<String, Object?>) {
      return null;
    }
    final name = json['name'];
    final message = json['message'];
    final attending = json['attending'];
    final guests = json['guests'];
    final created = json['createdAtUtc'];
    if (name is! String ||
        message is! String ||
        attending is! bool ||
        guests is! int ||
        created is! String) {
      return null;
    }
    final at = DateTime.tryParse(created);
    if (at == null) {
      return null;
    }
    return Wish(
      name: name,
      message: message,
      attending: attending,
      guests: guests,
      createdAtUtc: at,
    );
  }

  /// Guest name.
  final String name;

  /// Their blessing for the couple.
  final String message;

  /// Whether they will attend.
  final bool attending;

  /// Number of people coming, including the guest.
  final int guests;

  /// When the wish was written.
  final DateTime createdAtUtc;

  /// Serialises to JSON.
  Map<String, Object?> toJson() => {
    'name': name,
    'message': message,
    'attending': attending,
    'guests': guests,
    'createdAtUtc': createdAtUtc.toIso8601String(),
  };
}

/// Keeps wishes in the browser's local storage on this device.
class WishStore {
  static const _key = 'wishes_v1';

  /// Loads all saved wishes, newest first.
  Future<List<Wish>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      return [];
    }
    try {
      final list = jsonDecode(raw);
      if (list is! List<Object?>) {
        return [];
      }
      return list.map(Wish.fromJson).nonNulls.toList();
    } on FormatException {
      return [];
    }
  }

  /// Saves [wish] at the top of the list.
  Future<List<Wish>> add(Wish wish) async {
    final current = await load();
    final next = [wish, ...current];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(next.map((w) => w.toJson()).toList()),
    );
    return next;
  }
}
