import 'package:flutter/material.dart';

class NotificationProvider with ChangeNotifier {
  List<String> _notifications = [];

  List<String> get notifications => _notifications;

  // Menambah notifikasi baru
  void addNotification(String notification) {
    _notifications.add(notification);
    notifyListeners(); // Memberitahu listener bahwa data telah berubah
  }
}
