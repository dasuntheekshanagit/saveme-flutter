import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          AppBar(
            title: const Text('SaveSriLanka'),
            automaticallyImplyLeading: false, // Don't show a back button
          ),
          ListTile(
            leading: const Icon(Icons.map),
            title: const Text('Map View'),
            onTap: () {
              Navigator.of(context).pushReplacementNamed('/');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.warning),
            title: const Text('Incidents'),
            onTap: () {
              Navigator.of(context).pushReplacementNamed('/alerts');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.fastfood),
            title: const Text('Food Requests'),
            onTap: () {
              Navigator.of(context).pushReplacementNamed('/food-requests');
            },
          ),
          const Divider(),
        ],
      ),
    );
  }
}
