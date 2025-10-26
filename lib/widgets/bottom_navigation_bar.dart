import 'package:SusTrack/widgets/logout_dialog.dart';
import 'package:flutter/material.dart';

// Enum representing the available tabs in the bottom navigation bar
enum BottomNavTab { home, actions, map, settings }

class BottomNavigationBarWidget extends StatelessWidget {
  // The currently active/selected tab
  final BottomNavTab activeTab;

  const BottomNavigationBarWidget({
    Key? key,
    required this.activeTab,
  }) : super(key: key);

  // Private method to show a logout confirmation dialog
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside the dialog
      builder: (ctx) => const LogoutDialog(), // Custom dialog widget for logout
    );
  }

  // Helper method to determine the icon color based on whether the tab is active
  Color _iconColor(BottomNavTab tab) {
    // Active tab icons are green; inactive are black
    return tab == activeTab ? Colors.green : Colors.black;
  }

  // Private method to handle navigation when a tab is tapped
  void _navigate(BuildContext context, BottomNavTab tab) {
    String route = '/home'; // Default route

    // Map each enum tab to its corresponding route string
    switch (tab) {
      case BottomNavTab.home:
        route = '/home';
        break;
      case BottomNavTab.actions:
        route = '/action-logs';
        break;
      case BottomNavTab.map:
        route = '/map';
        break;
      case BottomNavTab.settings:
        route = '/settings';
        break;
    }

    // Only navigate if the tapped tab is not already active
    if (tab != activeTab) {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70, // Fixed height for bottom navigation bar
      decoration: const BoxDecoration(
        color: Colors.white, // White background
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2)], // Subtle shadow for elevation
      ),
      // Row layout to evenly space icons horizontally
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Home tab icon with tap handler
          GestureDetector(
            onTap: () => _navigate(context, BottomNavTab.home),
            child: Icon(Icons.home, size: 30, color: _iconColor(BottomNavTab.home)),
          ),

          // Actions tab icon with tap handler
          GestureDetector(
            onTap: () => _navigate(context, BottomNavTab.actions),
            child: Icon(Icons.list, size: 30, color: _iconColor(BottomNavTab.actions)),
          ),

          // Map tab icon with tap handler
          GestureDetector(
            onTap: () => _navigate(context, BottomNavTab.map),
            child: Icon(Icons.map, size: 30, color: _iconColor(BottomNavTab.map)),
          ),

          // Settings tab icon with tap handler
          GestureDetector(
            onTap: () => _navigate(context, BottomNavTab.settings),
            child: Icon(Icons.settings, size: 30, color: _iconColor(BottomNavTab.settings)),
          ),

          // Logout icon which opens the logout confirmation dialog on tap
          GestureDetector(
            onTap: () => _showLogoutDialog(context),
            child: const Icon(Icons.logout, size: 30, color: Color.fromARGB(255, 0, 0, 0)),
          ),
        ],
      ),
    );
  }
}
