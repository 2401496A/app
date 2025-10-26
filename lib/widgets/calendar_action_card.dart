import 'package:SusTrack/models/action_log_item.dart';
import 'package:flutter/material.dart';

class ActionCard extends StatelessWidget {
  // The action log data to display in the card
  final ActionLogItem action;

  const ActionCard({Key? key, required this.action}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      // Rounded corners for the card
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4, // Shadow elevation for slight depth effect
      margin: const EdgeInsets.symmetric(vertical: 8), // Vertical spacing between cards

      child: ListTile(
        contentPadding: const EdgeInsets.all(16), // Padding inside the tile

        // Main title text showing the action title, styled bold
        title: Text(
          action.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        // Subtitle showing the action description and CO2 saved formatted to 2 decimals
        subtitle: Text(
          '${action.action} • CO₂ Saved: ${action.co2Saved.toStringAsFixed(2)} kg',
        ),

        // Trailing widget shows the time part (HH:mm) of the action's date in grey text
        trailing: Text(
          '${action.date.hour.toString().padLeft(2, '0')}:${action.date.minute.toString().padLeft(2, '0')}',
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
