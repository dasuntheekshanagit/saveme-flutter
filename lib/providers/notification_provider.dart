import 'package:flutter/material.dart';
import 'package:savesrilanka_flutter/models/notification.dart' as notif_model; // Added alias
import 'package:savesrilanka_flutter/services/api_service.dart';

class NotificationProvider with ChangeNotifier {
  List<notif_model.Notification> _notifications = []; // Used alias
  bool _isLoading = false;
  String? _errorMessage;

  List<notif_model.Notification> get notifications => _notifications; // Used alias
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  NotificationProvider() {
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _notifications = await ApiService().fetchNotifications();
    } catch (e) {
      _errorMessage = e.toString();
      print('Error fetching notifications: $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addNotification(notif_model.Notification notification) async { // Used alias
    try {
      await ApiService().createNotification(notification);
      await fetchNotifications(); // Refresh list after adding
    } catch (e) {
      _errorMessage = e.toString();
      print('Error adding notification: $_errorMessage');
    } finally {
      notifyListeners();
    }
  }

  // Removed the unused updateNotification method
  /*
  Future<void> updateNotification(notif_model.Notification notification) async {
    try {
      await ApiService().updateNotification(notification);
      await fetchNotifications(); // Refresh list after updating
    } catch (e) {
      _errorMessage = e.toString();
      print('Error updating notification: $_errorMessage');
    } finally {
      notifyListeners();
    }
  }
  */
}
