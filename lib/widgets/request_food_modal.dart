import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:savesrilanka_flutter/models/contact.dart';
import 'package:savesrilanka_flutter/models/location.dart';
import 'package:savesrilanka_flutter/models/notification.dart' as notif_model;
import 'package:savesrilanka_flutter/providers/notification_provider.dart';

class RequestFoodModal extends StatefulWidget {
  final LatLng? initialLocation;
  final VoidCallback onClose; // Changed to VoidCallback

  const RequestFoodModal({super.key, this.initialLocation, required this.onClose});

  @override
  State<RequestFoodModal> createState() => _RequestFoodModalState();
}

class _RequestFoodModalState extends State<RequestFoodModal> {
  final _formKey = GlobalKey<FormState>();
  String _reporterName = '';
  String _telephoneNumbers = '';
  double? _latitude;
  double? _longitude;
  String _locationDescription = '';
  int _affectedPeople = 0;
  String _comments = '';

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
      incidentType: 'food_request',
      severity: 'LOW', // Default for food requests
      roadBlocked: false,
      incidentTime: DateTime.now(),
      affectedPeople: _affectedPeople,
      affectedChildren: 0,
      affectedAdults: 0,
      affectedInjured: 0,
      comments: _comments,
    );

    try {
      await Provider.of<NotificationProvider>(context, listen: false)
          .addNotification(newNotification);
      widget.onClose();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit food request: $e')),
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
                    'Request Food Supplies',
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
              TextFormField(
                decoration: const InputDecoration(labelText: 'Number of People Needing Food'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter number of people';
                  }
                  return null;
                },
                onSaved: (value) {
                  _affectedPeople = int.tryParse(value!) ?? 0;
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
                decoration: const InputDecoration(labelText: 'Contact Number'),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact number';
                  }
                  return null;
                },
                onSaved: (value) {
                  _telephoneNumbers = value ?? '';
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Additional details (e.g., need baby food)'),
                maxLines: 3,
                onSaved: (value) {
                  _comments = value ?? '';
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Submit Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
