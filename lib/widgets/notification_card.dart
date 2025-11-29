import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:savesrilanka_flutter/models/notification.dart' as notif_model; // Added alias
import 'package:savesrilanka_flutter/widgets/acknowledge_modal.dart';

class NotificationCard extends StatelessWidget {
  final notif_model.Notification notification; // Used alias
  final Function onUpdate;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: InkWell(
        onTap: () {
          _showAcknowledgeModal(context);
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.locationDescription,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Reported: ${DateFormat.yMd().add_jm().format(notification.incidentTime)}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildStatusChip(notification.severity, _getSeverityColor(notification.severity)),
                  const SizedBox(width: 8),
                  _buildStatusChip(notification.incidentType.replaceAll('_', ' '), Colors.blueGrey),
                ],
              ),
              const SizedBox(height: 8),
              Text(notification.comments),
              if (notification.reporterContacts != null && notification.reporterContacts!.isNotEmpty)
                Text('Reporter: ${notification.reporterName} (${notification.reporterContacts!.first.phoneNumber})'),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('True: ${notification.trueReports}', style: const TextStyle(color: Colors.green)),
                  Text('Spam: ${notification.spamReports}', style: const TextStyle(color: Colors.red)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String text, Color color) {
    return Chip(
      label: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'CRITICAL':
        return Colors.red;
      case 'HIGH':
        return Colors.orange;
      case 'MEDIUM':
        return Colors.yellow.shade800;
      case 'LOW':
      default:
        return Colors.green;
    }
  }

  void _showAcknowledgeModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => AcknowledgeModal(
        notification: notification,
        onClose: onUpdate,
      ),
    );
  }
}
