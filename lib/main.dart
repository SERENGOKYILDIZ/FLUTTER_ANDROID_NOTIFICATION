import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: Anasayfa(),
    );
  }
}

class Anasayfa extends StatefulWidget {
  @override
  State<Anasayfa> createState() => _AnasayfaState();
}

class _AnasayfaState extends State<Anasayfa> {

  var flp = FlutterLocalNotificationsPlugin();

  Future<void> Kurulum() async {
    /// Bildirim ikonu
    var androidAyari = const AndroidInitializationSettings("@mipmap/ic_launcher");
    var iosAyari = const DarwinInitializationSettings();
    var kurulumAyari = InitializationSettings(android: androidAyari, iOS: iosAyari);

    await flp.initialize(
      kurulumAyari,
      onDidReceiveNotificationResponse: bildirimSecilme,
    );
  }

  Future<void> bildirimSecilme(NotificationResponse notificationResponse) async {
    var payload = notificationResponse.payload; /// Gelen veriyi çeker
    if(payload != null){
      print("Bildirim seçildi: $payload");
    }
  }

  @override
  void initState() {
    super.initState();

    Kurulum();
  }

  Future<void> bildirimGoster() async {
    // Android 13 ve üzeri için izin isteme kodu.
    // Bu olmazsa bildirim asla gözükmez.
    var androidPlatform = flp.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlatform != null) {
      await androidPlatform.requestNotificationsPermission();
    }
    /////// Yukarısı izin istiyor yoksa

    var androidBildirimDetay = const AndroidNotificationDetails(
        "kanal id",
        "kanal başlık",
        channelDescription: "kanal açıklama",
        priority: Priority.high,
        importance: Importance.max
    );

    var iosBildirimDetay = const DarwinNotificationDetails();

    var bildirimDetay = NotificationDetails(
      android: androidBildirimDetay,
      iOS: iosBildirimDetay
    );

    await flp.show(
        0,
        "Başlık",
        "İçerik",
        bildirimDetay,
        payload: "Payload İçerik"
    );
  }

  Future<void> bildirimGecikmeliGoster() async {
    var androidPlatform = flp.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlatform != null) {
      await androidPlatform.requestNotificationsPermission(); ///-> Bildirim izni
      await androidPlatform.requestExactAlarmsPermission();   ///-> Alarm izni
    }

    var androidBildirimDetay = const AndroidNotificationDetails(
        "kanal_v6",
        "Gecikmeli Başlık",
        channelDescription: "kanal açıklama",
        priority: Priority.max,      // High yerine Max
        importance: Importance.max,  // Max önem düzeyi
        playSound: true,             // Ses çalsın
        enableVibration: true,       // Titreşim olsun
        fullScreenIntent: true,      // Bazı durumlarda ekrana zorla basar
        icon: "@mipmap/ic_launcher"
    );

    var iosBildirimDetay = const DarwinNotificationDetails();

    var bildirimDetay = NotificationDetails(
        android: androidBildirimDetay,
        iOS: iosBildirimDetay
    );

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    var gecikme = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10));
    print("Şu anki saat: ${tz.TZDateTime.now(tz.local)}");
    print("Bildirim saati: $gecikme"); // Konsolda bu saati kontrol et

    await flp.zonedSchedule(
        0,
        "Gecikmeli Başlık",
        "İçerik",
        gecikme,
        NotificationDetails(android: androidBildirimDetay, iOS: const DarwinNotificationDetails()),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // İzin istediğimiz için artık hata vermez
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: "Payload"
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrangeAccent,
        title: Text("Flutter Notification"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            ElevatedButton(
              child: Text("Bildirim Oluştur"),
              onPressed: (){
                bildirimGoster();
              },
            ),
            ElevatedButton(
              child: Text("Bildirim Oluştur (Geçimeli)"),
              onPressed: () async {
                bildirimGecikmeliGoster();
              },
            ),
          ],
        ),
      ),
    );
  }
}
