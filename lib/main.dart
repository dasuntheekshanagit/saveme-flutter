import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:savesrilanka_flutter/providers/notification_provider.dart';
import 'package:savesrilanka_flutter/screens/home_screen.dart';
import 'package:savesrilanka_flutter/screens/alerts_screen.dart';
import 'package:savesrilanka_flutter/screens/food_requests_screen.dart';
import 'package:savesrilanka_flutter/widgets/app_drawer.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: 'SaveSriLanka',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: HomeScreen(),
        routes: {
          '/alerts': (context) => AlertsScreen(),
          '/food-requests': (context) => FoodRequestsScreen(),
        },
      ),
    );
  }
}
