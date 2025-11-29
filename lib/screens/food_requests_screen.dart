import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:savesrilanka_flutter/providers/notification_provider.dart';
import 'package:savesrilanka_flutter/widgets/app_drawer.dart';
import 'package:savesrilanka_flutter/widgets/notification_card.dart'; // Reusing notification card for display
import 'package:savesrilanka_flutter/models/notification.dart' as notif_model; // Added alias

class FoodRequestsScreen extends StatefulWidget {
  const FoodRequestsScreen({super.key});

  @override
  State<FoodRequestsScreen> createState() => _FoodRequestsScreenState();
}

class _FoodRequestsScreenState extends State<FoodRequestsScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<NotificationProvider>(context, listen: false).fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = Provider.of<NotificationProvider>(context);
    final foodRequests = notificationProvider.notifications
        .where((notif_model.Notification n) => n.isOpen && n.incidentType == 'food_request') // Used alias and explicit type
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Food Requests'),
      ),
      drawer: AppDrawer(),
      body: notificationProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notificationProvider.errorMessage != null
              ? Center(child: Text('Error: ${notificationProvider.errorMessage}'))
              : foodRequests.isEmpty
                  ? const Center(child: Text('No active food requests.'))
                  : ListView.builder(
                      itemCount: foodRequests.length,
                      itemBuilder: (ctx, i) => NotificationCard(
                        notification: foodRequests[i],
                        onUpdate: notificationProvider.fetchNotifications,
                      ),
                    ),
    );
  }
}
