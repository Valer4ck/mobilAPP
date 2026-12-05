import 'package:flutter/material.dart';
import 'src/di/injection.dart';
import 'src/app/app.dart';

void main() {
  setupDI();
  runApp(const EventPlannerApp());
}