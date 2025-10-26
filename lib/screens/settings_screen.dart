import 'package:SusTrack/services/theme_service.dart';
import 'package:SusTrack/widgets/bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final signedInWithEmail = user?.providerData.any((info) => info.providerId == 'password') ?? false;
    final themeService = GetIt.instance<ThemeService>();

    final themeOptions = {
      'deepPurple': Colors.deepPurple,
      'blue': Colors.blue,
      'green': Colors.green,
      'red': Colors.red,
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Account Settings',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          if (signedInWithEmail)
            ListTile(
              leading: Icon(Icons.password, color: Theme.of(context).colorScheme.primary),
              title: const Text('Change Password'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/change-password'),
            ),
          ListTile(
            leading: Icon(Icons.notifications, color: Theme.of(context).colorScheme.primary),
            title: const Text('Notification Customization'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, '/notification'),
          ),
          const Divider(height: 40),
          Text(
            'App Preferences',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: Icon(Icons.palette, color: Theme.of(context).colorScheme.primary),
            title: const Text('Themes'),
            subtitle: StreamBuilder<String>(
              stream: themeService.getThemeStream(),
              initialData: themeService.currentThemeName,
              builder: (context, snapshot) {
                final currentThemeName = snapshot.data ?? 'green';
                return Row(
                  children: themeOptions.entries.map((entry) {
                    final isSelected = currentThemeName == entry.key;
                    return GestureDetector(
                      onTap: () => themeService.setTheme(entry.key),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Theme.of(context).colorScheme.onPrimary, width: 2)
                              : null,
                        ),
                        child: CircleAvatar(
                          backgroundColor: entry.value,
                          radius: 15,
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 18)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBarWidget(activeTab: BottomNavTab.settings),
    );
  }
}
