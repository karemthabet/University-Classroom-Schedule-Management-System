import 'package:flutter/material.dart';
import 'widgets/reservation_form.dart';

void main() {
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reservation Form Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ReservationForm(),
    );
  }
}
