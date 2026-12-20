import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init({bool pedirPermisos = true}) async {
    // Usa el icono por defecto de tu app
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('ic_notifications');

    // Si tuvieras iOS, lo añadirías aquí. De momento solo Android.
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notificationsPlugin.initialize(settings: settings);

    // 👇 ESTO ABRE LA VENTANITA DE "Permitir a la app enviar notificaciones"
    // 👇 SOLO pedimos permiso si estamos en primer plano
    if (pedirPermisos) {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
  }

  // Devuelve true si la hora actual está entre las 23:30 y las 08:00
  static bool _esHorarioSilencioso() {
    final ahora = DateTime.now();
    final minutosDelDia = ahora.hour * 60 + ahora.minute;
    // 23:30 = 1410 minutos | 08:00 = 480 minutos
    return minutosDelDia >= 1410 || minutosDelDia < 480;
  }

  static Future<void> mostrarNotificacion({
    required String titulo,
    required String cuerpo,
    required int id,
  }) async {
    const List<int> idNotisAMostrar = [0, 2, 5, 8, 11, 14, 17, 20];
    final preferences = await SharedPreferences.getInstance();
    if ((preferences.getBool('notifications') ?? false) ||
        idNotisAMostrar.contains(id)) {
      // Si es una alarma crítica y estamos en horario nocturno (23:30 - 08:00), la mostramos sin sonido ni vibración
      final bool silenciarAlarma =
          idNotisAMostrar.contains(id) && _esHorarioSilencioso();

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            // En Android 8+ el sonido depende del canal, por eso usamos un canal silencioso en horario nocturno
            silenciarAlarma ? 'canal_silencioso_v1' : 'canal_principal_v2',
            silenciarAlarma ? 'Avisos silenciosos' : 'Notificaciones de la App',
            importance: silenciarAlarma
                ? Importance.low
                : Importance.defaultImportance, // No lanza banner intrusivo en pantalla
            priority: silenciarAlarma
                ? Priority.low
                : Priority.defaultPriority,
            playSound: !silenciarAlarma,
            enableVibration: !silenciarAlarma,
            silent: silenciarAlarma,
            onlyAlertOnce:
                true, // Suena la primera vez de cada ID y luego se actualiza en silencio
            icon: 'ic_notifications_small',
            ongoing: id == 1,
            autoCancel: id != 1,
          );

      final NotificationDetails detalles = NotificationDetails(
        android: androidDetails,
      );

      await _notificationsPlugin.show(
        id: id,
        title: titulo,
        body: cuerpo,
        notificationDetails: detalles,
      );
    }
  }

  static Future<bool> estanPermitidas() async {
    final bool? concedido = await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.areNotificationsEnabled();

    // Si devuelve null, asumimos false por seguridad
    return concedido ?? false;
  }

  // Cancela una notificación concreta por su ID (usado para limpiar avisos que ya no están activos)
  static Future<void> cancelarNotificacion(int id) async {
    await _notificationsPlugin.cancel(id: id);
  }

  static Future<void> borrarTodasLasNotificaciones() async {
    await _notificationsPlugin.cancelAll();
  }
}
