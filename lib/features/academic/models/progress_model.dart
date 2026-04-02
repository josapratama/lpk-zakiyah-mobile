import 'package:flutter/material.dart';

class SubjectProgress {
  final String name;
  final double progress;
  final Color color;
  final IconData icon;

  const SubjectProgress(this.name, this.progress, this.color, this.icon);
}

class ActivityItem {
  final String title;
  final String time;
  final IconData icon;
  final Color color;

  const ActivityItem(this.title, this.time, this.icon, this.color);
}

class TargetItem {
  final String label;
  final double value;
  final Color color;

  const TargetItem(this.label, this.value, this.color);
}
