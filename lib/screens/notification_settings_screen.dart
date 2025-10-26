import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  TimeOfDay? _selectedTime;
  bool _notificationsEnabled = false;
  final TextEditingController _messageController = TextEditingController();
  String? _messageError;

  static const String prefKeyHour = 'notification_hour';
  static const String prefKeyMinute = 'notification_minute';
  static const String prefKeyEnabled = 'notifications_enabled';
  static const String prefKeyMessage = 'notification_message';

  @override
  void initState() { // runs once widget is set up 
    super.initState();
    _requestNotificationPermission();
    _initNotifications();
    _loadPreferences();
  }

  Future<void> _requestNotificationPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        final result = await Permission.notification.request();
        if (!result.isGranted) {
          print('Notification permission denied');
        }
      }
    }
  }

  Future<void> _initNotifications() async {
    tz.initializeTimeZones(); //Initializes timezone data, which is needed to schedule notifications at correct local times.
 
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher'); //intialise notification plugin 
    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await flutterLocalNotificationsPlugin.initialize(initSettings);

    // Create notification channels 
    const AndroidNotificationChannel dailyChannel = AndroidNotificationChannel(
      'daily_channel_id',
      'Daily Notifications',
      description: 'Daily reminder notifications',
      importance: Importance.high,
    );

    const AndroidNotificationChannel testChannel = AndroidNotificationChannel(
      'test_channel_id',
      'Test Notifications',
      description: 'Test notification channel',
      importance: Importance.high,
    );

    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(dailyChannel);
      await androidPlugin.createNotificationChannel(testChannel);
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(prefKeyEnabled) ?? false;
    final hour = prefs.getInt(prefKeyHour);
    final minute = prefs.getInt(prefKeyMinute);
    final savedMessage = prefs.getString(prefKeyMessage) ??
        'This is your daily scheduled notification!';

    setState(() {
      _notificationsEnabled = enabled;
      _messageController.text = savedMessage;
      if (hour != null && minute != null) {
        _selectedTime = TimeOfDay(hour: hour, minute: minute);
      }
    });

    if (_notificationsEnabled && _selectedTime != null) {
      _scheduleDailyNotification(_selectedTime!);
    }
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefKeyEnabled, _notificationsEnabled);
    await prefs.setString(prefKeyMessage, _messageController.text);
    if (_selectedTime != null) {
      await prefs.setInt(prefKeyHour, _selectedTime!.hour);
      await prefs.setInt(prefKeyMinute, _selectedTime!.minute);
    }
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> _scheduleDailyNotification(TimeOfDay time) async {
    // Android 12+ needs to request exact alarm permission
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt >= 31) {
        final intent = AndroidIntent(
          action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
          package: 'com.example.sustrack', 
        );
        await intent.launch();
        return; // Wait for user to grant permission
      }
    }

    await flutterLocalNotificationsPlugin.zonedSchedule( //Notification channel for group or category for my app’s notifications
      0,
      'Daily Reminder',
      _messageController.text,
      _nextInstanceOfTime(time),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_channel_id',
          'Daily Notifications',
          channelDescription: 'Daily reminder notifications', 
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _cancelNotification() async {
    await flutterLocalNotificationsPlugin.cancel(0);
  }

  void _toggleNotifications(bool enabled) async {
    if (enabled && _messageController.text.trim().isEmpty) {
      setState(() {
        _messageError = 'Please enter a notification message';
      });
      return;
    }

    setState(() {
      _notificationsEnabled = enabled;
      _messageError = null;
    });

    if (enabled && _selectedTime != null) {
      await _scheduleDailyNotification(_selectedTime!);
    } else {
      await _cancelNotification();
    }

    await _savePreferences();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });

      if (_notificationsEnabled) {
        await _scheduleDailyNotification(picked);
      }
      await _savePreferences();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        elevation: 0,
        title: Text(
          'Notification Settings',
          style: TextStyle(color: theme.colorScheme.onPrimary),
        ),
        iconTheme: IconThemeData(color: theme.colorScheme.onPrimary),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _messageController,
              decoration: InputDecoration(
                labelText: 'Notification Message',
                border: const OutlineInputBorder(),
                errorText: _messageError,
              ),
              onChanged: (value) {
                if (value.trim().isNotEmpty) {
                  setState(() {
                    _messageError = null;
                  });
                }
                _savePreferences();
              },
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text('Enable Daily Notifications'),
              activeColor: theme.colorScheme.primary,
              value: _notificationsEnabled,
              onChanged: _toggleNotifications,
            ),
            ListTile(
              title: const Text('Notification Time'),
              subtitle: Text(
                _selectedTime != null ? _selectedTime!.format(context) : 'Not set',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.access_time),
                color: theme.colorScheme.primary,
                onPressed: _pickTime,
              ),
            ),
            if (_notificationsEnabled && _selectedTime == null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Please pick a time for your daily notification.',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
              onPressed: () async {
                if (_messageController.text.trim().isEmpty) {
                  setState(() {
                    _messageError = 'Please enter a notification message';
                  });
                  return;
                }

                await flutterLocalNotificationsPlugin.show(
                  999,
                  'Test Notification',
                  _messageController.text,
                  const NotificationDetails(
                    android: AndroidNotificationDetails(
                      'test_channel_id',
                      'Test Notifications',
                      channelDescription: 'Test notification channel',
                      importance: Importance.high,
                      priority: Priority.high,
                    ),
                  ),
                );
              },
              child: const Text('Send Test Notification'),
            ),
          ],
        ),
      ),
    );
  }
}
