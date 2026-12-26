import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';

import 'providers/obat_provider.dart';
import 'screens/alarm_screen.dart';
import 'screens/daftar_obat_screen.dart';
import 'services/notifikasi_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();
final provider = ObatProvider();
const layar = MethodChannel('ingatobat/layar');
bool sedangDitangani = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotifikasiService.siapkan(tanganiAlarm);
  final pembuka = await NotifikasiService.pembukaAplikasi();
  await provider.muatData();
  AppLifecycleListener(onResume: provider.muatData);
  runApp(
    ChangeNotifierProvider.value(value: provider, child: const MyApp()),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    if (pembuka != null) await tanganiAlarm(pembuka);
    Timer.periodic(const Duration(seconds: 3), (_) => cekAlarmAktif());
  });
}

Future<void> cekAlarmAktif() async {
  if (sedangDitangani) return;
  if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
    return;
  }
  final aktif =
      await FlutterLocalNotificationsPlugin().getActiveNotifications();
  for (final n in aktif) {
    if (n.id != null && n.payload != null && n.payload!.contains('|')) {
      await tanganiAlarm(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          id: n.id,
          payload: n.payload,
        ),
      );
      return;
    }
  }
}

Future<void> tanganiAlarm(NotificationResponse respon) async {
  final bagian = respon.payload?.split('|');
  if (bagian == null || sedangDitangani) return;
  sedangDitangani = true;
  try {
    final id = respon.id!;
    final jam = bagian[1];
    final cocok =
        provider.daftar.where((o) => o.id == int.parse(bagian[0]));
    if (cocok.isEmpty) {
      await NotifikasiService.matikan(id);
      return;
    }
    final obat = cocok.first;

    final pilihan = await navigatorKey.currentState?.push<String>(
      MaterialPageRoute(builder: (_) => AlarmScreen(obat: obat, jam: jam)),
    );
    if (pilihan == null) return;

    await NotifikasiService.matikan(id);
    if (pilihan == 'tunda') {
      await NotifikasiService.tunda(id, obat, jam);
    }
    await provider.muatData();
    if (pilihan == 'oke' && !provider.sudahDiminum(obat, jam)) {
      await provider.catatMinum(obat, jam);
    }
    await layar.invokeMethod('tutupJikaTerkunci');
  } finally {
    sedangDitangani = false;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'IngatObat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF1F8F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFCDEAE4),
          foregroundColor: Colors.black,
        ),
      ),
      home: const DaftarObatScreen(),
    );
  }
}