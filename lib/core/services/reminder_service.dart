import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:habitly/features/home/data/model/habits.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';

/// The only file that talks to the notifications package.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();
  final _plugin = FlutterLocalNotificationsPlugin();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'habit_reminders',
      'Habit reminders',
      channelDescription: 'Daily reminders for your habits',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// Call once when the app starts.
  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      // Newer versions of flutter_timezone return an object, older ones a
      // String, so we accept both.
      final dynamic info = await FlutterTimezone.getLocalTimezone();
      final name = info is String ? info : info.identifier as String;
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      // If this fails, times fall back to UTC.
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }

  static const _prefsKey = 'reminders_enabled';

  /// Is the Reminders switch on? (It starts as on.)
  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefsKey) ?? true;
  }

  /// Remember the switch.
  Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, value);
  }

  /// Asks the user (Android 13 and newer). Returns true if allowed.
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  String? _lastSignature;

  /// A stable id per habit. (String.hashCode is not guaranteed to stay the
  /// same between app versions, so we compute our own.)
  int _notificationId(String habitId) {
    var h = 0x811c9dc5;
    for (final c in habitId.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0x7fffffff;
    }
    return h;
  }

  tz.TZDateTime _nextInstance(TimeOfDay t) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      t.hour,
      t.minute,
    );
    if (date.isBefore(now)) date = date.add(const Duration(days: 1));
    return date;
  }

  /// Makes the scheduled reminders match the habits.
  Future<void> sync(List<Habit> habits) async {
    if (!await isEnabled()) return; // switch is off: set no alarms
    final withReminder = habits.where((h) => h.reminder != null).toList();

    // Do nothing if no reminder-related field changed (for example when the
    // user only checks a habit off).
    final signature = withReminder
        .map(
          (h) => '${h.id}|${h.name}|${h.reminder!.hour}:${h.reminder!.minute}',
        )
        .join(';');
    if (signature == _lastSignature) return;
    _lastSignature = signature;

    try {
      await _plugin.cancelAllPendingNotifications();
      for (final h in withReminder) {
        await _plugin.zonedSchedule(
          id: _notificationId(h.id),
          title: h.name,
          body: 'Time for your habit. Keep your streak going!',
          scheduledDate: _nextInstance(h.reminder!),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time, // repeat every day
        );
      }
      final pending = await _plugin.pendingNotificationRequests();
      debugPrint('Reminders scheduled: ${pending.length}');
    } catch (e) {
      debugPrint('Could not schedule reminders: $e');
    }
  }

  /// The user switched Reminders on.
  /// Returns false if the phone blocks notifications.
  Future<bool> turnOn(List<Habit> habits) async {
    final allowed = await requestPermission();
    if (!allowed) return false;

    await setEnabled(true);
    _lastSignature =
        null; // forget what we set before, and set everything again
    await sync(habits);
    return true;
  }

  /// The user switched Reminders off.
  Future<void> turnOff() async {
    await setEnabled(false);
    await clear(); // remove all alarms from the phone
  }

  /// Removes every reminder, for example when the user logs out.
  Future<void> clear() async {
    _lastSignature = null;
    try {
      await _plugin.cancelAllPendingNotifications();
    } catch (_) {}
  }
}
