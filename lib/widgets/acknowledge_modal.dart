import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:savesrilanka_flutter/models/notification.dart' as notif_model;
import 'package:savesrilanka_flutter/providers/notification_provider.dart';
import 'package:intl/intl.dart';
import 'package:savesrilanka_flutter/services/api_service.dart'; // Added import

class AcknowledgeModal extends StatefulWidget {
  final notif_model.Notification notification;
  final VoidCallback onClose; // Changed to VoidCallback

  const AcknowledgeModal({super.key, required this.notification, required this.onClose});

  @override
  State<AcknowledgeModal> createState() => _AcknowledgeModalState();
}

class _AcknowledgeModalState extends State<AcknowledgeModal> {
  final _phoneNumberController = TextEditingController();

  Future<void> _handleVote(String voteType) async {
    try {
      await Provider.of<NotificationProvider>(context, listen: false)
          .updateNotification(
        await ApiService().voteNotification(widget.notification.id!, voteType),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vote submitted!')),
      );
      widget.onClose();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit vote: $e')),
      );
    }
  }

  Future<void> _handleAcknowledge() async {
    if (_phoneNumberController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your phone number.')),
      );
      return;
    }
    try {
      await Provider.of<NotificationProvider>(context, listen: false)
          .updateNotification(
        await ApiService().acknowledgeNotification(
            widget.notification.id!, _phoneNumberController.text),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You have acknowledged this alert.')),
      );
      widget.onClose();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to acknowledge: $e')),
      );
    }
  }

  Future<void> _handleCloseAlert() async {
    try {
      await Provider.of<NotificationProvider>(context, listen: false)
          .updateNotification(
        await ApiService().closeNotification(widget.notification.id!),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Alert closed successfully.')),
      );
      widget.onClose();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to close alert: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.only(
          top: 16,
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.notification.locationDescription,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: widget.onClose,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Severity: ${widget.notification.severity}'),
            Text('Status: ${widget.notification.isOpen ? 'Open' : 'Closed'}'),
            Text('Comments: ${widget.notification.comments}'),
            Text('Reported By: ${widget.notification.reporterName}'),
            if (widget.notification.reporterContacts != null &&
                widget.notification.reporterContacts!.isNotEmpty)
              Text(
                  'Reporter Contacts: ${widget.notification.reporterContacts!.map((c) => c.phoneNumber).join(', ')}'),
            Text('True Reports: ${widget.notification.trueReports}'),
            Text('Spam Reports: ${widget.notification.spamReports}'),
            Text(
                'Reported At: ${DateFormat.yMd().add_jm().format(widget.notification.incidentTime)}'),
            if (widget.notification.photos != null &&
                widget.notification.photos!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text('Photos:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.notification.photos!.length,
                      itemBuilder: (ctx, i) => Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Image.network(
                          'http://10.0.2.2:8080${widget.notification.photos![i].url}', // TODO: Use dynamic base URL
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            if (widget.notification.acknowledgements != null &&
                widget.notification.acknowledgements!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text('Responded People:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: widget.notification.acknowledgements!
                        .map((ack) => Chip(label: Text(ack.phoneNumber)))
                        .toList(),
                  ),
                ],
              ),
            if (widget.notification.isOpen) ...[
              const SizedBox(height: 16),
              const Text('Is this report accurate?',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleVote('vote-true'),
                      icon: const Icon(Icons.thumb_up),
                      label: const Text('True'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleVote('vote-spam'),
                      icon: const Icon(Icons.thumb_down),
                      label: const Text('Spam'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Acknowledge / Respond',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phoneNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Your Phone Number',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _handleAcknowledge,
                    child: const Text('Acknowledge'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _handleCloseAlert,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text('Mark as Resolved'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
