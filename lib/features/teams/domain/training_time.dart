import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TrainingTime {
  const TrainingTime({
    required this.id,
    required this.teamId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String teamId;
  final int dayOfWeek; // 1 = Monday, 7 = Sunday
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String location;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  static const Map<int, String> dayNamesEn = {
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    7: 'Sunday',
  };

  static const Map<int, String> dayNamesDe = {
    1: 'Montag',
    2: 'Dienstag',
    3: 'Mittwoch',
    4: 'Donnerstag',
    5: 'Freitag',
    6: 'Samstag',
    7: 'Sonntag',
  };

  String getDayName(String locale) {
    return locale == 'de' ? dayNamesDe[dayOfWeek]! : dayNamesEn[dayOfWeek]!;
  }

  String get startTimeString => _formatTime(startTime);
  String get endTimeString => _formatTime(endTime);

  static String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static TimeOfDay _parseTime(Object? raw) {
    final parts = (raw is String ? raw : '').split(':');
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null &&
          minute != null &&
          hour >= 0 &&
          hour < 24 &&
          minute >= 0 &&
          minute < 60) {
        return TimeOfDay(hour: hour, minute: minute);
      }
    }
    return const TimeOfDay(hour: 0, minute: 0);
  }

  factory TrainingTime.fromJson(Map<String, dynamic> json, String id) {
    return TrainingTime(
      id: id,
      teamId: (json['teamId'] as String?)?.trim() ?? '',
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 1,
      startTime: _parseTime(json['startTime']),
      endTime: _parseTime(json['endTime']),
      location: (json['location'] as String?)?.trim() ?? '',
      notes: (json['notes'] as String?)?.trim() ?? '',
      createdAt: (json['createdAt'] is Timestamp)
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: (json['updatedAt'] is Timestamp)
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teamId': teamId,
      'dayOfWeek': dayOfWeek,
      'startTime': startTimeString,
      'endTime': endTimeString,
      'location': location,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  TrainingTime copyWith({
    String? id,
    String? teamId,
    int? dayOfWeek,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? location,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TrainingTime(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isValid {
    if (teamId.trim().isEmpty) return false;
    if (dayOfWeek < 1 || dayOfWeek > 7) return false;
    final loc = location.trim();
    if (loc.length < 2 || loc.length > 120) return false; // wie in den Rules
    if (notes.length > 500) return false;
    return true;
  }
}