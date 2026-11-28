import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Instância global do plugin de notificações
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Usado para mostrar o payload na tela quando a notificação é clicada
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fuso horário local (necessário para agendar notificações)
  tz.initializeTimeZones();
  final timeZone = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(timeZone.identifier));

  // Configurações para Android
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@drawable/notification_icon');

  // Configurações para iOS
  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  // Inicializa o plugin de notificações
  await flutterLocalNotificationsPlugin.initialize(
    settings: initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      // Chamado quando o usuário toca na notificação
      final String? payload = response.payload;
      if (payload != null) {
        debugPrint('Notificação clicada com payload: $payload');
        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text('Payload recebido: $payload')),
        );
      }
    },
  );

  // Android 13+: pede permissão para mostrar notificações
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notificações Flutter',
      scaffoldMessengerKey: messengerKey,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: const NotificationHomePage(),
    );
  }
}

class NotificationHomePage extends StatefulWidget {
  const NotificationHomePage({super.key});

  @override
  State<NotificationHomePage> createState() => _NotificationHomePageState();
}

class _NotificationHomePageState extends State<NotificationHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notificações em Flutter')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: _showSimpleNotification,
              child: const Text('Mostrar Notificação Simples'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _showScheduledNotification,
              child: const Text('Agendar Notificação (5s)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _showNotificationWithPayload,
              child: const Text('Notificação com Payload'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _showOngoingNotification,
              child: const Text('Notificação Contínua (Ongoing)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _cancelAllNotifications,
              child: const Text('Cancelar Todas as Notificações'),
            ),
          ],
        ),
      ),
    );
  }

  // --- Funções para mostrar notificações ---

  Future<void> _showSimpleNotification() async {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'simple_channel_id', // ID do canal
        'Notificações Simples', // Nome do canal
        channelDescription: 'Canal de notificações simples',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: false,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await flutterLocalNotificationsPlugin.show(
      id: 0, // ID único da notificação
      title: 'Título da Notificação',
      body: 'Este é o corpo da sua notificação simples!',
      notificationDetails: details,
      payload: 'item x',
    );
  }

  Future<void> _showScheduledNotification() async {
    // Agenda para daqui a 5 segundos
    final tz.TZDateTime scheduledDate = tz.TZDateTime.now(
      tz.local,
    ).add(const Duration(seconds: 5));

    // Android 12+: alarmes exatos precisam de permissão.
    // Se o usuário negar, agenda no modo inexato (pode atrasar um pouco).
    final android = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final bool exact = await android?.requestExactAlarmsPermission() ?? true;

    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'scheduled_channel_id',
        'Notificações Agendadas',
        channelDescription: 'Canal para notificações agendadas',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: 1,
      title: 'Notificação Agendada',
      body: 'Esta notificação apareceu após 5 segundos!',
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'agendado_item_y',
    );

    messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Notificação agendada para daqui a 5s')),
    );
  }

  Future<void> _showNotificationWithPayload() async {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'payload_channel_id',
        'Canal com Payload',
        channelDescription: 'Notificações que carregam dados',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await flutterLocalNotificationsPlugin.show(
      id: 2,
      title: 'Notificação com Dados',
      body: 'Clique para ver o payload!',
      notificationDetails: details,
      payload: '{"data": "exemplo_de_dados_json", "id": 123}',
    );
  }

  Future<void> _showOngoingNotification() async {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'ongoing_channel_id',
        'Notificação Contínua',
        channelDescription: 'Notificação que permanece na barra de status',
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true, // Não pode ser dispensada pelo usuário
        autoCancel: false, // Não some ao ser clicada
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: false,
        presentBadge: false,
        presentSound: false,
      ),
    );

    await flutterLocalNotificationsPlugin.show(
      id: 3,
      title: 'Serviço em Execução',
      body: 'Seu aplicativo está em segundo plano...',
      notificationDetails: details,
    );
  }

  Future<void> _cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
    debugPrint('Todas as notificações canceladas.');
    messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Todas as notificações canceladas')),
    );
  }
}
