import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:savesrilanka_flutter/providers/notification_provider.dart';
import 'package:savesrilanka_flutter/widgets/app_drawer.dart';
import 'package:savesrilanka_flutter/widgets/notification_card.dart';
import 'package:savesrilanka_flutter/models/notification.dart' as notif_model; // Added alias

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _selectedSeverity = 'HIGH'; // Default filter
  String _selectedType = '';
  String _searchLocation = '';

  @override
  void initState() {
    super.initState();
    Provider.of<NotificationProvider>(context, listen: false).fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = Provider.of<NotificationProvider>(context);
    final notifications = notificationProvider.notifications.where((notif_model.Notification n) => n.isOpen).toList(); // Used alias and explicit type

    final filteredNotifications = notifications.where((notif_model.Notification notification) { // Used alias and explicit type
      final severityMatch = _selectedSeverity.isEmpty ||
          notification.severity == _selectedSeverity ||
          (_selectedSeverity == 'HIGH' && notification.severity == 'CRITICAL');
      final typeMatch = _selectedType.isEmpty || notification.incidentType == _selectedType;
      final locationMatch = _searchLocation.isEmpty ||
          notification.locationDescription
              .toLowerCase()
              .contains(_searchLocation.toLowerCase());
      return severityMatch && typeMatch && locationMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Incident Alerts'),
      ),
      drawer: AppDrawer(),
      body: Column(
        children: [
          _buildFilterBar(),
          notificationProvider.isLoading
              ? const Expanded(child: Center(child: CircularProgressIndicator()))
              : notificationProvider.errorMessage != null
                  ? Expanded(child: Center(child: Text('Error: ${notificationProvider.errorMessage}')))
                  : Expanded(
                      child: filteredNotifications.isEmpty
                          ? const Center(child: Text('No alerts match the current filters.'))
                          : ListView.builder(
                              itemCount: filteredNotifications.length,
                              itemBuilder: (ctx, i) => NotificationCard(
                                notification: filteredNotifications[i],
                                onUpdate: notificationProvider.fetchNotifications,
                              ),
                            ),
                    ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              labelText: 'Search by location',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _searchLocation = value;
              });
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedSeverity,
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: '', child: Text('All Severities')),
                    DropdownMenuItem(value: 'CRITICAL', child: Text('Critical')),
                    DropdownMenuItem(value: 'HIGH', child: Text('High')),
                    DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                    DropdownMenuItem(value: 'LOW', child: Text('Low')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedSeverity = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: '', child: Text('All Types')),
                    DropdownMenuItem(value: 'flood', child: Text('Flood')),
                    DropdownMenuItem(value: 'landslide', child: Text('Landslide')),
                    DropdownMenuItem(value: 'traped', child: Text('Trapped')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value!;
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
