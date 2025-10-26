import 'package:flutter/material.dart';

// defines a class to represent an action with its details
class ActionItem {
  // the name or description of the action
  final String action;
  // category the action belongs to
  final String category;
  // amount of co2 saved by doing this action
  final double co2Saved;
  // icon that visually represents the action
  final IconData icon;

  // constructor for the action item class requiring all fields
  ActionItem({
    required this.action,
    required this.category,
    required this.co2Saved,
    required this.icon,
  });
}
