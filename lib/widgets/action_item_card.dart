import 'package:flutter/material.dart';

class ActionItemCard extends StatelessWidget {
  final String action;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const ActionItemCard({
    Key? key,
    required this.action,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color glowColor = const Color(0xFF46EF55);

    return GestureDetector(
      onTap: onTap, // handle tap from outside
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          // glow effect if selected
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: glowColor.withOpacity(0.6),
                    blurRadius: 25,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  backgroundColor: glowColor,
                  radius: 28,
                  child: Icon(icon, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  action,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
