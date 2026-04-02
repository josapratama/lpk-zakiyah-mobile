import 'package:flutter/material.dart';

class ScheduleItem {
  final String subject;
  final String instructor;
  final String room;
  final String startTime;
  final String endTime;
  final Color color;

  const ScheduleItem({
    required this.subject,
    required this.instructor,
    required this.room,
    required this.startTime,
    required this.endTime,
    required this.color,
  });
}
