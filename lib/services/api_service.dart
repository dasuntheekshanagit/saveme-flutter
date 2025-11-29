import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:savesrilanka_flutter/models/notification.dart';
import 'package:savesrilanka_flutter/models/summary.dart';

class ApiService {
  // TODO: Replace with your actual backend URL
  final String _baseUrl = 'https://savesrilanka.ignorelist.com/api'; // For Android emulator, use 10.0.2.2

  Future<List<Notification>> fetchNotifications() async {
    final response = await http.get(Uri.parse('$_baseUrl/notifications'));

    if (response.statusCode == 200) {
      Iterable l = json.decode(response.body);
      return List<Notification>.from(l.map((model) => Notification.fromJson(model)));
    } else {
      throw Exception('Failed to load notifications');
    }
  }

  Future<Notification> createNotification(Notification notification) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/notifications'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(notification.toJson()),
    );

    if (response.statusCode == 200) {
      return Notification.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create notification');
    }
  }

  Future<Notification> voteNotification(int id, String voteType) async {
    final response = await http.post(Uri.parse('$_baseUrl/notifications/$id/$voteType'));

    if (response.statusCode == 200) {
      return Notification.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to vote notification');
    }
  }

  Future<Notification> acknowledgeNotification(int id, String phoneNumber) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/notifications/$id/acknowledge'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'phoneNumber': phoneNumber}),
    );

    if (response.statusCode == 200) {
      return Notification.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to acknowledge notification');
    }
  }

  Future<Notification> closeNotification(int id) async {
    final response = await http.post(Uri.parse('$_baseUrl/notifications/$id/close'));

    if (response.statusCode == 200) {
      return Notification.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to close notification');
    }
  }

  Future<Summary> fetchSummary() async {
    final response = await http.get(Uri.parse('$_baseUrl/notifications/summary'));

    if (response.statusCode == 200) {
      return Summary.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load summary');
    }
  }
}
