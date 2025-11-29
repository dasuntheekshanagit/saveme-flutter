import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:savesrilanka_flutter/models/contact.dart';
import 'package:savesrilanka_flutter/models/location.dart';
import 'package:savesrilanka_flutter/models/notification.dart' as notif_model;
import 'package:savesrilanka_flutter/providers/notification_provider.dart';

class AddAlertModal extends StatefulWidget {
  final LatLng? initialLocation;
  final VoidCallback onClose; // Changed to VoidCallback

  const AddAlertModal({super.key, this.initialLocation, required this.onClose});

  @override
  State<AddAlertModal> createState() => _AddAlertModalState();
}

class _AddAlertModalState extends State<AddAlertModal> {
  final _formKey = GlobalKey<FormState>();
  String _reporterName = '';
  String _telephoneNumbers = '';
  double? _latitude;
  double? _longitude;
  String _severity = 'LOW';
  bool _isRoadBlocked = false;
  String _locationDescription = '';
  int _affectedPeople = 0;
  int _affectedChildren = 0;
  int _affectedAdults = 0;
  int _affectedInjured = 0;
  String _comments = '';
  double? _waterLevel;
  String _incidentType = 'other';

  @override
  void initState() {
    super.initState();
    if (widget.initialLocation != null) {
      _latitude = widget.initialLocation!.latitude;
      _longitude = widget.initialLocation!.longitude;
    }
  }

  Future<void> _useMyLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting location: $e')),
      );
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a location.')),
      );
      return;
    }

    final newNotification = notif_model.Notification(
      reporterName: _reporterName,
      reporterContacts: _telephoneNumbers.split(',').map((e) => Contact(phoneNumber: e.trim())).toList(),
      location: Location(latitude: _latitude!, longitude: _longitude!),
      locationDescription: _locationDescription,
      incidentType: _incidentType,
      severity: _severity,
      roadBlocked: _isRoadBlocked,
      incidentTime: DateTime.now(),
      affectedPeople: _affectedPeople,
      affectedChildren: _affectedChildren,
      affectedAdults: _affectedAdults,
      affectedInjured: _affectedInjured,
      comments: _comments,
      waterLevel: _incidentType == 'flood' ? _waterLevel : null,
    );

    try {
      await Provider.of<NotificationProvider>(context, listen: false)
          .addNotification(newNotification);
      widget.onClose();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit notification: $e')),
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
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Report a New Incident',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: widget.onClose,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _latitude?.toString(),
                decoration: const InputDecoration(labelText: 'Latitude'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter latitude';
                  }
                  return null;
                },
                onSaved: (value) {
                  _latitude = double.tryParse(value!);
                },
              ),
              TextFormField(
                initialValue: _longitude?.toString(),
                decoration: const InputDecoration(labelText: 'Longitude'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter longitude';
                  }
                  return null;
                },
                onSaved: (value) {
                  _longitude = double.tryParse(value!);
                },
              ),
              ElevatedButton(
                onPressed: _useMyLocation,
                child: const Text('Use My Location'),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Location Description'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a location description';
                  }
                  return null;
                },
                onSaved: (value) {
                  _locationDescription = value!;
                },
              ),
              DropdownButtonFormField<String>(
                value: _incidentType,
                decoration: const InputDecoration(labelText: 'Incident Type'),
                items: const [
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                  DropdownMenuItem(value: 'flood', child: Text('Flood')),
                  DropdownMenuItem(value: 'landslide', child: Text('Landslide')),
                  DropdownMenuItem(value: 'traped', child: Text('Trapped')),
                ],
                onChanged: (value) {
                  setState(() {
                    _incidentType = value!;
                  });
                },
              ),
              DropdownButtonFormField<String>(
                value: _severity,
                decoration: const InputDecoration(labelText: 'Severity'),
                items: const [
                  DropdownMenuItem(value: 'LOW', child: Text('Low')),
                  DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                  DropdownMenuItem(value: 'HIGH', child: Text('High')),
                  DropdownMenuItem(value: 'CRITICAL', child: Text('Critical')),
                ],
                onChanged: (value) {
                  setState(() {
                    _severity = value!;
                  });
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Your Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
                onSaved: (value) {
                  _reporterName = value!;
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Contact Numbers (comma-separated)'),
                keyboardType: TextInputType.phone,
                onSaved: (value) {
                  _telephoneNumbers = value ?? '';
                },
              ),
              if (_incidentType == 'flood')
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Water Level (meters)'),
                  keyboardType: TextInputType.number,
                  onSaved: (value) {
                    _waterLevel = double.tryParse(value!);
                  },
                ),
              if (_incidentType == 'traped') ...[
                const Text('Affected People:'),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Children'),
                  keyboardType: TextInputType.number,
                  onSaved: (value) {
                    _affectedChildren = int.tryParse(value!) ?? 0;
                  },
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Adults'),
                  keyboardType: TextInputType.number,
                  onSaved: (value) {
                    _affectedAdults = int.tryParse(value!) ?? 0;
                  },
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Injured'),
                  keyboardType: TextInputType.number,
                  onSaved: (value) {
                    _affectedInjured = int.tryParse(value!) ?? 0;
                  },
                ),
              ],
              CheckboxListTile(
                title: const Text('Is road blocked?'),
                value: _isRoadBlocked,
                onChanged: (value) {
                  setState(() {
                    _isRoadBlocked = value!;
                  });
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Comments'),
                maxLines: 3,
                onSaved: (value) {
                  _comments = value ?? '';
                },
              ),
              // TODO: Image picker for photos
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Submit Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
