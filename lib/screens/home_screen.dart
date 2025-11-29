import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:savesrilanka_flutter/providers/notification_provider.dart';
import 'package:savesrilanka_flutter/widgets/app_drawer.dart';
import 'package:savesrilanka_flutter/widgets/add_alert_modal.dart';
import 'package:savesrilanka_flutter/widgets/request_food_modal.dart';
import 'package:savesrilanka_flutter/widgets/action_choice_modal.dart';
import 'package:savesrilanka_flutter/models/notification.dart' as notif_model; // Added alias

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? mapController;
  LatLng? selectedLocation;

  @override
  void initState() {
    super.initState();
    Provider.of<NotificationProvider>(context, listen: false).fetchNotifications();
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _onMapTap(LatLng latLng) {
    setState(() {
      selectedLocation = latLng;
    });
    _showActionChoiceModal();
  }

  void _showActionChoiceModal() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ActionChoiceModal(
        onChoose: (choice) {
          Navigator.of(ctx).pop(); // Close choice modal
          if (choice == 'alert') {
            _showAddAlertModal();
          } else if (choice == 'food') {
            _showRequestFoodModal();
          }
        },
      ),
    );
  }

  void _showAddAlertModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => AddAlertModal(
        initialLocation: selectedLocation,
        onClose: () {
          Navigator.of(ctx).pop();
          Provider.of<NotificationProvider>(context, listen: false).fetchNotifications();
        },
      ),
    );
  }

  void _showRequestFoodModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => RequestFoodModal(
        initialLocation: selectedLocation,
        onClose: () {
          Navigator.of(ctx).pop();
          Provider.of<NotificationProvider>(context, listen: false).fetchNotifications();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = Provider.of<NotificationProvider>(context);
    final openNotifications = notificationProvider.notifications.where((notif_model.Notification n) => n.isOpen).toList(); // Used alias and explicit type

    return Scaffold(
      appBar: AppBar(
        title: const Text('SaveSriLanka Map'),
      ),
      drawer: AppDrawer(),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(
              target: LatLng(6.9271, 79.8612), // Center of Sri Lanka
              zoom: 10,
            ),
            onTap: _onMapTap,
            markers: openNotifications.map((notif_model.Notification notification) { // Used alias and explicit type
              return Marker(
                markerId: MarkerId(notification.id.toString()),
                position: LatLng(notification.location.latitude, notification.location.longitude),
                infoWindow: InfoWindow(
                  title: notification.locationDescription,
                  snippet: notification.comments,
                ),
                icon: BitmapDescriptor.defaultMarkerWithHue(_getMarkerColor(notification.incidentType)),
              );
            }).toSet(),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton.extended(
                  heroTag: 'foodBtn',
                  onPressed: () {
                    setState(() {
                      selectedLocation = null; // Clear selected location for general report
                    });
                    _showRequestFoodModal();
                  },
                  label: const Text('Request Food'),
                  icon: const Icon(Icons.fastfood),
                  backgroundColor: Colors.green,
                ),
                const SizedBox(height: 8),
                FloatingActionButton.extended(
                  heroTag: 'alertBtn',
                  onPressed: () {
                    setState(() {
                      selectedLocation = null; // Clear selected location for general report
                    });
                    _showAddAlertModal();
                  },
                  label: const Text('Add Alert'),
                  icon: const Icon(Icons.add_alert),
                  backgroundColor: Colors.blue,
                ),
              ],
            ),
          ),
          if (notificationProvider.isLoading)
            const Center(child: CircularProgressIndicator()),
          if (notificationProvider.errorMessage != null)
            Center(child: Text('Error: ${notificationProvider.errorMessage}')),
        ],
      ),
    );
  }

  double _getMarkerColor(String incidentType) {
    switch (incidentType) {
      case 'flood':
        return BitmapDescriptor.hueBlue;
      case 'landslide':
        return BitmapDescriptor.hueGreen;
      case 'traped':
        return BitmapDescriptor.hueRed;
      case 'food_request':
        return BitmapDescriptor.hueViolet;
      default:
        return BitmapDescriptor.hueYellow;
    }
  }
}
