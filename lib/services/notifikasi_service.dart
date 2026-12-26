import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/obat.dart';
import '../models/riwayat.dart';
import 'database_helper.dart';

// Dijalankan saat tombol notifikasi ditekan, tanpa membuka aplikasi
@pragma('vm:entry-point')
Future<void> tombolDiLatar(NotificationResponse respon) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  final bagian = respon.payload?.split('|');
  if (bagian == null) return;
  final jam = bagian[1];
  final db = DatabaseHelper();
  final cocok =
      (await db.ambilSemua()).where((o) => o.id == int.parse(bagian[0]));
  if (cocok.isEmpty) return;
  final obat = cocok.first;

  if (respon.actionId == 'tunda') {
    await NotifikasiService.siapkanZona();
    await NotifikasiService.tunda(respon.id!, obat, jam);
    return;
  }

  final sekarang = DateTime.now().toIso8601String();
  final sudahAda = (await db.ambilRiwayat()).any((r) =>
      r.namaObat == obat.nama &&
      r.jadwal == jam &&
      r.waktu.startsWith(sekarang.substring(0, 10)));
  if (!sudahAda) {
    await db.tambahRiwayat(
      Riwayat(
        namaObat: obat.nama,
        dosis: obat.dosis,
        jadwal: jam,
        waktu: sekarang,
      ),
    );
  }
}

class NotifikasiService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _batasTunda = 100000;

  static Future<void> siapkanZona() async {
    tz.initializeTimeZones();
    final zona = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zona.identifier));
  }

  static Future<void> siapkan(
      DidReceiveNotificationResponseCallback saatDitekan) async {
    await siapkanZona();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: saatDitekan,
      onDidReceiveBackgroundNotificationResponse: tombolDiLatar,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<NotificationResponse?> pembukaAplikasi() async {
    final info = await _plugin.getNotificationAppLaunchDetails();
    if (info?.didNotificationLaunchApp != true) return null;
    return info!.notificationResponse;
  }

  static Future<void> matikan(int id) => _plugin.cancel(id: id);

  static Future<void> jadwalkanSemua(List<Obat> daftar) async {
    final aktif =
        (await _plugin.getActiveNotifications()).map((n) => n.id).toSet();
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (p.id < _batasTunda && !aktif.contains(p.id)) {
        await _plugin.cancel(id: p.id);
      }
    }
    for (final obat in daftar) {
      final jamMinum = obat.jam.split(', ');
      for (var i = 0; i < jamMinum.length; i++) {
        final bagian = jamMinum[i].split(':');
        final sekarang = tz.TZDateTime.now(tz.local);
        var waktu = tz.TZDateTime(
          tz.local,
          sekarang.year,
          sekarang.month,
          sekarang.day,
          int.parse(bagian[0]),
          int.parse(bagian[1]),
        );
        if (!waktu.isAfter(sekarang)) {
          waktu = waktu.add(const Duration(days: 1));
        }
        await _pasang(obat.id! * 10 + i, obat, jamMinum[i], waktu,
            harian: true);
      }
    }
  }

  static Future<void> tunda(int id, Obat obat, String jam) async {
    final waktu =
        tz.TZDateTime.now(tz.local).add(const Duration(minutes: 5));
    await _pasang(id % _batasTunda + _batasTunda, obat, jam, waktu,
        harian: false);
  }

  static Future<void> _pasang(
      int id, Obat obat, String jam, tz.TZDateTime waktu,
      {required bool harian}) async {
    await _plugin.zonedSchedule(
      id: id,
      title: 'Pengingat minum ${obat.nama}',
      body: '${obat.dosis}, jadwal $jam',
      scheduledDate: waktu,
      payload: '${obat.id}|$jam',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'alarm_obat',
          'Alarm Obat',
          channelDescription: 'Alarm jadwal minum obat',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          sound: const UriAndroidNotificationSound(
            'content://settings/system/alarm_alert',
          ),
          additionalFlags: Int32List.fromList([4]),
          vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]),
          fullScreenIntent: true,
          ongoing: true,
          autoCancel: false,
          actions: const [
            AndroidNotificationAction('oke', 'Oke, diminum',
                showsUserInterface: false, cancelNotification: true),
            AndroidNotificationAction('tunda', 'Tunda 5 menit',
                showsUserInterface: false, cancelNotification: true),
          ],
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: harian ? DateTimeComponents.time : null,
    );
  }
}