import 'dart:ffi';
import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_data.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:manule_weather/models/lluvia_level_model.dart';
import 'package:manule_weather/models/snow_level_model.dart';
import 'package:manule_weather/models/tiempo_horas_model.dart';
import 'package:manule_weather/models/tiempo_model.dart';
import 'package:manule_weather/presentation/widgets/card_alert_widget.dart';
import 'package:manule_weather/presentation/widgets/card_homewidget_alert_widget.dart';
import 'package:manule_weather/providers/weather_provider.dart';
import 'package:manule_weather/services/notification_service.dart';
import 'package:manule_weather/utils/aiCities.dart';

class Utils {
  static String formatearHora(DateTime fecha) {
    // Añade un 0 a la izquierda si los minutos son menores de 10
    String minutos = fecha.minute < 10 ? '0${fecha.minute}' : '${fecha.minute}';
    return '${fecha.hour}:$minutos';
  }

  static Widget getFlagEmoji(String idioma, {double size = 26}) {
    if (idioma == 'ca') {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Image.asset(
              'assets/images/cataloniaFlag.png',
              width: size * 0.9,
              height:
                  size *
                  0.68, // Proporción rectangular como los emojis de bandera
              fit: BoxFit.cover,
            ),
          ),
        ),
      );
    }

    final String emoji = switch (idioma) {
      'es' => '🇪🇸',
      'en' => '🇬🇧',
      'fr' => '🇫🇷',
      'de' => '🇩🇪',
      'it' => '🇮🇹',
      'pt' => '🇵🇹',
      'uk' => '🇺🇦',
      'ru' => '🇷🇺',
      'he' => '🇮🇱',
      'ar' => '🇸🇦',
      'zh' => '🇨🇳',
      'ko' => '🇰🇷',
      'ja' => '🇯🇵',
      _ => '🌐',
    };

    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.85, height: 1.0),
        ),
      ),
    );
  }

  static obtenerSimbolo(int weatherCode, bool isTiempoHora, bool isDeDia) {
    IconData iconData;

    if (isDeDia) {
      if (weatherCode == 0 || weatherCode == 1)
        iconData = LucideIcons.sun;
      else if (weatherCode == 2)
        iconData = LucideIcons.cloudSun;
      else if (weatherCode == 3)
        iconData = LucideIcons.cloud;
      else if (weatherCode == 45 || weatherCode == 48)
        iconData = LucideIcons.cloudFog;
      else if (weatherCode >= 51 && weatherCode <= 57)
        iconData = LucideIcons.cloudDrizzle;
      else if (weatherCode == 61 || weatherCode == 63 || weatherCode == 66)
        iconData = LucideIcons.cloudRain;
      else if (weatherCode == 65 || weatherCode == 67)
        iconData = LucideIcons.cloudRainWind;
      else if (weatherCode >= 71 && weatherCode <= 75)
        iconData = LucideIcons.cloudSnow;
      else if (weatherCode == 77)
        iconData = LucideIcons.snowflake;
      else if (weatherCode == 80 || weatherCode == 81)
        iconData = LucideIcons.cloudRain;
      else if (weatherCode == 82)
        iconData = LucideIcons.cloudRainWind;
      else if (weatherCode == 85 || weatherCode == 86)
        iconData = LucideIcons.cloudSnow;
      else if (weatherCode >= 95)
        iconData = LucideIcons.cloudLightning;
      else
        iconData = LucideIcons.x;
    } else {
      if (weatherCode == 0 || weatherCode == 1)
        iconData = LucideIcons.moon;
      else if (weatherCode == 2)
        iconData = LucideIcons.cloudMoon;
      else if (weatherCode == 3)
        iconData = LucideIcons.cloud;
      else if (weatherCode == 45 || weatherCode == 48)
        iconData = LucideIcons.cloudFog;
      else if (weatherCode >= 51 && weatherCode <= 57)
        // ignore: curly_braces_in_flow_control_structures
        iconData = LucideIcons.cloudDrizzle;
      else if (weatherCode == 61 || weatherCode == 63 || weatherCode == 66)
        iconData = LucideIcons.cloudRain;
      else if (weatherCode == 65 || weatherCode == 67)
        iconData = LucideIcons.cloudRainWind;
      else if (weatherCode >= 71 && weatherCode <= 75)
        iconData = LucideIcons.cloudSnow;
      else if (weatherCode == 77)
        iconData = LucideIcons.snowflake;
      else if (weatherCode == 80 || weatherCode == 81)
        iconData = LucideIcons.cloudRain;
      else if (weatherCode == 82)
        iconData = LucideIcons.cloudRainWind;
      else if (weatherCode == 85 || weatherCode == 86)
        iconData = LucideIcons.cloudSnow;
      else if (weatherCode >= 95)
        iconData = LucideIcons.cloudLightning;
      else
        iconData = LucideIcons.x;
    }

    return isTiempoHora
        ? Icon(iconData, size: 26, color: Colors.black)
        : iconData;
  }

  static AssetImage recibirFondoApp(bool isDeDia, int weatherCode) {
    //Si hace tormenta comprobamos el weatherCode y nos da igual si es de día o de noche
    if (weatherCode == 95 || weatherCode == 96 || weatherCode == 99)
      return AssetImage("assets/images/fondo_tormenta.gif");

    //Si esta lloviendo comprobamos el weatherCode y nos da igual si es de día o de noche
    const codigosLluvia = {51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82};

    if (codigosLluvia.contains(weatherCode)) {
      return AssetImage('assets/images/fondo_lluvia_dia.gif');
    }

    //Si esta nevando comprobamos el weatherCode y nos da igual si es de día o de noche
    const codigosNieve = {71, 73, 75, 77, 85, 86};

    if (codigosNieve.contains(weatherCode)) {
      return AssetImage('assets/images/fondo_nieve.gif');
    }

    if (isDeDia) {
      if (weatherCode == 2)
        return AssetImage('assets/images/fondo_parcialmente_nublado_dia.png');
      else if (weatherCode == 3 || weatherCode == 45 || weatherCode == 48)
        return AssetImage('assets/images/fondo_nublado_dia.png');
      else
        return AssetImage('assets/images/fondo_dia.png');
    } else {
      if (weatherCode == 3 || weatherCode == 45 || weatherCode == 48)
        return AssetImage('assets/images/fondo_nublado_noche.png');
      else
        return AssetImage('assets/images/fondo_noche.jpg');
    }
  }

  static AssetImage recibirFondoWidget(bool isDeDia, int weatherCode) {
    // 🚀 PARCHE PARA EL WIDGET: Si es un GIF, cámbialo por un PNG/JPG equivalente estático
    /*if (weatherCode == 95 || weatherCode == 96 || weatherCode == 99)
    return const AssetImage("assets/images/fondo_tormenta_estatico.png"); // Crea una versión estática

  const codigosLluvia = {51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82};
  if (codigosLluvia.contains(weatherCode)) {
    return const AssetImage('assets/images/fondo_lluvia_estatico.png'); // Versión estática
  }

  const codigosNieve = {71, 73, 75, 77, 85, 86};
  if (codigosNieve.contains(weatherCode)) {
    return const AssetImage('assets/images/fondo_nieve_estatico.png'); // Versión estática
  }*/

    // Las que ya son .png o .jpg van a funcionar perfectamente de primeras:
    if (isDeDia) {
      if (weatherCode == 2)
        return const AssetImage(
          'assets/images/fondo_parcialmente_nublado_dia.png',
        );
      else if (weatherCode == 3 || weatherCode == 45 || weatherCode == 48)
        return const AssetImage('assets/images/fondo_nublado_dia.png');
      else
        return const AssetImage('assets/images/fondo_dia.png');
    } else {
      if (weatherCode == 3 || weatherCode == 45 || weatherCode == 48)
        return const AssetImage('assets/images/fondo_nublado_noche.png');
      else
        return const AssetImage('assets/images/fondo_noche.jpg');
    }
  }

  static String obtenerDiaSemana(int weekday, String idioma) {
    switch (idioma) {
      case 'es':
        switch (weekday) {
          case 1:
            return 'Lunes';
          case 2:
            return 'Martes';
          case 3:
            return 'Miércoles';
          case 4:
            return 'Jueves';
          case 5:
            return 'Viernes';
          case 6:
            return 'Sábado';
          case 7:
            return 'Domingo';
          default:
            return 'Desconocido';
        }
      case 'fr':
        switch (weekday) {
          case 1:
            return 'Lundi';
          case 2:
            return 'Mardi';
          case 3:
            return 'Mercredi';
          case 4:
            return 'Jeudi';
          case 5:
            return 'Vendredi';
          case 6:
            return 'Samedi';
          case 7:
            return 'Dimanche';
          default:
            return 'Inconnu';
        }
      case 'it':
        switch (weekday) {
          case 1:
            return 'Lunedì';
          case 2:
            return 'Martedì';
          case 3:
            return 'Mercoledì';
          case 4:
            return 'Giovedì';
          case 5:
            return 'Venerdì';
          case 6:
            return 'Sabato';
          case 7:
            return 'Domenica';
          default:
            return 'Sconosciuto';
        }
      case 'de':
        switch (weekday) {
          case 1:
            return 'Montag';
          case 2:
            return 'Dienstag';
          case 3:
            return 'Mittwoch';
          case 4:
            return 'Donnerstag';
          case 5:
            return 'Freitag';
          case 6:
            return 'Samstag';
          case 7:
            return 'Sonntag';
          default:
            return 'Unbekannt';
        }
      case 'ru':
        switch (weekday) {
          case 1:
            return 'Понедельник';
          case 2:
            return 'Вторник';
          case 3:
            return 'Среда';
          case 4:
            return 'Четверг';
          case 5:
            return 'Пятница';
          case 6:
            return 'Суббота';
          case 7:
            return 'Воскресенье';
          default:
            return 'Неизвестно';
        }
      case 'pt':
        switch (weekday) {
          case 1:
            return 'Segunda-feira';
          case 2:
            return 'Terça-feira';
          case 3:
            return 'Quarta-feira';
          case 4:
            return 'Quinta-feira';
          case 5:
            return 'Sexta-feira';
          case 6:
            return 'Sábado';
          case 7:
            return 'Domingo';
          default:
            return 'Desconhecido';
        }
      case 'ca':
        switch (weekday) {
          case 1:
            return 'Dilluns';
          case 2:
            return 'Dimarts';
          case 3:
            return 'Dimecres';
          case 4:
            return 'Dijous';
          case 5:
            return 'Divendres';
          case 6:
            return 'Dissabte';
          case 7:
            return 'Diumenge';
          default:
            return 'Desconegut';
        }
      case 'he':
        switch (weekday) {
          case 1:
            return 'יום שני';
          case 2:
            return 'יום שלישי';
          case 3:
            return 'יום רביעי';
          case 4:
            return 'יום חמישי';
          case 5:
            return 'יום שישי';
          case 6:
            return 'יום שבת';
          case 7:
            return 'יום ראשון';
          default:
            return 'לא ידוע';
        }
      case 'uk':
        switch (weekday) {
          case 1:
            return 'Понеділок';
          case 2:
            return 'Вівторок';
          case 3:
            return 'Середа';
          case 4:
            return 'Четвер';
          case 5:
            return 'П’ятниця';
          case 6:
            return 'Субота';
          case 7:
            return 'Неділя';
          default:
            return 'Невідомо';
        }
      case 'ar':
        switch (weekday) {
          case 1:
            return 'الإثنين';
          case 2:
            return 'الثلاثاء';
          case 3:
            return 'الأربعاء';
          case 4:
            return 'الخميس';
          case 5:
            return 'الجمعة';
          case 6:
            return 'السبت';
          case 7:
            return 'الأحد';
          default:
            return 'غير معروف';
        }
      case 'zh':
        switch (weekday) {
          case 1:
            return '星期一';
          case 2:
            return '星期二';
          case 3:
            return '星期三';
          case 4:
            return '星期四';
          case 5:
            return '星期五';
          case 6:
            return '星期六';
          case 7:
            return '星期日';
          default:
            return '未知';
        }
      case 'ko':
        switch (weekday) {
          case 1:
            return '월요일';
          case 2:
            return '화요일';
          case 3:
            return '수요일';
          case 4:
            return '목요일';
          case 5:
            return '금요일';
          case 6:
            return '토요일';
          case 7:
            return '일요일';
          default:
            return '알 수 없음';
        }
      case 'ja':
        switch (weekday) {
          case 1:
            return '月曜日';
          case 2:
            return '火曜日';
          case 3:
            return '水曜日';
          case 4:
            return '木曜日';
          case 5:
            return '金曜日';
          case 6:
            return '土曜日';
          case 7:
            return '日曜日';
          default:
            return '不明';
        }
      default:
        switch (weekday) {
          case 1:
            return 'Monday';
          case 2:
            return 'Tuesday';
          case 3:
            return 'Wednesday';
          case 4:
            return 'Thursday';
          case 5:
            return 'Friday';
          case 6:
            return 'Saturday';
          case 7:
            return 'Sunday';
          default:
            return 'Unknown';
        }
    }
  }

  static String obtenerMes(int mesNum, String idioma) {
    switch (idioma) {
      case 'es':
        switch (mesNum) {
          case 1:
            return 'enero';
          case 2:
            return 'febrero';
          case 3:
            return 'marzo';
          case 4:
            return 'abril';
          case 5:
            return 'mayo';
          case 6:
            return 'junio';
          case 7:
            return 'julio';
          case 8:
            return 'agosto';
          case 9:
            return 'septiembre';
          case 10:
            return 'octubre';
          case 11:
            return 'noviembre';
          case 12:
            return 'diciembre';
          default:
            return 'desconocido';
        }
      case 'fr':
        switch (mesNum) {
          case 1:
            return 'janvier';
          case 2:
            return 'février';
          case 3:
            return 'mars';
          case 4:
            return 'avril';
          case 5:
            return 'mai';
          case 6:
            return 'juin';
          case 7:
            return 'juillet';
          case 8:
            return 'août';
          case 9:
            return 'septembre';
          case 10:
            return 'octobre';
          case 11:
            return 'novembre';
          case 12:
            return 'décembre';
          default:
            return 'inconnu';
        }
      case 'it':
        switch (mesNum) {
          case 1:
            return 'gennaio';
          case 2:
            return 'febbraio';
          case 3:
            return 'marzo';
          case 4:
            return 'aprile';
          case 5:
            return 'maggio';
          case 6:
            return 'giugno';
          case 7:
            return 'luglio';
          case 8:
            return 'agosto';
          case 9:
            return 'settembre';
          case 10:
            return 'ottobre';
          case 11:
            return 'novembre';
          case 12:
            return 'dicembre';
          default:
            return 'sconosciuto';
        }
      case 'de':
        switch (mesNum) {
          case 1:
            return 'Januar';
          case 2:
            return 'Februar';
          case 3:
            return 'März';
          case 4:
            return 'April';
          case 5:
            return 'Mai';
          case 6:
            return 'Juni';
          case 7:
            return 'Juli';
          case 8:
            return 'August';
          case 9:
            return 'September';
          case 10:
            return 'Oktober';
          case 11:
            return 'November';
          case 12:
            return 'Dezember';
          default:
            return 'unbekannt';
        }
      case 'ru':
        switch (mesNum) {
          case 1:
            return 'января';
          case 2:
            return 'февраля';
          case 3:
            return 'марта';
          case 4:
            return 'апреля';
          case 5:
            return 'мая';
          case 6:
            return 'июня';
          case 7:
            return 'июля';
          case 8:
            return 'августа';
          case 9:
            return 'сентября';
          case 10:
            return 'октября';
          case 11:
            return 'ноября';
          case 12:
            return 'декабря';
          default:
            return 'неизвестно';
        }
      case 'pt':
        switch (mesNum) {
          case 1:
            return 'janeiro';
          case 2:
            return 'fevereiro';
          case 3:
            return 'março';
          case 4:
            return 'abril';
          case 5:
            return 'maio';
          case 6:
            return 'junho';
          case 7:
            return 'julho';
          case 8:
            return 'agosto';
          case 9:
            return 'setembro';
          case 10:
            return 'outubro';
          case 11:
            return 'novembro';
          case 12:
            return 'dezembro';
          default:
            return 'desconhecido';
        }
      case 'ca':
        switch (mesNum) {
          case 1:
            return 'gener';
          case 2:
            return 'febrer';
          case 3:
            return 'març';
          case 4:
            return 'abril';
          case 5:
            return 'maig';
          case 6:
            return 'juny';
          case 7:
            return 'juliol';
          case 8:
            return 'agost';
          case 9:
            return 'setembre';
          case 10:
            return 'octubre';
          case 11:
            return 'novembre';
          case 12:
            return 'desembre';
          default:
            return 'desconegut';
        }
      case 'he':
        switch (mesNum) {
          case 1:
            return 'ינואר';
          case 2:
            return 'פברואר';
          case 3:
            return 'מרץ';
          case 4:
            return 'אפריל';
          case 5:
            return 'מאי';
          case 6:
            return 'יוני';
          case 7:
            return 'יולי';
          case 8:
            return 'אוגוסט';
          case 9:
            return 'ספטמבר';
          case 10:
            return 'אוקטובר';
          case 11:
            return 'נובמבר';
          case 12:
            return 'דצמבר';
          default:
            return 'לא ידוע';
        }
      case 'uk':
        switch (mesNum) {
          case 1:
            return 'січня';
          case 2:
            return 'лютого';
          case 3:
            return 'березня';
          case 4:
            return 'квітня';
          case 5:
            return 'травня';
          case 6:
            return 'червня';
          case 7:
            return 'липня';
          case 8:
            return 'серпня';
          case 9:
            return 'вересня';
          case 10:
            return 'жовтня';
          case 11:
            return 'листопада';
          case 12:
            return 'грудня';
          default:
            return 'невідомо';
        }
      case 'ar':
        switch (mesNum) {
          case 1:
            return 'يناير';
          case 2:
            return 'فبراير';
          case 3:
            return 'مارس';
          case 4:
            return 'أبريل';
          case 5:
            return 'مايو';
          case 6:
            return 'يونيو';
          case 7:
            return 'يوليو';
          case 8:
            return 'أغسطس';
          case 9:
            return 'سبتمبر';
          case 10:
            return 'أكتوبر';
          case 11:
            return 'نوفمبر';
          case 12:
            return 'ديسمبر';
          default:
            return 'غير معروف';
        }
      case 'zh':
        switch (mesNum) {
          case 1:
            return '一月';
          case 2:
            return '二月';
          case 3:
            return '三月';
          case 4:
            return '四月';
          case 5:
            return '五月';
          case 6:
            return '六月';
          case 7:
            return '七月';
          case 8:
            return '八月';
          case 9:
            return '九月';
          case 10:
            return '十月';
          case 11:
            return '十一月';
          case 12:
            return '十二月';
          default:
            return '未知';
        }
      case 'ko':
        switch (mesNum) {
          case 1:
            return '1월';
          case 2:
            return '2월';
          case 3:
            return '3월';
          case 4:
            return '4월';
          case 5:
            return '5월';
          case 6:
            return '6월';
          case 7:
            return '7월';
          case 8:
            return '8월';
          case 9:
            return '9월';
          case 10:
            return '10월';
          case 11:
            return '11월';
          case 12:
            return '12월';
          default:
            return '알 수 없음';
        }
      case 'ja':
        switch (mesNum) {
          case 1:
            return '1月';
          case 2:
            return '2月';
          case 3:
            return '3月';
          case 4:
            return '4月';
          case 5:
            return '5月';
          case 6:
            return '6月';
          case 7:
            return '7月';
          case 8:
            return '8月';
          case 9:
            return '9月';
          case 10:
            return '10月';
          case 11:
            return '11月';
          case 12:
            return '12月';
          default:
            return '不明';
        }
      default:
        switch (mesNum) {
          case 1:
            return 'january';
          case 2:
            return 'february';
          case 3:
            return 'march';
          case 4:
            return 'april';
          case 5:
            return 'may';
          case 6:
            return 'june';
          case 7:
            return 'july';
          case 8:
            return 'august';
          case 9:
            return 'september';
          case 10:
            return 'october';
          case 11:
            return 'november';
          case 12:
            return 'december';
          default:
            return 'unknown';
        }
    }
  }

  static String obtenerTiempoText(int weatherCode, String idioma) {
    switch (idioma) {
      case 'es':
        switch (weatherCode) {
          case 0:
            return 'Cielo despejado';
          case 1:
            return 'Principalmente despejado';
          case 2:
            return 'Parcialmente nublado';
          case 3:
            return 'Nublado';
          case 45:
            return 'Niebla';
          case 48:
            return 'Niebla con escarcha';
          case 51:
            return 'Llovizna ligera';
          case 53:
            return 'Llovizna moderada';
          case 55:
            return 'Llovizna intensa';
          case 56:
            return 'Llovizna engelante ligera';
          case 57:
            return 'Llovizna engelante intensa';
          case 61:
            return 'Lluvia ligera';
          case 63:
            return 'Lluvia moderada';
          case 65:
            return 'Lluvia intensa';
          case 66:
            return 'Lluvia engelante ligera';
          case 67:
            return 'Lluvia engelante intensa';
          case 71:
            return 'Nevada ligera';
          case 73:
            return 'Nevada moderada';
          case 75:
            return 'Nevada intensa';
          case 77:
            return 'Granos de nieve';
          case 80:
            return 'Chubascos ligeros';
          case 81:
            return 'Chubascos moderados';
          case 82:
            return 'Chubascos violentos';
          case 85:
            return 'Chubascos de nieve ligeros';
          case 86:
            return 'Chubascos de nieve intensos';
          case 95:
            return 'Tormenta eléctrica';
          case 96:
            return 'Tormenta con granizo ligero';
          case 99:
            return 'Tormenta con granizo intenso';
          default:
            return 'Desconocido';
        }
      case 'fr':
        switch (weatherCode) {
          case 0:
            return 'Ciel dégagé';
          case 1:
            return 'Principalement dégagé';
          case 2:
            return 'Partiellement nuageux';
          case 3:
            return 'Couvert';
          case 45:
            return 'Brouillard';
          case 48:
            return 'Brouillard givrant';
          case 51:
            return 'Bruine légère';
          case 53:
            return 'Bruine modérée';
          case 55:
            return 'Bruine forte';
          case 56:
            return 'Bruine verglaçante légère';
          case 57:
            return 'Bruine verglaçante forte';
          case 61:
            return 'Pluie légère';
          case 63:
            return 'Pluie modérée';
          case 65:
            return 'Pluie forte';
          case 66:
            return 'Pluie verglaçante légère';
          case 67:
            return 'Pluie verglaçante forte';
          case 71:
            return 'Chute de neige légère';
          case 73:
            return 'Chute de neige modérée';
          case 75:
            return 'Chute de neige forte';
          case 77:
            return 'Neige en grains';
          case 80:
            return 'Averses de pluie légères';
          case 81:
            return 'Averses de pluie modérées';
          case 82:
            return 'Averses de pluie violentes';
          case 85:
            return 'Averses de neige légères';
          case 86:
            return 'Averses de neige fortes';
          case 95:
            return 'Orage';
          case 96:
            return 'Orage avec grêle légère';
          case 99:
            return 'Orage avec grêle forte';
          default:
            return 'Inconnu';
        }
      case 'it':
        switch (weatherCode) {
          case 0:
            return 'Cielo sereno';
          case 1:
            return 'Prevalentemente sereno';
          case 2:
            return 'Parzialmente nuvoloso';
          case 3:
            return 'Nuvoloso';
          case 45:
            return 'Nebbia';
          case 48:
            return 'Nebbia brinosa';
          case 51:
            return 'Pioviggine leggera';
          case 53:
            return 'Pioviggine moderata';
          case 55:
            return 'Pioviggine intensa';
          case 56:
            return 'Pioviggine gelata leggera';
          case 57:
            return 'Pioviggine gelata intensa';
          case 61:
            return 'Pioggia leggera';
          case 63:
            return 'Pioggia moderata';
          case 65:
            return 'Pioggia intensa';
          case 66:
            return 'Pioggia gelata leggera';
          case 67:
            return 'Pioggia gelata intensa';
          case 71:
            return 'Nevicata leggera';
          case 73:
            return 'Nevicata moderata';
          case 75:
            return 'Nevicata intensa';
          case 77:
            return 'Nevischio';
          case 80:
            return 'Rovesci leggeri';
          case 81:
            return 'Rovesci moderati';
          case 82:
            return 'Rovesci violenti';
          case 85:
            return 'Rovesci di neve leggeri';
          case 86:
            return 'Rovesci di neve intensi';
          case 95:
            return 'Temporale';
          case 96:
            return 'Temporale con grandine leggera';
          case 99:
            return 'Temporale con grandine intensa';
          default:
            return 'Sconosciuto';
        }
      case 'de':
        switch (weatherCode) {
          case 0:
            return 'Klarer Himmel';
          case 1:
            return 'Prächtig klar';
          case 2:
            return 'Teils bewölkt';
          case 3:
            return 'Bedeckt';
          case 45:
            return 'Nebel';
          case 48:
            return 'Reifnebel';
          case 51:
            return 'Leichter Sprühregen';
          case 53:
            return 'Mäßiger Sprühregen';
          case 55:
            return 'Starker Sprühregen';
          case 56:
            return 'Leichter gefrierender Sprühregen';
          case 57:
            return 'Starker gefrierender Sprühregen';
          case 61:
            return 'Leichter Regen';
          case 63:
            return 'Mäßiger Regen';
          case 65:
            return 'Starker Regen';
          case 66:
            return 'Leichter gefrierender Regen';
          case 67:
            return 'Starker gefrierender Regen';
          case 71:
            return 'Leichter Schneefall';
          case 73:
            return 'Mäßiger Schneefall';
          case 75:
            return 'Starker Schneefall';
          case 77:
            return 'Schneegriesel';
          case 80:
            return 'Leichte Regenschauer';
          case 81:
            return 'Mäßige Regenschauer';
          case 82:
            return 'Starke Regenschauer';
          case 85:
            return 'Leichte Schneeschauer';
          case 86:
            return 'Starke Schneeschauer';
          case 95:
            return 'Gewitter';
          case 96:
            return 'Gewitter mit leichtem Hagel';
          case 99:
            return 'Gewitter mit starkem Hagel';
          default:
            return 'Unbekannt';
        }
      case 'ru':
        switch (weatherCode) {
          case 0:
            return 'Ясно';
          case 1:
            return 'Преимущественно ясно';
          case 2:
            return 'Переменная облачность';
          case 3:
            return 'Пасмурно';
          case 45:
            return 'Туман';
          case 48:
            return 'Ледяной туман';
          case 51:
            return 'Легкая морось';
          case 53:
            return 'Умеренная морось';
          case 55:
            return 'Сильная морось';
          case 56:
            return 'Легкая замерзающая морось';
          case 57:
            return 'Сильная замерзающая морось';
          case 61:
            return 'Небольшой дождь';
          case 63:
            return 'Умеренный дождь';
          case 65:
            return 'Сильный дождь';
          case 66:
            return 'Легкий ледяной дождь';
          case 67:
            return 'Сильный ледяной дождь';
          case 71:
            return 'Небольшой снегопад';
          case 73:
            return 'Умеренный снегопад';
          case 75:
            return 'Сильный снегопад';
          case 77:
            return 'Снежная крупа';
          case 80:
            return 'Слабые ливни';
          case 81:
            return 'Умеренные ливни';
          case 82:
            return 'Сильные ливни';
          case 85:
            return 'Небольшие снежные ливни';
          case 86:
            return 'Сильные снежные ливни';
          case 95:
            return 'Гроза';
          case 96:
            return 'Гроза со слабым градом';
          case 99:
            return 'Гроза с сильным градом';
          default:
            return 'Неизвестно';
        }
      case 'pt':
        switch (weatherCode) {
          case 0:
            return 'Céu limpo';
          case 1:
            return 'Predominantemente limpo';
          case 2:
            return 'Parcialmente nublado';
          case 3:
            return 'Encoberto';
          case 45:
            return 'Nevoeiro';
          case 48:
            return 'Nevoeiro com geada';
          case 51:
            return 'Chuvisco leve';
          case 53:
            return 'Chuvisco moderado';
          case 55:
            return 'Chuvisco intenso';
          case 56:
            return 'Chuvisco congelante leve';
          case 57:
            return 'Chuvisco congelante intenso';
          case 61:
            return 'Chuva leve';
          case 63:
            return 'Chuva moderada';
          case 65:
            return 'Chuva intensa';
          case 66:
            return 'Chuva congelante leve';
          case 67:
            return 'Chuva congelante intensa';
          case 71:
            return 'Neve leve';
          case 73:
            return 'Neve moderada';
          case 75:
            return 'Neve intensa';
          case 77:
            return 'Granizo miúdo';
          case 80:
            return 'Aguaceiros leves';
          case 81:
            return 'Aguaceiros moderados';
          case 82:
            return 'Aguaceiros violentos';
          case 85:
            return 'Aguaceiros de neve leves';
          case 86:
            return 'Aguaceiros de neve intensos';
          case 95:
            return 'Trovoada';
          case 96:
            return 'Trovoada com granizo leve';
          case 99:
            return 'Trovoada com granizo intenso';
          default:
            return 'Desconhecido';
        }
      case 'ca':
        switch (weatherCode) {
          case 0:
            return 'Cel clar';
          case 1:
            return 'Majoritàriament clar';
          case 2:
            return 'Parcialment ennuvolat';
          case 3:
            return 'Ennuvolat';
          case 45:
            return 'Boira';
          case 48:
            return 'Boira amb trossos de glaç';
          case 51:
            return 'Boira menuda lleugera';
          case 53:
            return 'Boira menuda moderada';
          case 55:
            return 'Boira menuda intensa';
          case 56:
            return 'Boira menuda gelant lleugera';
          case 57:
            return 'Boira menuda gelant intensa';
          case 61:
            return 'Pluja lleugera';
          case 63:
            return 'Pluja moderada';
          case 65:
            return 'Pluja intensa';
          case 66:
            return 'Pluja gelant lleugera';
          case 67:
            return 'Pluja gelant intensa';
          case 71:
            return 'Nevada lleugera';
          case 73:
            return 'Nevada moderada';
          case 75:
            return 'Nevada intensa';
          case 77:
            return 'Grans de neu';
          case 80:
            return 'Ruixats lleugers';
          case 81:
            return 'Ruixats moderats';
          case 82:
            return 'Ruixats violents';
          case 85:
            return 'Ruixats de neu lleugers';
          case 86:
            return 'Ruixats de neu intensos';
          case 95:
            return 'Tempesta';
          case 96:
            return 'Tempesta amb granissa lleugera';
          case 99:
            return 'Tempesta amb granissa intensa';
          default:
            return 'Desconegut';
        }
      case 'he':
        switch (weatherCode) {
          case 0:
            return 'שמיים בהירים';
          case 1:
            return 'בהיר ברובו';
          case 2:
            return 'מעונן חלקית';
          case 3:
            return 'מעונן';
          case 45:
            return 'ערפל';
          case 48:
            return 'ערפל קופא';
          case 51:
            return 'טפטוף קל';
          case 53:
            return 'טפטוף מתון';
          case 55:
            return 'טפטוף כבד';
          case 56:
            return 'טפטוף קופא קל';
          case 57:
            return 'טפטוף קופא כבד';
          case 61:
            return 'גשם קל';
          case 63:
            return 'גשם מתון';
          case 65:
            return 'גשם כבד';
          case 66:
            return 'גשם קופא קל';
          case 67:
            return 'גשם קופא כבד';
          case 71:
            return 'שלг קל';
          case 73:
            return 'שלג מתון';
          case 75:
            return 'שלג כבד';
          case 77:
            return 'פתיתי שלג';
          case 80:
            return 'ממטרים קלים';
          case 81:
            return 'ממטרים מתונים';
          case 82:
            return 'ממטרים עזים';
          case 85:
            return 'ממטרי שלג קלים';
          case 86:
            return 'ממטרי שלג כבדים';
          case 95:
            return 'סופת רעמים';
          case 96:
            return 'סופת רעמים עם ברד קל';
          case 99:
            return 'סופת רעמים עם ברד כבד';
          default:
            return 'לא ידוע';
        }
      case 'uk':
        switch (weatherCode) {
          case 0:
            return 'Ясно';
          case 1:
            return 'Переважно ясно';
          case 2:
            return 'Мінлива хмарність';
          case 3:
            return 'Хмарно';
          case 45:
            return 'Туман';
          case 48:
            return 'Інійний туман';
          case 51:
            return 'Легка мжичка';
          case 53:
            return 'Помірна мжичка';
          case 55:
            return 'Сильна мжичка';
          case 56:
            return 'Легка замерзаюча мжичка';
          case 57:
            return 'Сильна замерзаюча мжичка';
          case 61:
            return 'Невеликий дощ';
          case 63:
            return 'Помірний дощ';
          case 65:
            return 'Сильний дощ';
          case 66:
            return 'Легкий крижаний дощ';
          case 67:
            return 'Сильний крижаний дощ';
          case 71:
            return 'Невеликий снігопад';
          case 73:
            return 'Помірний снігопад';
          case 75:
            return 'Сильний снігопад';
          case 77:
            return 'Сніжні зерна';
          case 80:
            return 'Слабкі зливи';
          case 81:
            return 'Помірні зливи';
          case 82:
            return 'Сильні зливи';
          case 85:
            return 'Невеликі снігові зливи';
          case 86:
            return 'Сильні снігові зливи';
          case 95:
            return 'Гроза';
          case 96:
            return 'Гроза з легким градом';
          case 99:
            return 'Гроза з сильним градом';
          default:
            return 'Невідомо';
        }
      case 'ar':
        switch (weatherCode) {
          case 0:
            return 'سماء صافية';
          case 1:
            return 'غالباً صافٍ';
          case 2:
            return 'غائم جزئياً';
          case 3:
            return 'غائم';
          case 45:
            return 'ضباب';
          case 48:
            return 'ضباب جليدي';
          case 51:
            return 'رذاذ خفيف';
          case 53:
            return 'رذاذ متوسط';
          case 55:
            return 'رذاذ كثيف';
          case 56:
            return 'رذاذ متجمد خفيف';
          case 57:
            return 'رذاذ متجمد كثيف';
          case 61:
            return 'مطر خفيف';
          case 63:
            return 'مطر متوسط';
          case 65:
            return 'مطر غزير';
          case 66:
            return 'مطر متجمد خفيف';
          case 67:
            return 'مطر متجمد غزير';
          case 71:
            return 'تساقط ثلوج خفيف';
          case 73:
            return 'تساقط ثلوج متوسط';
          case 75:
            return 'تساقط ثلوج كثيف';
          case 77:
            return 'حبيبات ثلجية';
          case 80:
            return 'زخات مطر خفيفة';
          case 81:
            return 'زخات مطر متوسطة';
          case 82:
            return 'زخات مطر عنيفة';
          case 85:
            return 'زخات ثلج خفيفة';
          case 86:
            return 'زخات ثلج كثيفة';
          case 95:
            return 'عاصفة رعدية';
          case 96:
            return 'عاصفة رعدية مع برد خفيف';
          case 99:
            return 'عاصفة رعدية مع برد كثيف';
          default:
            return 'غير معروف';
        }
      case 'zh':
        switch (weatherCode) {
          case 0:
            return '晴朗';
          case 1:
            return '大部晴朗';
          case 2:
            return '多云';
          case 3:
            return '阴天';
          case 45:
            return '雾';
          case 48:
            return '雾凇';
          case 51:
            return '小毛毛雨';
          case 53:
            return '毛毛雨';
          case 55:
            return '大毛毛雨';
          case 56:
            return '冻毛毛雨';
          case 57:
            return '密集冻毛毛雨';
          case 61:
            return '小雨';
          case 63:
            return '中雨';
          case 65:
            return '大雨';
          case 66:
            return '冻雨';
          case 67:
            return '大冻雨';
          case 71:
            return '小雪';
          case 73:
            return '中雪';
          case 75:
            return '大雪';
          case 77:
            return '雪粒';
          case 80:
            return '阵雨';
          case 81:
            return '中阵雨';
          case 82:
            return '暴阵雨';
          case 85:
            return '小阵雪';
          case 86:
            return '大阵雪';
          case 95:
            return '雷阵雨';
          case 96:
            return '雷阵雨伴有小冰雹';
          case 99:
            return '雷阵雨伴有大冰雹';
          default:
            return '未知';
        }
      case 'ko':
        switch (weatherCode) {
          case 0:
            return '맑음';
          case 1:
            return '대체로 맑음';
          case 2:
            return '구름 조금';
          case 3:
            return '흐림';
          case 45:
            return '안개';
          case 48:
            return '빙결 안개';
          case 51:
            return '약한 이슬비';
          case 53:
            return '보통 이슬비';
          case 55:
            return '강한 이슬비';
          case 56:
            return '약한 얼어붙는 이슬비';
          case 57:
            return '강한 얼어붙는 이슬비';
          case 61:
            return '약한 비';
          case 63:
            return '보통 비';
          case 65:
            return '강한 비';
          case 66:
            return '약한 얼어붙는 비';
          case 67:
            return '강한 얼어붙는 비';
          case 71:
            return '약한 눈';
          case 73:
            return '보통 눈';
          case 75:
            return '강한 눈';
          case 77:
            return '싸락눈';
          case 80:
            return '약한 소나기';
          case 81:
            return '보통 소나기';
          case 82:
            return '강한 소나기';
          case 85:
            return '약한 진눈깨비 소나기';
          case 86:
            return '강한 진눈깨비 소나기';
          case 95:
            return '뇌우';
          case 96:
            return '우박을 동반한 약한 뇌우';
          case 99:
            return '우박을 동반한 강한 뇌우';
          default:
            return '알 수 없음';
        }
      case 'ja':
        switch (weatherCode) {
          case 0:
            return '快晴';
          case 1:
            return '晴れ';
          case 2:
            return 'くもり';
          case 3:
            return '厚い雲';
          case 45:
            return '霧';
          case 48:
            return '着氷性の霧';
          case 51:
            return '弱い霧雨';
          case 53:
            return '霧雨';
          case 55:
            return '強い霧雨';
          case 56:
            return '弱い着氷性の霧雨';
          case 57:
            return '強い着氷性の霧雨';
          case 61:
            return '小雨';
          case 63:
            return '雨';
          case 65:
            return '大雨';
          case 66:
            return '弱い着氷性の雨';
          case 67:
            return '強い着氷性の雨';
          case 71:
            return '小雪';
          case 73:
            return '雪';
          case 75:
            return '大雪';
          case 77:
            return '霧雪';
          case 80:
            return '弱いにわか雨';
          case 81:
            return 'にわか雨';
          case 82:
            return '激しいにわか雨';
          case 85:
            return '弱いにわか雪';
          case 86:
            return '激しいにわか雪';
          case 95:
            return '雷雨';
          case 96:
            return 'ひょうを伴う弱い雷雨';
          case 99:
            return 'ひょうを伴う激しい雷雨';
          default:
            return '不明';
        }
      default:
        switch (weatherCode) {
          case 0:
            return 'Clear sky';
          case 1:
            return 'Mainly clear';
          case 2:
            return 'Partly cloudy';
          case 3:
            return 'Overcast';
          case 45:
            return 'Fog';
          case 48:
            return 'Icy fog';
          case 51:
            return 'Light drizzle';
          case 53:
            return 'Moderate drizzle';
          case 55:
            return 'Heavy drizzle';
          case 56:
            return 'Light freezing drizzle';
          case 57:
            return 'Heavy freezing drizzle';
          case 61:
            return 'Light rain';
          case 63:
            return 'Moderate rain';
          case 65:
            return 'Heavy rain';
          case 66:
            return 'Light freezing rain';
          case 67:
            return 'Heavy freezing rain';
          case 71:
            return 'Light snowfall';
          case 73:
            return 'Moderate snowfall';
          case 75:
            return 'Heavy snowfall';
          case 77:
            return 'Snow grains';
          case 80:
            return 'Light showers';
          case 81:
            return 'Moderate showers';
          case 82:
            return 'Violent showers';
          case 85:
            return 'Light snow showers';
          case 86:
            return 'Heavy snow showers';
          case 95:
            return 'Thunderstorm';
          case 96:
            return 'Thunderstorm with light hail';
          case 99:
            return 'Thunderstorm with heavy hail';
          default:
            return 'Unknown';
        }
    }
  }

  static String stringSunrise(String idioma) {
    if (idioma == 'es') return 'Amanecer🌅';
    if (idioma == 'fr') return 'Lever du soleil🌅';
    if (idioma == 'it') return 'Alba🌅';
    if (idioma == 'de') return 'Sonnenaufgang🌅';
    if (idioma == 'ru') return 'Восход🌅';
    if (idioma == 'pt') return 'Nascer do sol🌅';
    if (idioma == 'ca') return 'Alba🌅';
    if (idioma == 'he') return 'זריחה🌅';
    if (idioma == 'uk') return 'Схід сонця🌅';
    if (idioma == 'ar') return 'شروق الشمس🌅';
    if (idioma == 'zh') return '日出🌅';
    if (idioma == 'ko') return '일출🌅';
    if (idioma == 'ja') return '日の出🌅';
    return 'Sunrise🌅';
  }

  static String stringSunset(String idioma) {
    if (idioma == 'es') return 'Anochecer🌄';
    if (idioma == 'fr') return 'Coucher du soleil🌄';
    if (idioma == 'it') return 'Tramonto🌄';
    if (idioma == 'de') return 'Sonnenuntergang🌄';
    if (idioma == 'ru') return 'Закат🌄';
    if (idioma == 'pt') return 'Pôr do sol🌄';
    if (idioma == 'ca') return 'Posta de sol🌄';
    if (idioma == 'he') return 'שקיעה🌄';
    if (idioma == 'uk') return 'Захід сонця🌄';
    if (idioma == 'ar') return 'غروب الشمس🌄';
    if (idioma == 'zh') return '日落🌄';
    if (idioma == 'ko') return '일몰🌄';
    if (idioma == 'ja') return '日の入り🌄';
    return 'Sunset🌄';
  }

  static String stringMoonrise(String idiomaActual) {
    if (idiomaActual == 'es') return 'Salida de la luna';
    if (idiomaActual == 'fr') return 'Lever de la lune';
    if (idiomaActual == 'it') return 'Sorgere della luna';
    if (idiomaActual == 'de') return 'Mondaufgang';
    if (idiomaActual == 'ru') return 'Восход луны';
    if (idiomaActual == 'pt') return 'Nascer da lua';
    if (idiomaActual == 'ca') return 'Sortida de la lluna';
    if (idiomaActual == 'he') return 'זריחת הירח';
    if (idiomaActual == 'uk') return 'Схід місяця';
    if (idiomaActual == 'ar') return 'شروق القمر';
    if (idiomaActual == 'zh') return '月出';
    if (idiomaActual == 'ko') return '월출';
    if (idiomaActual == 'ja') return '月の出';

    return 'Moonrise';
  }

  static String stringMoonset(String idiomaActual) {
    if (idiomaActual == 'es') return 'Puesta de la luna';
    if (idiomaActual == 'fr') return 'Coucher de la lune';
    if (idiomaActual == 'it') return 'Tramonto della luna';
    if (idiomaActual == 'de') return 'Monduntergang';
    if (idiomaActual == 'ru') return 'Заход луны';
    if (idiomaActual == 'pt') return 'Pôr da lua';
    if (idiomaActual == 'ca') return 'Posta de la lluna';
    if (idiomaActual == 'he') return 'שקיעת הירח';
    if (idiomaActual == 'uk') return 'Захід місяця';
    if (idiomaActual == 'ar') return 'غروب القمر';
    if (idiomaActual == 'zh') return '月落';
    if (idiomaActual == 'ko') return '월몰';
    if (idiomaActual == 'ja') return '月の入り';

    return 'Moonset';
  }

  static String stringWind(String idioma) {
    if (idioma == 'es') return 'Viento🍃';
    if (idioma == 'fr') return 'Vent🍃';
    if (idioma == 'it') return 'Vento🍃';
    if (idioma == 'de') return 'Wind🍃';
    if (idioma == 'ru') return 'Ветер🍃';
    if (idioma == 'pt') return 'Vento🍃';
    if (idioma == 'ca') return 'Vent🍃';
    if (idioma == 'he') return 'רוח🍃';
    if (idioma == 'uk') return 'Вітер🍃';
    if (idioma == 'ar') return 'الرياح🍃';
    if (idioma == 'zh') return '风速🍃';
    if (idioma == 'ko') return '바람🍃';
    if (idioma == 'ja') return '風🍃';
    return 'Wind🍃';
  }

  static String stringMaxGust(String idioma) {
    if (idioma == 'es') return 'Rachas máximas de viento🪁';
    if (idioma == 'fr') return 'Rafales de vent maximales🪁';
    if (idioma == 'it') return 'Raffiche di vento massime🪁';
    if (idioma == 'de') return 'Maximale Windböen🪁';
    if (idioma == 'ru') return 'Макс. порывы ветра🪁';
    if (idioma == 'pt') return 'Rajadas máximas de vento🪁';
    if (idioma == 'ca') return 'Ràfegues màximes de vent🪁';
    if (idioma == 'he') return 'משבי רוח מרביים🪁';
    if (idioma == 'uk') return 'Макс. пориви вітру🪁';
    if (idioma == 'ar') return 'هبات الرياح القصوى🪁';
    if (idioma == 'zh') return '最大阵风🪁';
    if (idioma == 'ko') return '최대 돌풍🪁';
    if (idioma == 'ja') return '最大瞬間風速🪁';
    return 'Max wind gusts🪁';
  }

  static String stringWindOrientation(String idioma) {
    if (idioma == 'es') return 'Orientación del viento🧭';
    if (idioma == 'fr') return 'Direction du vent🧭';
    if (idioma == 'it') return 'Direzione del vento🧭';
    if (idioma == 'de') return 'Windrichtung🧭';
    if (idioma == 'ru') return 'Направление ветра🧭';
    if (idioma == 'pt') return 'Orientação do vento🧭';
    if (idioma == 'ca') return 'Orientació del vent🧭';
    if (idioma == 'he') return 'כיוון הרוח🧭';
    if (idioma == 'uk') return 'Напрямок вітру🧭';
    if (idioma == 'ar') return 'اتجاه الرياح🧭';
    if (idioma == 'zh') return '风向🧭';
    if (idioma == 'ko') return '풍향🧭';
    if (idioma == 'ja') return '风向🧭';
    return 'Wind orientation🧭';
  }

  static String stringNubosity(String idioma) {
    if (idioma == 'es') return 'Nubosidad☁️';
    if (idioma == 'fr') return 'Nébulosité☁️';
    if (idioma == 'it') return 'Nuvolosità☁️';
    if (idioma == 'de') return 'Bewölkung☁️';
    if (idioma == 'ru') return 'Облачность☁️';
    if (idioma == 'pt') return 'Nebulosidade☁️';
    if (idioma == 'ca') return 'Nuvolositat☁️';
    if (idioma == 'he') return 'עננות☁️';
    if (idioma == 'uk') return 'Хмарність☁️';
    if (idioma == 'ar') return 'الغيوم☁️';
    if (idioma == 'zh') return '云量☁️';
    if (idioma == 'ko') return '운량☁️';
    if (idioma == 'ja') return '雲量☁️';
    return 'Cloudiness☁️';
  }

  static String stringHumidity(String idioma) {
    if (idioma == 'es') return 'Humedad💧';
    if (idioma == 'fr') return 'Humidité💧';
    if (idioma == 'it') return 'Umidità💧';
    if (idioma == 'de') return 'Luftfeuchtigkeit💧';
    if (idioma == 'ru') return 'Влажность💧';
    if (idioma == 'pt') return 'Humidade💧';
    if (idioma == 'ca') return 'Humitat💧';
    if (idioma == 'he') return 'לחות💧';
    if (idioma == 'uk') return 'Вологість💧';
    if (idioma == 'ar') return 'الرطوبة💧';
    if (idioma == 'zh') return '湿度💧';
    if (idioma == 'ko') return '습도💧';
    if (idioma == 'ja') return '湿度💧';
    return 'Humidity💧';
  }

  static String stringVisibility(String idioma) {
    if (idioma == 'es') return 'Visibilidad👁️';
    if (idioma == 'fr') return 'Visibilité👁️';
    if (idioma == 'it') return 'Visibilità👁️';
    if (idioma == 'de') return 'Sichtweite👁️';
    if (idioma == 'ru') return 'Видимость👁️';
    if (idioma == 'pt') return 'Visibilidade👁️';
    if (idioma == 'ca') return 'Visibilitat👁️';
    if (idioma == 'he') return 'ראות👁️';
    if (idioma == 'uk') return 'Видимість👁️';
    if (idioma == 'ar') return 'الرؤية👁️';
    if (idioma == 'zh') return '能见度👁️';
    if (idioma == 'ko') return '시정👁️';
    if (idioma == 'ja') return '视程👁️';
    return 'Visibility👁️';
  }

  static String stringPressure(String idioma) {
    if (idioma == 'es') return 'Presión atmosférica🌍';
    if (idioma == 'fr') return 'Pression atmosphérique🌍';
    if (idioma == 'it') return 'Pressione atmosferica🌍';
    if (idioma == 'de') return 'Luftdruck🌍';
    if (idioma == 'ru') return 'Атм. давление🌍';
    if (idioma == 'pt') return 'Pressão atmosférica🌍';
    if (idioma == 'ca') return 'Pressió atmosfèrica🌍';
    if (idioma == 'he') return 'לחץ אטמוספרי🌍';
    if (idioma == 'uk') return 'Атмосферний тиск🌍';
    if (idioma == 'ar') return 'الضغط الجوي🌍';
    if (idioma == 'zh') return '气压🌍';
    if (idioma == 'ko') return '기압🌍';
    if (idioma == 'ja') return '気圧🌍';
    return 'Atmospheric pressure🌍';
  }

  static String stringFeelsLike(String idioma) {
    if (idioma == 'es') return 'Sensación térmica';
    if (idioma == 'fr') return 'Température ressentie';
    if (idioma == 'it') return 'Percepita';
    if (idioma == 'de') return 'Gefühlt';
    if (idioma == 'ru') return 'Ощущается как';
    if (idioma == 'pt') return 'Sensação térmica';
    if (idioma == 'ca') return 'Sensació tèrmica';
    if (idioma == 'he') return 'מרגיש כמו';
    if (idioma == 'uk') return 'Відчувається як';
    if (idioma == 'ar') return 'الحرارة المحسوسة';
    if (idioma == 'zh') return '体感温度';
    if (idioma == 'ko') return '체감 온도';
    if (idioma == 'ja') return '体感温度';
    return 'Feels like';
  }

  static String stringAmountOfRain(String idioma) {
    if (idioma == 'es') return 'Cantidad de lluvia🌧️';
    if (idioma == 'fr') return 'Quantité de pluie🌧️';
    if (idioma == 'it') return 'Quantità di pioggia🌧️';
    if (idioma == 'de') return 'Regenmenge🌧️';
    if (idioma == 'ru') return 'Количество дождя🌧️';
    if (idioma == 'pt') return 'Quantidade de chuva🌧️';
    if (idioma == 'ca') return 'Quantitat de pluja🌧️';
    if (idioma == 'he') return 'כמות גשם🌧️';
    if (idioma == 'uk') return 'Кількість дощу🌧️';
    if (idioma == 'ar') return 'كمية الأمطار🌧️';
    if (idioma == 'zh') return '降雨量🌧️';
    if (idioma == 'ko') return '강수량🌧️';
    if (idioma == 'ja') return '降水量🌧️';
    return 'Amount of rain🌧️';
  }

  static String stringAmountOfSnow(String idioma) {
    if (idioma == 'es') return 'Cantidad de nieve❄️';
    if (idioma == 'fr') return 'Quantité de neige❄️';
    if (idioma == 'it') return 'Quantità di neve❄️';
    if (idioma == 'de') return 'Schneemenge❄️';
    if (idioma == 'ru') return 'Количество снега❄️';
    if (idioma == 'pt') return 'Quantidade de neve❄️';
    if (idioma == 'ca') return 'Quantitat de neu❄️';
    if (idioma == 'he') return 'כמות שלג❄️';
    if (idioma == 'uk') return 'Кількість снігу❄️';
    if (idioma == 'ar') return 'كمية الثلوج❄️';
    if (idioma == 'zh') return '降雪量❄️';
    if (idioma == 'ko') return '강설량❄️';
    if (idioma == 'ja') return '降雪量❄️';
    return 'Amount of snow❄️';
  }

  static String stringMaxWindSpeed(String idioma) {
    if (idioma == 'es') return 'Velocidad de viento máxima🍃';
    if (idioma == 'fr') return 'Vitesse maximale du vent🍃';
    if (idioma == 'it') return 'Velocità massima del vento🍃';
    if (idioma == 'de') return 'Maximale Windgeschwindigkeit🍃';
    if (idioma == 'ru') return 'Макс. скорость ветра🍃';
    if (idioma == 'pt') return 'Velocidade máxima do vento🍃';
    if (idioma == 'ca') return 'Velocitat màxima del vent🍃';
    if (idioma == 'he') return 'מהירות רוח מרבית🍃';
    if (idioma == 'uk') return 'Максимальна швидкість вітру🍃';
    if (idioma == 'ar') return 'سرعة الرياح القصوى🍃';
    if (idioma == 'zh') return '最大风速🍃';
    if (idioma == 'ko') return '최대 풍속🍃';
    if (idioma == 'ja') return '最大风速🍃';
    return 'Max wind speed🍃';
  }

  static String stringOf(String idioma) {
    if (idioma == 'es') return 'de';
    if (idioma == 'fr') return 'de';
    if (idioma == 'it') return 'di';
    if (idioma == 'pt') return 'de';
    if (idioma == 'ca') return 'de';
    if (idioma == 'de') return 'von';
    if (idioma == 'ru') return 'из';
    if (idioma == 'uk') return 'з';
    if (idioma == 'he') return 'של';
    if (idioma == 'ar') return 'من';
    if (idioma == 'zh') return '的';
    if (idioma == 'ko') return '의';
    if (idioma == 'ja') return 'の';

    return 'of';
  }

  static String stringIn(String idioma) {
    if (idioma == 'es') return 'en';
    if (idioma == 'fr') return 'en';
    if (idioma == 'it') return 'in';
    if (idioma == 'pt') return 'em';
    if (idioma == 'ca') return 'en';
    if (idioma == 'de') return 'in';
    if (idioma == 'ru') return 'в';
    if (idioma == 'uk') return 'в';
    if (idioma == 'he') return 'ב';
    if (idioma == 'ar') return 'في';
    if (idioma == 'zh') return '在';
    if (idioma == 'ko') return '에';
    if (idioma == 'ja') return 'に';

    return 'in';
  }

  static String stringLicenses(String idioma) {
    if (idioma == 'es') return 'Licencias de software';
    if (idioma == 'fr') return 'Licences de logiciel';
    if (idioma == 'it') return 'Licenze software';
    if (idioma == 'de') return 'Software-Lizenzen';
    if (idioma == 'ru') return 'Лицензии ПО';
    if (idioma == 'pt') return 'Licenças de software';
    if (idioma == 'ca') return 'Llicències de programari';
    if (idioma == 'he') return 'רישיונות תוכנה';
    if (idioma == 'uk') return 'Ліцензії ПЗ';
    if (idioma == 'ar') return 'تراخيص البرمجيات';
    if (idioma == 'zh') return '软件许可';
    if (idioma == 'ko') return '소프트웨어 라이선스';
    if (idioma == 'ja') return 'ソフトウェアライセンス';
    return 'Software licenses';
  }

  static String stringWelcome(String idioma) {
    if (idioma == 'es') return '¡Bienvenido a ManuleWeather!';
    if (idioma == 'fr') return 'Bienvenue sur ManuleWeather !';
    if (idioma == 'it') return 'Benvenuto su ManuleWeather!';
    if (idioma == 'de') return 'Willkommen bei ManuleWeather!';
    if (idioma == 'ru') return 'Добро пожаловать в ManuleWeather!';
    if (idioma == 'pt') return 'Bem-vindo ao ManuleWeather!';
    if (idioma == 'ca') return 'Benvingut a ManuleWeather!';
    if (idioma == 'he') return 'ברוכים הבאים ל-ManuleWeather!';
    if (idioma == 'uk') return 'Ласкаво просимо до ManuleWeather!';
    if (idioma == 'ar') return 'مرحباً بك في ManuleWeather!';
    if (idioma == 'zh') return '欢迎使用 ManuleWeather!';
    if (idioma == 'ko') return 'ManuleWeather에 오신 것을 환영합니다!';
    if (idioma == 'ja') return 'ManuleWeatherへようこそ！';
    return 'Welcome to ManuleWeather!';
  }

  static String stringConfiguration(String idioma) {
    if (idioma == 'es') return 'Configuración';
    if (idioma == 'fr') return 'Paramètres';
    if (idioma == 'it') return 'Impostazioni';
    if (idioma == 'de') return 'Einstellungen';
    if (idioma == 'ru') return 'Настройки';
    if (idioma == 'pt') return 'Configurações';
    if (idioma == 'ca') return 'Configuració';
    if (idioma == 'he') return 'הגדרות';
    if (idioma == 'uk') return 'Налаштування';
    if (idioma == 'ar') return 'الإعدادات';
    if (idioma == 'zh') return '设置';
    if (idioma == 'ko') return '설정';
    if (idioma == 'ja') return '設定';
    return 'Settings';
  }

  static String stringHome(String idioma) {
    if (idioma == 'es') return 'Inicio';
    if (idioma == 'fr') return 'Accueil';
    if (idioma == 'it') return 'Home';
    if (idioma == 'de') return 'Startseite';
    if (idioma == 'ru') return 'Главная';
    if (idioma == 'pt') return 'Início';
    if (idioma == 'ca') return 'Inici';
    if (idioma == 'he') return 'מסך הבית';
    if (idioma == 'uk') return 'Головна';
    if (idioma == 'ar') return 'الرئيسية';
    if (idioma == 'zh') return '首页';
    if (idioma == 'ko') return '홈';
    if (idioma == 'ja') return 'ホーム';
    return 'Home';
  }

  static String stringDaily(String idioma) {
    if (idioma == 'es') return 'Por días';
    if (idioma == 'fr') return 'Par jour';
    if (idioma == 'it') return 'Giornaliero';
    if (idioma == 'de') return 'Täglich';
    if (idioma == 'ru') return 'По дням';
    if (idioma == 'pt') return 'Por dias';
    if (idioma == 'ca') return 'Per dies';
    if (idioma == 'he') return 'יומי';
    if (idioma == 'uk') return 'По днях';
    if (idioma == 'ar') return 'يومي';
    if (idioma == 'zh') return '按天';
    if (idioma == 'ko') return '일별';
    if (idioma == 'ja') return '日別';
    return 'Daily';
  }

  static String stringHourly(String idioma) {
    if (idioma == 'es') return 'Por horas';
    if (idioma == 'fr') return 'Par heure';
    if (idioma == 'it') return 'Orario';
    if (idioma == 'de') return 'Stündlich';
    if (idioma == 'ru') return 'По часам';
    if (idioma == 'pt') return 'Por horas';
    if (idioma == 'ca') return 'Per hores';
    if (idioma == 'he') return 'שעתי';
    if (idioma == 'uk') return 'По годинах';
    if (idioma == 'ar') return 'ساعتي';
    if (idioma == 'zh') return '按小时';
    if (idioma == 'ko') return '시간별';
    if (idioma == 'ja') return '時間別';
    return 'Hourly';
  }

  static String? stringInputSearch(String idioma) {
    if (idioma == 'es') return 'Busque un lugar';
    if (idioma == 'fr') return 'Rechercher un lieu';
    if (idioma == 'it') return 'Cerca un luogo';
    if (idioma == 'de') return 'Ort suchen';
    if (idioma == 'ru') return 'Поиск места';
    if (idioma == 'pt') return 'Buscar um lugar';
    if (idioma == 'ca') return 'Cerca un lloc';
    if (idioma == 'he') return 'חפש מקום';
    if (idioma == 'uk') return 'Пошук місця';
    if (idioma == 'ar') return 'ابحث عن مكان';
    if (idioma == 'zh') return '搜索地点';
    if (idioma == 'ko') return '위치 검색';
    if (idioma == 'ja') return '場所を検索';
    return 'Search for a place';
  }

  static String stringCurrentLocation(String idioma) {
    if (idioma == 'es') return 'Ubicación actual';
    if (idioma == 'fr') return 'Position actuelle';
    if (idioma == 'it') return 'Posizione attuale';
    if (idioma == 'de') return 'Aktueller Standort';
    if (idioma == 'ru') return 'Текущее местоположение';
    if (idioma == 'pt') return 'Localização atual';
    if (idioma == 'ca') return 'Ubicació actual';
    if (idioma == 'he') return 'מיקום נוכחי';
    if (idioma == 'uk') return 'Поточне місцезнаходження';
    if (idioma == 'ar') return 'الموقع الحالي';
    if (idioma == 'zh') return '当前位置';
    if (idioma == 'ko') return '현재 위치';
    if (idioma == 'ja') return '現在地';
    return 'Current location';
  }

  static String stringObtainingLocation(String idioma) {
    if (idioma == 'es') return 'Obteniendo ubicación...';
    if (idioma == 'fr') return 'Obtention de la position...';
    if (idioma == 'it') return 'Ottenimento della posizione...';
    if (idioma == 'de') return 'Standort wird ermittelt...';
    if (idioma == 'ru') return 'Получение местоположения...';
    if (idioma == 'pt') return 'Obtendo localização...';
    if (idioma == 'ca') return 'Obtenint ubicació...';
    if (idioma == 'he') return 'מזהה מיקום...';
    if (idioma == 'uk') return 'Визначення місцезнаходження...';
    if (idioma == 'ar') return 'جاري تحديد الموقع...';
    if (idioma == 'zh') return '正在获取位置...';
    if (idioma == 'ko') return '위치 가져오는 중...';
    if (idioma == 'ja') return '位置情報を取得中...';
    return 'Obtaining location...';
  }

  static String stringChooseLanguageOnboardingText(String idioma) {
    if (idioma == 'es') return 'Elige tu idioma para continuar';
    if (idioma == 'fr') return 'Choisissez votre langue pour continuer';
    if (idioma == 'it') return 'Scegli la tua lingua per continuare';
    if (idioma == 'de') return 'Wählen Sie Ihre Sprache, um fortzufahren';
    if (idioma == 'ru') return 'Выберите язык, чтобы продолжить';
    if (idioma == 'pt') return 'Escolha o seu idioma para continuar';
    if (idioma == 'ca') return 'Tria el teu idioma per continuar';
    if (idioma == 'he') return 'בחר שפה כדי להמשיך';
    if (idioma == 'uk') return 'Виберіть мову, щоб продовжити';
    if (idioma == 'ar') return 'اختر لغتك للمتابعة';
    if (idioma == 'zh') return '选择语言以继续';
    if (idioma == 'ko') return '계속하려면 언어를 선택하세요';
    if (idioma == 'ja') return '続行するには言語を選択してください';
    return 'Choose your language to proceed';
  }

  static String obtenerIdiomaText(String idioma) {
    if (idioma == 'es') return 'Español';
    if (idioma == 'fr') return 'Français';
    if (idioma == 'it') return 'Italiano';
    if (idioma == 'de') return 'Deutsch';
    if (idioma == 'ru') return 'Русский';
    if (idioma == 'pt') return 'Português';
    if (idioma == 'ca') return 'Català';
    if (idioma == 'he') return 'עברית';
    if (idioma == 'uk') return 'Українська';
    if (idioma == 'ar') return 'العربية';
    if (idioma == 'zh') return '简体中文';
    if (idioma == 'ko') return '한국어';
    if (idioma == 'ja') return '日本語';
    return 'English';
  }

  static String stringLanguagesSettings(String idioma) {
    if (idioma == 'es') return 'Idioma de la app';
    if (idioma == 'fr') return 'Langue de l\'application';
    if (idioma == 'it') return 'Lingua dell\'app';
    if (idioma == 'de') return 'App-Sprache';
    if (idioma == 'ru') return 'Язык приложения';
    if (idioma == 'pt') return 'Idioma do app';
    if (idioma == 'ca') return 'Idioma de l\'app';
    if (idioma == 'he') return 'שפת האפליקציה';
    if (idioma == 'uk') return 'Язова оболонка';
    if (idioma == 'ar') return 'لغة التطبيق';
    if (idioma == 'zh') return '应用语言';
    if (idioma == 'ko') return '앱 언어';
    if (idioma == 'ja') return 'アプリの言語';
    return 'App language';
  }

  static String stringChooseLanguageText(String idioma) {
    if (idioma == 'es') return 'Elige el idioma (algunos pueden tener errores)';
    if (idioma == 'fr')
      return 'Choisissez la langue (certaines peuvent contenir des erreurs)';
    if (idioma == 'it')
      return 'Scegli la lingua (alcune potrebbero contenere errori)';
    if (idioma == 'de')
      return 'Sprache auswählen (einige können Fehler enthalten)';
    if (idioma == 'ru')
      return 'Выберите язык (некоторые могут содержать ошибки)';
    if (idioma == 'pt') return 'Escolha o idioma (alguns podem conter erros)';
    if (idioma == 'ca') return 'Tria l\'idioma (alguns poden tindre errades)';
    if (idioma == 'he') return '(בחר שפה (חלקן עשויות להכיל שגיאות';
    if (idioma == 'uk') return 'Оберіть мову (деякі можуть містити помилки)';
    if (idioma == 'ar') return 'اختر اللغة (قد تحتوي بعضها على أخطاء)';
    if (idioma == 'zh') return '选择语言（部分语言可能存在错误）'; // Chino Mandarín
    if (idioma == 'ko') return '언어 선택 (일부 언어에 오류가 있을 수 있습니다)';
    if (idioma == 'ja') return '言語を選択 (일부 언어에 오류가 있을 수 있습니다)';
    return 'Choose the language (some may contain errors)';
  }

  static String stringUpdatedAt(String idioma) {
    if (idioma == 'es') return 'Última actualización (hora local):';
    if (idioma == 'fr') return 'Dernière mise à jour (heure locale) :';
    if (idioma == 'it') return 'Ultimo aggiornamento (ora locale):';
    if (idioma == 'de') return 'Letzte Aktualisierung (Ortszeit):';
    if (idioma == 'ru') return 'Последнее обновление (местное время):';
    if (idioma == 'pt') return 'Última atualização (hora local):';
    if (idioma == 'ca') return 'Última actualització (hora local):';
    if (idioma == 'he') return 'עדכון אחרון (זמן מקומי):';
    if (idioma == 'uk') return 'Останнє оновлення (місцевий час):';
    if (idioma == 'ar') return 'آخر تحديث (بالتوقيت المحلي):';
    if (idioma == 'zh') return '最后更新（当地时间）：';
    if (idioma == 'ko') return '최근 업데이트 (현지 시간):';
    if (idioma == 'ja') return '最終更新（現地時間）:';
    return 'Last update (local time):';
  }

  static String stringOnlyLocalTime(String idioma) {
    if (idioma == 'es') return 'Hora local';
    if (idioma == 'fr') return 'Heure locale';
    if (idioma == 'it') return 'Ora locale';
    if (idioma == 'de') return 'Ortszeit';
    if (idioma == 'ru') return 'Местное время';
    if (idioma == 'pt') return 'Hora local';
    if (idioma == 'ca') return 'Hora local';
    if (idioma == 'he') return 'זמן מקומי';
    if (idioma == 'uk') return 'Місцевий час';
    if (idioma == 'ar') return 'التوقيت المحلي';
    if (idioma == 'zh') return '当地时间';
    if (idioma == 'ko') return '현지 시간';
    if (idioma == 'ja') return '現地時間';

    return 'Local time';
  }

  static String stringErrorServerDown(String idioma) {
    if (idioma == 'es')
      return 'EL SERVICIO CLIMÁTICO SE ENCUENTRA CAIDO EN ESTOS MOMENTOS, SENTIMOS LAS MOLESTIAS :(';
    if (idioma == 'fr')
      return 'LE SERVICE MÉTÉOROLOGIQUE EST ACTUELLEMENT INDISPONIBLE, DÉSOLÉ POUR LE DÉRANGEMENT :(';
    if (idioma == 'it')
      return 'IL SERVIZIO METEOROLOGICO È ATTUALMENTE NON DISPONIBILE, CI SCUSIAMO PER IL DISAGIO :(';
    if (idioma == 'de')
      return 'DER WETTERDIENST IST ZURZEIT NICHT VERFÜGBAR, WIR ENTSCHULDIGEN UNS FÜR DIE UNANNEHMLICHKEITEN :(';
    if (idioma == 'ru')
      return 'МЕТЕОРОЛОГИЧЕСКАЯ СЛУЖБА СЕЙЧАС НЕДОСТУПНА, ПРИНОСИМ СВОИ ИСКРЕННИЕ ИЗВИНЕНИЯ :(';
    if (idioma == 'pt')
      return 'O SERVIÇO METEOROLÓGICO ESTÁ INDISPONÍVEL NO MOMENTO, DESCULPE PELO TRANSTORNO :(';
    if (idioma == 'ca')
      return 'EL SERVEI METEOROLÒGIC ESTÀ CAIGUT EN AQUESTS MOMENTS, SENTIM LES MOLESTIES :(';
    if (idioma == 'he')
      return 'שירות מזג האוויר אינו זמין כעת, אנו מתנצלים על האי-נוחות :(';
    if (idioma == 'uk')
      return 'МЕТЕОРОЛОГІЧНА СЛУЖБА НАРАЗІ НЕДОСТУПНА, ВИБАЧТЕ ЗА НЕЗРУЧНОСТІ :(';
    if (idioma == 'ar')
      return 'خدمة الطقس غير متوفرة حالياً، نعتذر عن الإزعاج :(';
    if (idioma == 'zh') return '气象服务目前无法使用，给您带来不便敬请谅解 :(';
    if (idioma == 'ko') return '기상 서비스가 현재 중단되었습니다. 불편을 드려 죄송합니다 :(';
    if (idioma == 'ja') return '気象サービスは現在ご利用いただけません。ご不便をおかけして申し訳ありません :(';
    return 'THE CLIMATIC SERVICE IS CURRENTLY UNAVAILABLE RIGHT NOW, SORRY FOR INCONVENIENCE :(';
  }

  static String stringErrorNoUbiPermission(String idioma) {
    if (idioma == 'es')
      return 'NO PUEDES UTILIZAR LA APP SIN EL PERMISO DE UBICACIÓN ACTIVADO, SENTIMOS LAS MOLESTIAS :(';
    if (idioma == 'fr')
      return 'VOUS NE POUVEZ PAS UTILISER L\'APPLICATION SANS ACTIVER L\'AUTORISATION DE LOCALISATION, DÉSOLÉ POUR LE DÉRANGEMENT :(';
    if (idioma == 'it')
      return 'NON PUOI UTILIZZARE L\'APP SENZA ATTIVARE L\'AUTORIZZAZIONE ALLA POSIZIONE, CI SCUSIAMO PER IL DISAGIO :(';
    if (idioma == 'de')
      return 'SIE KÖNNEN DIE APP NICHT OHNE DIE AKTIVIERTE STANDORTBERECHTIGUNG NUTZEN, WIR ENTSCHULDIGEN UNS FÜR DIE UNANNEHMLICHKEITEN :(';
    if (idioma == 'ru')
      return 'ВЫ НЕ МОЖЕТЕ ИСПОЛЬЗОВАТЬ ПРИЛОЖЕНИЕ БЕЗ РАЗРЕШЕНИЯ НА ДОСТУП К ГЕОПОЗИЦИИ, ПРИНОСИМ ИЗВИНЕНИЯ :(';
    if (idioma == 'pt')
      return 'VOCÊ NÃO PODE USAR O APP SEM A PERMISSÃO DE LOCALIZAÇÃO ATIVADA, DESCULPE PELO TRANSTORNO :(';
    if (idioma == 'ca')
      return 'NO POTS UTILITZAR L\'APP SENSE EL PERMÍS D\'UBICACIÓ ACTIVAT, SENTIM LES MOLESTIES :(';
    if (idioma == 'he')
      return 'לא ניתן להשתמש באפליקציה ללא אישור מיקום פעיל, אנו מתנצלים על האי-נוחות :(';
    if (idioma == 'uk')
      return 'ВИ НЕ МОЖЕТЕ КОРИСТУВАТИСЯ ДОДАТКОМ БЕЗ ДОЗВОЛУ НА ГЕОЛОКАЦІЮ, ВИБАЧТЕ ЗА НЕЗРУЧНОСТІ :(';
    if (idioma == 'ar')
      return 'لا يمكنك استخدام التطبيق دون تفعيل إذن الوصول إلى الموقع، نعتذر عن الإزعاج :(';
    if (idioma == 'zh') return '若未开启定位权限，您将无法使用此应用，给您带来不便敬请谅解 :(';
    if (idioma == 'ko') return '위치 권한을 허용하지 않으면 앱을 사용할 수 없습니다. 불편을 드려 죄송합니다 :(';
    if (idioma == 'ja')
      return '位置情報の権限を有効にしないとアプリを使用できません。ご不便をおかけして申し訳ありません :(';
    return 'YOU CANNOT USE THE APP WITHOUT THE LOCATION PERMISSION ENABLED, SORRY FOR INCONVENIENCE :(';
  }

  static String stringShowDetails(String idioma) {
    if (idioma == 'es') return 'Ver detalles';
    if (idioma == 'fr') return 'Voir les détails';
    if (idioma == 'it') return 'Mostra dettagli';
    if (idioma == 'de') return 'Details anzeigen';
    if (idioma == 'ru') return 'Подробнее';
    if (idioma == 'pt') return 'Ver detalhes';
    if (idioma == 'ca') return 'Veure detalls';
    if (idioma == 'he') return 'הצג פרטים';
    if (idioma == 'uk') return 'Детальніше';
    if (idioma == 'ar') return 'عرض التفاصيل';
    if (idioma == 'zh') return '查看详情';
    if (idioma == 'ko') return '자세히 보기';
    if (idioma == 'ja') return '詳細を表示';
    return 'Show details';
  }

  static String stringAt(String idioma) {
    if (idioma == 'es') return 'a las';
    if (idioma == 'fr') return 'à';
    if (idioma == 'it') return 'alle';
    if (idioma == 'de') return 'um';
    if (idioma == 'ru') return 'в';
    if (idioma == 'pt') return 'às';
    if (idioma == 'ca') return 'a les';
    if (idioma == 'he') return 'בשעה';
    if (idioma == 'uk') return 'о';
    if (idioma == 'ar') return 'في تمام الساعة';
    if (idioma == 'zh') return '在';
    if (idioma == 'ko') return '에';
    if (idioma == 'ja') return 'に';
    return 'at';
  }

  static String stringUVRays(String idioma) {
    if (idioma == 'es') return 'Índice de rayos uva☀️';
    if (idioma == 'fr') return 'Indice UV☀️';
    if (idioma == 'it') return 'Indice UV☀️';
    if (idioma == 'de') return 'UV-Index☀️';
    if (idioma == 'ru') return 'УФ-индекс☀️';
    if (idioma == 'pt') return 'Índice UV☀️';
    if (idioma == 'ca') return 'Índex ultraviolat☀️';
    if (idioma == 'he') return 'מדד קרינת UV☀️';
    if (idioma == 'uk') return 'УФ-індекс☀️';
    if (idioma == 'ar') return 'مؤشر الأشعة فوق البنفسجية☀️';
    if (idioma == 'zh') return '紫外线指数☀️';
    if (idioma == 'ko') return '자외선 지수☀️';
    if (idioma == 'ja') return '紫外線指数☀️';
    return 'UV Level☀️';
  }

  static String stringUVRaysScreen(String idioma) {
    if (idioma == 'es') return 'Rayos uva';
    if (idioma == 'fr') return 'Rayons UV';
    if (idioma == 'it') return 'Raggi UV';
    if (idioma == 'de') return 'UV-Strahlen';
    if (idioma == 'ru') return 'УФ-лучи';
    if (idioma == 'pt') return 'Raios UV';
    if (idioma == 'ca') return 'Rigs ultraviolats';
    if (idioma == 'he') return 'קרינת UV';
    if (idioma == 'uk') return 'УФ-промені';
    if (idioma == 'ar') return 'الأشعة فوق البنفسجية';
    if (idioma == 'zh') return '紫外线';
    if (idioma == 'ko') return '자외선';
    if (idioma == 'ja') return '紫外線';
    return 'UV Rays';
  }

  static String stringUvLevel(int uv, String idioma) {
    switch (idioma) {
      case 'es':
        if (uv <= 2) return 'Bajo';
        if (uv <= 5) return 'Moderado';
        if (uv <= 7) return 'Alto';
        if (uv <= 10) return 'Muy alto';
        return 'Extremo';
      case 'fr':
        if (uv <= 2) return 'Bas';
        if (uv <= 5) return 'Modéré';
        if (uv <= 7) return 'Élevé';
        if (uv <= 10) return 'Très élevé';
        return 'Extrême';
      case 'it':
        if (uv <= 2) return 'Basso';
        if (uv <= 5) return 'Moderato';
        if (uv <= 7) return 'Alto';
        if (uv <= 10) return 'Molto alto';
        return 'Estremo';
      case 'de':
        if (uv <= 2) return 'Niedrig';
        if (uv <= 5) return 'Mäßig';
        if (uv <= 7) return 'Hoch';
        if (uv <= 10) return 'Sehr hoch';
        return 'Extrem';
      case 'ru':
        if (uv <= 2) return 'Низкий';
        if (uv <= 5) return 'Умеренный';
        if (uv <= 7) return 'Высокий';
        if (uv <= 10) return 'Очень высокий';
        return 'Экстремальный';
      case 'pt':
        if (uv <= 2) return 'Baixo';
        if (uv <= 5) return 'Moderado';
        if (uv <= 7) return 'Alto';
        if (uv <= 10) return 'Muito alto';
        return 'Extremo';
      case 'ca':
        if (uv <= 2) return 'Baix';
        if (uv <= 5) return 'Moderat';
        if (uv <= 7) return 'Alt';
        if (uv <= 10) return 'Molt alt';
        return 'Extrem';
      case 'he':
        if (uv <= 2) return 'נמוך';
        if (uv <= 5) return 'מתון';
        if (uv <= 7) return 'גבוה';
        if (uv <= 10) return 'גבוה מאוד';
        return 'קיצוני';
      case 'uk':
        if (uv <= 2) return 'Низький';
        if (uv <= 5) return 'Помірний';
        if (uv <= 7) return 'Високий';
        if (uv <= 10) return 'Дуже високий';
        return 'Екстремальний';
      case 'ar':
        if (uv <= 2) return 'منخفض';
        if (uv <= 5) return 'متوسط';
        if (uv <= 7) return 'مرتفع';
        if (uv <= 10) return 'مرتفع جداً';
        return 'شديد';
      case 'zh':
        if (uv <= 2) return '低';
        if (uv <= 5) return '中等';
        if (uv <= 7) return '高';
        if (uv <= 10) return '很高';
        return '极强';
      case 'ko':
        if (uv <= 2) return '낮음';
        if (uv <= 5) return '보통';
        if (uv <= 7) return '높음';
        if (uv <= 10) return '매우 높음';
        return '위험';
      case 'ja':
        if (uv <= 2) return '弱い';
        if (uv <= 5) return '中程度';
        if (uv <= 7) return '強い';
        if (uv <= 10) return '非常に強い';
        return '極端に強い';
      default:
        if (uv <= 2) return 'Low';
        if (uv <= 5) return 'Moderate';
        if (uv <= 7) return 'High';
        if (uv <= 10) return 'Very high';
        return 'Extreme';
    }
  }

  static Color obtenerColorUV(int uv) {
    if (uv <= 2) return Colors.green;
    if (uv <= 5) return Colors.yellow.shade700;
    if (uv <= 7) return Colors.orange;
    if (uv <= 10) return Colors.red;
    return Colors.purple;
  }

  static String stringRainProbability(String idioma) {
    if (idioma == 'es') return 'Probabilidad de lluvia💧';
    if (idioma == 'fr') return 'Probabilité de pluie💧';
    if (idioma == 'it') return 'Probabilità di pioggia💧';
    if (idioma == 'de') return 'Regenwahrscheinlichkeit💧';
    if (idioma == 'ru') return 'Вероятность дождя💧';
    if (idioma == 'pt') return 'Probabilidade de chuva💧';
    if (idioma == 'ca') return 'Probabilitat de pluja💧';
    if (idioma == 'he') return 'הסתברות לגשם💧';
    if (idioma == 'uk') return 'Вірогідність дощу💧';
    if (idioma == 'ar') return 'احتمالية هطول الأمطار💧';
    if (idioma == 'zh') return '降水概率💧';
    if (idioma == 'ko') return '강수 확률💧';
    if (idioma == 'ja') return '降水確率💧';
    return 'Precipitation probability💧';
  }

  static String stringNewUpdate(String idioma, dynamic versionServer) {
    if (idioma == 'es') return '¡Nueva actualización $versionServer!';
    if (idioma == 'fr') return 'Nouvelle mise à jour $versionServer !';
    if (idioma == 'it') return 'Nuovo aggiornamento $versionServer!';
    if (idioma == 'de') return 'Neues Update $versionServer!';
    if (idioma == 'ru') return 'Новое обновление $versionServer!';
    if (idioma == 'pt') return 'Nova atualização $versionServer!';
    if (idioma == 'ca') return 'Nova actualització $versionServer!';
    if (idioma == 'he') return 'עדכון חדש $versionServer!';
    if (idioma == 'uk') return 'Нове оновлення $versionServer!';
    if (idioma == 'ar') return 'تحديث جديد $versionServer!';
    if (idioma == 'zh') return '新版本 $versionServer!';
    if (idioma == 'ko') return '새로운 업데이트 $versionServer!';
    if (idioma == 'ja') return '新しいアップデート $versionServer!';
    return 'New update $versionServer!';
  }

  static String stringUpdateWarningContent(String idioma) {
    if (idioma == 'es')
      return 'ManuleWeather tiene una nueva actualización, mejoras (sólo en español por el momento): ';
    if (idioma == 'fr')
      return 'ManuleWeather a été mis à jour ! Améliorations (uniquement en espagnol pour le moment) : ';
    if (idioma == 'it')
      return 'ManuleWeather ha un nuovo aggiornamento ! Miglioramenti (al momento solo in spagnolo): ';
    if (idioma == 'de')
      return 'ManuleWeather hat ein neues Update! Verbesserungen (vorerst nur auf Spanisch): ';
    if (idioma == 'ru')
      return 'Для ManuleWeather доступно новое обновление! Улучшения (пока только на испанском): ';
    if (idioma == 'pt')
      return 'O ManuleWeather tem uma nova atualização! Melhorias (apenas em espanhol no momento): ';
    if (idioma == 'ca')
      return 'ManuleWeather té una nova actualització, millores (només en espanyol de moment): ';
    if (idioma == 'he')
      return 'זמין עדכון חדש עבור ManuleWeather! שיפורים (כרגע בספרדית בלבד): ';
    if (idioma == 'uk')
      return 'Доступне нове оновлення для ManuleWeather! Покращення (наразі лише іспанською): ';
    if (idioma == 'ar')
      return 'يتوفر تحديث جديد لـ ManuleWeather، التحسينات (باللغة الإسبانية فقط حالياً): ';
    if (idioma == 'zh') return 'ManuleWeather 已发布新更新！改进（目前仅支持西班牙语）：';
    if (idioma == 'ko')
      return 'ManuleWeather의 새 업데이트가 있습니다! 변경 사항 (현재 스페인어만 지원): ';
    if (idioma == 'ja') return 'ManuleWeatherの新アップデートがあります！改善点（現時点ではスペイン語のみ）: ';
    return 'ManuleWeather has updated! Improvements (only spanish yet): ';
  }

  static String stringNotYet(String idioma) {
    if (idioma == 'es') return 'Mejor no';
    if (idioma == 'fr') return 'Pas maintenant';
    if (idioma == 'it') return 'Non ora';
    if (idioma == 'de') return 'Später';
    if (idioma == 'ru') return 'Не сейчас';
    if (idioma == 'pt') return 'Agora não';
    if (idioma == 'ca') return 'Ara no';
    if (idioma == 'he') return 'לא עכשיו';
    if (idioma == 'uk') return 'Не зараз';
    if (idioma == 'ar') return 'ليس الآن';
    if (idioma == 'zh') return '以后再说';
    if (idioma == 'ko') return '나중에';
    if (idioma == 'ja') return '後で';
    return 'Maybe later';
  }

  static String stringUpdate(String idioma) {
    if (idioma == 'es') return 'Actualizar';
    if (idioma == 'fr') return 'Mettre à jour';
    if (idioma == 'it') return 'Aggiorna';
    if (idioma == 'de') return 'Aktualisieren';
    if (idioma == 'ru') return 'Обновить';
    if (idioma == 'pt') return 'Atualizar';
    if (idioma == 'ca') return 'Actualitzar';
    if (idioma == 'he') return 'עדכן';
    if (idioma == 'uk') return 'Оновити';
    if (idioma == 'ar') return 'تحديث';
    if (idioma == 'zh') return '更新';
    if (idioma == 'ko') return '업데이트';
    if (idioma == 'ja') return 'アップデート';
    return 'Update';
  }

  static String stringDanger(String idioma) {
    if (idioma == 'es') return 'Atención';
    if (idioma == 'fr') return 'Attention';
    if (idioma == 'it') return 'Attenzione';
    if (idioma == 'de') return 'Achtung';
    if (idioma == 'ru') return 'Внимание';
    if (idioma == 'pt') return 'Atenção';
    if (idioma == 'ca') return 'Atenció';
    if (idioma == 'he') return 'אזהרה';
    if (idioma == 'uk') return 'Увага';
    if (idioma == 'ar') return 'تحذير';
    if (idioma == 'zh') return '注意';
    if (idioma == 'ko') return '경고';
    if (idioma == 'ja') return '注意';
    return 'Warning';
  }

  static String stringDarkTheme(String idioma) {
    if (idioma == 'es') return 'Modo oscuro';
    if (idioma == 'fr') return 'Mode sombre';
    if (idioma == 'it') return 'Modalità scura';
    if (idioma == 'de') return 'Dunkelmodus';
    if (idioma == 'ru') return 'Темный режим';
    if (idioma == 'pt') return 'Modo escuro';
    if (idioma == 'ca') return 'Mode fosc';
    if (idioma == 'he') return 'מצב כהה';
    if (idioma == 'uk') return 'Темний режим';
    if (idioma == 'ar') return 'الوضع الداكن';
    if (idioma == 'zh') return '深色模式';
    if (idioma == 'ko') return '다크 모드';
    if (idioma == 'ja') return 'ダークモード';
    return 'Dark mode';
  }

  static String stringShowSearchHistory(String idioma) {
    if (idioma == 'es') return 'Ver historial de búsqueda';
    if (idioma == 'fr') return 'Voir l\'historique de recherche';
    if (idioma == 'it') return 'Mostra cronologia delle ricerche';
    if (idioma == 'de') return 'Suchverlauf anzeigen';
    if (idioma == 'ru') return 'Показать историю поиска';
    if (idioma == 'pt') return 'Ver histórico de busca';
    if (idioma == 'ca') return 'Veure historial de cerca';
    if (idioma == 'he') return 'הצג היסטוריית חיפוש';
    if (idioma == 'uk') return 'Показати історію пошуку';
    if (idioma == 'ar') return 'عرض سجل البحث';
    if (idioma == 'zh') return '显示搜索历史';
    if (idioma == 'ko') return '검색 기록 보기';
    if (idioma == 'ja') return '検索履歴を表示';
    return 'Show search history';
  }

  static String stringSearchHistory(String idioma) {
    if (idioma == 'es') return 'Historial de búsqueda';
    if (idioma == 'fr') return 'Historique de recherche';
    if (idioma == 'it') return 'Cronologia delle ricerche';
    if (idioma == 'de') return 'Suchverlauf';
    if (idioma == 'ru') return 'История поиска';
    if (idioma == 'pt') return 'Histórico de busca';
    if (idioma == 'ca') return 'Historial de cerca';
    if (idioma == 'he') return 'היסטוריית חיפוש';
    if (idioma == 'uk') return 'Історія пошуку';
    if (idioma == 'ar') return 'سجل البحث';
    if (idioma == 'zh') return '搜索历史';
    if (idioma == 'ko') return '검색 기록';
    if (idioma == 'ja') return '検索履歴';
    return 'Search history';
  }

  static String stringNoSearchHistoryYet(String idioma) {
    if (idioma == 'es') return 'No has buscado ningún lugar aún';
    if (idioma == 'fr') return 'Vous n\'avez encore recherché aucun lieu';
    if (idioma == 'it') return 'Non hai ancora cercato nessun luogo';
    if (idioma == 'de') return 'Sie haben noch keinen Ort gesucht';
    if (idioma == 'ru') return 'Вы еще не искали ни одного места';
    if (idioma == 'pt') return 'Você ainda não buscou nenhum lugar';
    if (idioma == 'ca') return 'Encara no has cercat cap lloc';
    if (idioma == 'he') return 'טרם חיפשת מקומות כלשהם';
    if (idioma == 'uk') return 'Ви ще не шукали жодного місця';
    if (idioma == 'ar') return 'لم تقم بالبحث عن أي مكان بعد';
    if (idioma == 'zh') return '暂无搜索历史';
    if (idioma == 'ko') return '아직 검색한 위치가 없습니다';
    if (idioma == 'ja') return '検索履歴はまだありません';
    return 'You have not searched any place yet';
  }

  static String stringLimitSearchHistoryAdvisory(
    String idioma,
    limitSearchHistory,
  ) {
    if (idioma == 'es')
      return "El historial está limitado a $limitSearchHistory lugares";
    if (idioma == 'fr')
      return "L'historique est limité à $limitSearchHistory lieux";
    if (idioma == 'it')
      return "La cronologia è limitata a $limitSearchHistory luoghi";
    if (idioma == 'de')
      return "Der Verlauf ist auf $limitSearchHistory Orte begrenzt";
    if (idioma == 'ru') return "История ограничена $limitSearchHistory местами";
    if (idioma == 'pt')
      return "O histórico está limitado a $limitSearchHistory lugares";
    if (idioma == 'ca')
      return "L'historial està limitat a $limitSearchHistory llocs";
    if (idioma == 'he')
      return "היסטוריית החיפוש מוגבלת ל-$limitSearchHistory מקומות";
    if (idioma == 'uk') return "Історія обмежена $limitSearchHistory місцями";
    if (idioma == 'ar')
      return "سجل البحث محدود بـ $limitSearchHistory مواقع فقط";
    if (idioma == 'zh') return "历史记录最多限制为$limitSearchHistory个地点";
    if (idioma == 'ko') return "검색 기록은 $limitSearchHistory개 위치로 제한됩니다";
    if (idioma == 'ja') return "検索履歴は$limitSearchHistory件に制限されています";
    return "The search history is limited to $limitSearchHistory places";
  }

  static devolverCardAvisos(
    double screenWidth,
    WeatherProvider weatherProvider,
    String idioma,
  ) {
    List<double> uvData = weatherProvider.tiempoHoras!.uvIndex
        .take(24)
        .toList();
    List<double> amountRainData = weatherProvider.tiempoHoras!.precipitation
        .take(24)
        .toList();
    List<double> temperatureData = weatherProvider.tiempoHoras!.temperature2M
        .take(24)
        .toList();
    List<double> windSpeedData = weatherProvider.tiempoHoras!.windSpeed10M
        .take(24)
        .toList();
    List<double> windGustData = weatherProvider.tiempoHoras!.windGusts10M
        .take(24)
        .toList();
    List<double> snowCmData = weatherProvider.tiempoHoras!.snowfall
        .take(24)
        .toList();

    // Calculamos el nivel más alto de cada categoría
    int nivelLluvia = 0;
    if (amountRainData.any((e) => e >= 60))
      nivelLluvia = 3;
    else if (amountRainData.any((e) => e >= 30))
      nivelLluvia = 2;
    else if (amountRainData.any((e) => e >= 15))
      nivelLluvia = 1;

    int nivelTempAlta = 0;
    if (temperatureData.any((e) => e.round() > 44))
      nivelTempAlta = 3;
    else if (temperatureData.any((e) => e.round() >= 39))
      nivelTempAlta = 2;
    else if (temperatureData.any((e) => e.round() >= 36))
      nivelTempAlta = 1;

    int nivelTempBaja = 0;
    if (temperatureData.any((e) => e.round() < -15))
      nivelTempBaja = 3;
    else if (temperatureData.any((e) => e.round() <= -10))
      nivelTempBaja = 2;
    else if (temperatureData.any((e) => e.round() <= -5))
      nivelTempBaja = 1;

    int nivelWindSpeed = 0;
    if (windSpeedData.any((e) => e.round() >= 90))
      nivelWindSpeed = 3;
    else if (windSpeedData.any((e) => e.round() >= 70))
      nivelWindSpeed = 2;
    else if (windSpeedData.any((e) => e.round() >= 50))
      nivelWindSpeed = 1;

    int nivelWindGust = 0;
    if (windGustData.any((e) => e.round() >= 120))
      nivelWindGust = 3;
    else if (windGustData.any((e) => e.round() >= 90))
      nivelWindGust = 2;
    else if (windGustData.any((e) => e.round() >= 70))
      nivelWindGust = 1;

    int nivelSnowAlert = 0;
    if (snowCmData.any((e) => e.round() > 20))
      nivelSnowAlert = 3;
    else if (snowCmData.any((e) => e.round() >= 10))
      nivelSnowAlert = 2;
    else if (snowCmData.any((e) => e.round() >= 5))
      nivelSnowAlert = 1;

    return Column(
      spacing: 10, //Nuevo de flutter, da espaciado entre elementos
      children: [
        //LÓGICA AVISOS RAYOS UVA
        if (uvData.any((e) => e.round() >= 8))
          CardAlertWidget(
            text: Utils.stringAlertUV8(idioma),
            color: Colors.redAccent,
          ),
        //LÓGICA AVISOS NIVEL LLUVIA
        if (nivelLluvia == 1)
          CardAlertWidget(
            text: Utils.stringAlertRainAmount15to30(idioma),
            color: Colors.yellow,
            componentsColor: Colors.black87,
          ),
        if (nivelLluvia == 2)
          CardAlertWidget(
            text: Utils.stringAlertRainAmount30to60(idioma),
            color: Colors.orange,
          ),
        if (nivelLluvia == 3)
          CardAlertWidget(
            text: Utils.stringAlertRainAmount60ormore(idioma),
            color: Colors.redAccent,
          ),
        //LÓGICA AVISOS ALTAS TEMPERATURAS
        if (nivelTempAlta == 1)
          CardAlertWidget(
            text: Utils.stringAlertTemperature36to39(idioma),
            color: Colors.yellow,
            componentsColor: Colors.black87,
          ),
        if (nivelTempAlta == 2)
          CardAlertWidget(
            text: Utils.stringAlertTemperature40to44(idioma),
            color: Colors.orange,
          ),
        if (nivelTempAlta == 3)
          CardAlertWidget(
            text: Utils.stringAlertTemperature44ormore(idioma),
            color: Colors.redAccent,
          ),
        //LÓGICA AVISOS BAJAS TEMPERATURAS
        if (nivelTempBaja == 1)
          CardAlertWidget(
            text: Utils.stringAlertLowTemperature5to10(idioma),
            color: Colors.yellow,
            componentsColor: Colors.black87,
          ),
        if (nivelTempBaja == 2)
          CardAlertWidget(
            text: Utils.stringAlertLowTemperature10to15(idioma),
            color: Colors.orange,
          ),
        if (nivelTempBaja == 3)
          CardAlertWidget(
            text: Utils.stringAlertLowTemperature15ormore(idioma),
            color: Colors.redAccent,
          ),
        //LÓGICA AVISOS VELOCIDAD VIENTO
        if (nivelWindSpeed == 1)
          CardAlertWidget(
            text: Utils.stringAlertWindSpeedYellow(idioma),
            color: Colors.yellow,
            componentsColor: Colors.black87,
          ),
        if (nivelWindSpeed == 2)
          CardAlertWidget(
            text: Utils.stringAlertWindSpeedOrange(idioma),
            color: Colors.orange,
          ),
        if (nivelWindSpeed == 3)
          CardAlertWidget(
            text: Utils.stringAlertWindSpeedRed(idioma),
            color: Colors.redAccent,
          ),
        //LÓGICA AVISOS RACHAS MÁXIMAS DE VIENTO
        if (nivelWindGust == 1)
          CardAlertWidget(
            text: Utils.stringAlertWindGustsYellow(idioma),
            color: Colors.yellow,
            componentsColor: Colors.black87,
          ),
        if (nivelWindGust == 2)
          CardAlertWidget(
            text: Utils.stringAlertWindGustsOrange(idioma),
            color: Colors.orange,
          ),
        if (nivelWindGust == 3)
          CardAlertWidget(
            text: Utils.stringAlertWindGustsRed(idioma),
            color: Colors.redAccent,
          ),
        if (nivelSnowAlert == 1)
          CardAlertWidget(
            text: Utils.stringAlertSnowYellow(idioma),
            color: Colors.yellow,
          ),
        if (nivelSnowAlert == 2)
          CardAlertWidget(
            text: Utils.stringAlertSnowOrange(idioma),
            color: Colors.orange,
          ),
        if (nivelSnowAlert == 3)
          CardAlertWidget(
            text: Utils.stringAlertSnowRed(idioma),
            color: Colors.redAccent,
          ),
      ],
    );
  }

  //Strings de los avisos

  static String stringAlertUV8(String idioma) {
    if (idioma == 'es')
      return "Se estiman valores de UV de 8 o más en las próximas 24 horas, no se exponga demasiado al sol y protéjase";
    if (idioma == 'fr')
      return "Des indices UV de 8 ou plus sont prévus dans les prochaines 24 heures. Évitez toute exposure prolongée au soleil et protégez-vous";
    if (idioma == 'it')
      return "Sono previsti livelli di indice UV pari a 8 o superiori nelle prossime 24 ore. Evitare l'esposizione prolungata al sole e proteggersi";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden UV-Indexwerte von 8 oder höher erwartet. Vermeiden Sie längere Sonneneinstrahlung und schützen Sie sich";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается УФ-индекс 8 или выше. Избегайте длительного пребывания на солнце и защищайте себя";
    if (idioma == 'pt')
      return "Estimam-se valores de UV de 8 ou mais nas próximas 24 horas, evite exposição prolongada ao sol e proteja-se";
    if (idioma == 'ca')
      return "S'estimen valors d'UV de 8 o més en les pròximes 24 hores, no us exposeu massa al sol i protegiu-vos";
    if (idioma == 'he')
      return "צפוי מדד UV של 8 ומעלה ב-24 השעות הקרובות. הימנע מחשיפה ממושכת לשמש והגן על עצמך";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується УФ-індекс 8 або вище. Уникайте тривалого перебування на сонці та захищайте себе";
    if (idioma == 'ar')
      return "يُتوقع أن تصل مستويات الأشعة فوق البنفسجية إلى 8 أو أكثر خلال الـ 24 ساعة القادمة. تجنب التعرض الطويل للشمس واحمِ نفسك";
    if (idioma == 'zh') return "预计未来24小时内紫外线指数将达到8或更高。请避免长时间暴晒并做好 text 防护";
    if (idioma == 'ko')
      return "향후 24시간 내에 자외선 지수가 8 이상으로 예상됩니다. 장시간 햇빛 노출을 피하고 자외선으로부터 보호하세요";
    if (idioma == 'ja')
      return "今後24時間以内に紫外線指数が8以上になると予想されます。長時間の長時間の外出を避け、日焼け対策をしてください";
    return "UV index levels of 8 or higher are expected in the next 24 hours. Avoid prolonged sun exposure and protect yourself.";
  }

  static String stringAlertTemperature36to39(String idioma) {
    if (idioma == 'es')
      return "Se esperan temperaturas de entre 36°C y 39°C en las próximas 24 horas. Lleva agua y evita el sol en las horas más calurosas.";
    if (idioma == 'fr')
      return "Des températures entre 36°C et 39°C sont attendues dans les prochaines 24 heures. Prenez de l'eau et évitez le soleil aux heures les plus chaudes.";
    if (idioma == 'it')
      return "Sono previste temperature tra 36°C e 39°C nelle prossime 24 ore. Porta dell'acqua ed evita l'esposizione al sole nelle ore più calde.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Temperaturen zwischen 36°C und 39°C erwartet. Nehmen Sie Wasser mit und meiden Sie die Sonne während der heißesten Stunden.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается температура от 36°C до 39°C. Берите с собой воду и избегайте солнца в самые жаркие часы.";
    if (idioma == 'pt')
      return "Esperam-se temperaturas entre 36°C e 39°C nas próximas 24 horas. Leve água e evite o sol nas horas mais quentes.";
    if (idioma == 'ca')
      return "S'esperen temperatures d'entre 36°C i 39°C en les pròximes 24 hores. Porta aigua i evita el sol a les hores més calentes.";
    if (idioma == 'he')
      return "צפויות טמפרטורות בין 36°C ל-39°C ב-24 השעות הקרובות. הצטייד במים והימנע מחשיפה לשמש בשעות החמות.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується температура від 36°C до 39°C. Беріть із собою воду та уникайте сонця у найспекотніші години.";
    if (idioma == 'ar')
      return "يُتوقع أن تتراوح درجات الحرارة بين 36 و39 درجة مئوية خلال الـ 24 ساعة القادمة. احمل معك الماء وتجنب الشمس في الساعات الأكثر حرارة";
    if (idioma == 'zh') return "预计未来24小时内气温将在36°C至39°C之间。请随身携带饮用水，并在最热的时段避免暴晒";
    if (idioma == 'ko')
      return "향후 24시간 내에 36°C에서 39°C 사이의 기온이 예상됩니다. 물을 지참하고 가장 더운 시간대에는 햇빛을 피하세요";
    if (idioma == 'ja')
      return "今後24時間以内に気温が36°Cから39°Cになると予想されます。水分を補給し、最も暑い時間帯の外出は避けてください";
    return "Temperatures between 36°C and 39°C are expected in the next 24 hours. Carry water and avoid sun exposure during the hottest hours.";
  }

  static String stringAlertTemperature40to44(String idioma) {
    if (idioma == 'es')
      return "Se esperan temperaturas de entre 40°C y 44°C en las próximas 24 horas. Intenta estar en lugares frescos y bebe mucha agua.";
    if (idioma == 'fr')
      return "Des températures entre 40°C et 44°C sont attendues dans les prochaines 24 heures. Restez dans des endroits frais et buvez beaucoup d'eau.";
    if (idioma == 'it')
      return "Sono previste temperature tra 40°C e 44°C nelle prossime 24 ore. Cerca di stare in luoghi freschi e bevi molta acqua.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Temperaturen zwischen 40°C und 44°C erwartet. Versuchen Sie, an kühlen Orten zu bleiben und trinken Sie viel Wasser.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается температура от 40°C до 44°C. Старайтесь находиться в прохладных местах и пейте много воды.";
    if (idioma == 'pt')
      return "Esperam-se temperaturas entre 40°C e 44°C nas próximas 24 horas. Procure ficar em lugares frescos e beba muita água.";
    if (idioma == 'ca')
      return "S'esperen temperatures d'entre 40°C i 44°C en les pròximes 24 hores. Intenta estar en llocs frescos i beu molta aigua.";
    if (idioma == 'he')
      return "צפויות טמפרטורות בין 40°C ל-44°C ב-24 השעות הקרובות. השתדל לשהות במקומות קרירים ושתה מים רבים.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується температура від 40°C до 44°C. Намагайтеся перебувати в прохолодних приміщеннях і пийте багато води.";
    if (idioma == 'ar')
      return "يُتوقع أن تتراوح درجات الحرارة بين 40 و44 درجة مئوية خلال الـ 24 ساعة القادمة. حاول البقاء في أماكن باردة واشرب الكثير من الماء";
    if (idioma == 'zh') return "预计未来24小时内气温将在40°C至44°C之间。请尽量待在凉爽的地方并大量补水";
    if (idioma == 'ko')
      return "향후 24시간 내에 40°C에서 44°C 사이의 기온이 예상됩니다. 시원한 곳에 머물도록 노력하고 물을 많이 마시세요";
    if (idioma == 'ja')
      return "今後24時間以内に気温が40°Cから44°Cになると予想されます。涼しい場所に滞在し、こまめに水分を補給してください";
    return "Temperatures between 40°C and 44°C are expected in the next 24 hours. Try to stay in cool places and drink plenty of water.";
  }

  static String stringAlertTemperature44ormore(String idioma) {
    if (idioma == 'es')
      return "Se esperan temperaturas superiores a 44°C en las próximas 24 horas. Ten especial cuidado si sales, hidrátate bien y evita el esfuerzo físico.";
    if (idioma == 'fr')
      return "Des températures supérieures à 44°C sont attendues dans les prochaines 24 heures. Soyez très vigilant si vous sortez, hydratez-vous bien et évitez les efforts physiques.";
    if (idioma == 'it')
      return "Sono previste temperature superiori a 44°C nelle prossime 24 ore. Presta massima attenzione se esci, idratati bene ed evita sforzi fisici.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Temperaturen über 44°C erwartet. Seien Sie besonders vorsichtig, wenn Sie nach draußen gehen, trinken Sie ausreichend und vermeiden Sie körperliche Anstrengung.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается температура выше 44°C. Будьте предельно осторожны при выходе на улицу, пейте воду и избегайте физических нагрузок.";
    if (idioma == 'pt')
      return "Esperam-se temperaturas superiores a 44°C nas próximas 24 horas. Tenha cuidado redobrado se sair, hidrate-se bem e evite esforço físico.";
    if (idioma == 'ca')
      return "S'esperen temperatures superiors a 44°C en les pròximes 24 hores. Tingues especial cura si surts, hidrata't bé i evita l'esforç físic.";
    if (idioma == 'he')
      return "צפויות טמפרטורות מעל 44°C ב-24 השעות הקרובות. נקוט משנה זהירות במידה ואתה יוצא, הקפד לשתות והימנע ממאמץ גופני.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується температура вище 44°C. Будьте особливо обережні при виході на вулицю, пийте достатньо води та уникайте фізичних навантажень.";
    if (idioma == 'ar')
      return "يُتوقع أن تتجاوز درجات الحرارة 44 درجة مئوية خلال الـ 24 ساعة القادمة. توخَ الحذر الشديد إذا خرجت، وحافظ على رطوبة جسمك وتجنب المجهود البدني";
    if (idioma == 'zh') return "预计未来24小时内气温将超过44°C。外出请务必格外小心，充分补水并避免剧烈运动";
    if (idioma == 'ko')
      return "향후 24시간 내에 44°C 이상의 기온이 예상됩니다. 외출 시 각별히 주의하고, 수분을 충분히 섭취하며 신체 활동을 자제하세요";
    if (idioma == 'ja')
      return "今後24時間以内に44°Cを超える猛暑が予想されます。外出の際は厳重に警戒し、水分を十分に摂り、運動は控えてください";
    return "Temperatures above 44°C are expected in the next 24 hours. Take extra care if you go out, stay well hydrated and avoid physical exercise.";
  }

  static String stringAlertLowTemperature5to10(String idioma) {
    if (idioma == 'es')
      return "Se esperan temperaturas de entre -5 y -10°C en las próximas 24 horas. Abrígate bien si sales a la calle.";
    if (idioma == 'fr')
      return "Des températures entre -5°C et -10°C sont attendues dans les prochaines 24 heures. Habillez-vous chaudement si vous sortez.";
    if (idioma == 'it')
      return "Sono previste temperature tra -5°C e -10°C nelle prossime 24 ore. Copriti bene se esci all'aperto.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Temperaturen zwischen -5°C und -10°C erwartet. Ziehen Sie sich warm an, wenn Sie nach draußen gehen.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается температура от -5 до -10°C. Одевайтесь теплее, если выходите на улицу.";
    if (idioma == 'pt')
      return "Esperam-se temperaturas entre -5°C e -10°C nas próximas 24 horas. Agasalhe-se bem se for à rua.";
    if (idioma == 'ca')
      return "S'esperen temperatures d'entre -5°C i -10°C en les pròximes 24 hores. Abriga't bé si surts al carrer.";
    if (idioma == 'he')
      return "צפויות טמפרטורות בין 5- ל-10- מעלות ב-24 השעות הקרובות. התלבש חם במידה ואתה יוצא.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується температура від -5°С до -10°С. Добре одягайтеся, якщо виходите на вулицю.";
    if (idioma == 'ar')
      return "يُتوقع أن تتراوح درجات الحرارة بين -5 و-10 درجات مئوية خلال الـ 24 ساعة القادمة. ارتَدِ ملابس دافئة جداً إذا خرجت";
    if (idioma == 'zh') return "预计未来24小时内气温将在-5°C至-10°C之间。外出请注意防寒保暖";
    if (idioma == 'ko')
      return "향후 24시간 내에 기온이 -5°C에서 -10°C 사이로 예상됩니다. 외출 시 옷을 따뜻하게 입으세요";
    if (idioma == 'ja')
      return "今後24時間以内に気温が-5°Cから-10°Cになると予想されます。外出の際は防寒対策を徹底してください";
    return "Temperatures between -5 and -10°C are expected in the next 24 hours. Dress warmly if you go outside.";
  }

  static String stringAlertLowTemperature10to15(String idioma) {
    if (idioma == 'es')
      return "Se esperan temperaturas de entre -10 y -15°C en las próximas 24 horas. Lleva ropa de abrigo y limita el tiempo en el exterior.";
    if (idioma == 'fr')
      return "Des températures entre -10°C et -15°C sont attendues dans les prochaines 24 heures. Portez des vêtements chauds et limitez le temps passé dehors.";
    if (idioma == 'it')
      return "Sono previste temperature tra -10°C e -15°C nelle prossime 24 ore. Indossa vestiti caldi e limita il tempo all'aperto.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Temperaturen zwischen -10°C und -15°C erwartet. Tragen Sie warme Kleidung und beschränken Sie den Aufenthalt im Freien.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается температура от -10 до -15°C. Носите теплую одежду и ограничьте время пребывания на улице.";
    if (idioma == 'pt')
      return "Esperam-se temperaturas entre -10°C e -15°C nas próximas 24 horas. Use roupas quentes e limite o tempo ao ar livre.";
    if (idioma == 'ca')
      return "S'esperen temperatures d'entre -10°C i -15°C en les pròximes 24 hores. Porta roba d'abric i limita el temps a l'exterior.";
    if (idioma == 'he')
      return "צפויות טמפרטורות בין 10- ל-15- מעלות ב-24 השעות הקרובות. לבש בגדים חמים והגבל את השהות בחוץ.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується температура від -10°С до -15°С. Вдягайте теплий одяг та обмежте час перебування на вулиці.";
    if (idioma == 'ar')
      return "يُتوقع أن تتراوح درجات الحرارة بين -10 و-15 درجة مئوية خلال الـ 24 ساعة القادمة. ارتدِ ملابس ثقيلة وقلل من وقت تواجدك في الخارج";
    if (idioma == 'zh') return "预计未来24小时内气温将在-10°C至-15°C之间。请穿戴厚重防寒衣物，并减少室外停留时间";
    if (idioma == 'ko')
      return "향후 24시간 내에 기온이 -10°C에서 -15°C 사이로 예상됩니다. 방한 의류를 착용하고 야외 활동 시간을 제한하세요";
    if (idioma == 'ja')
      return "今後24時間以内に気温が-10°Cから-15°Cになると予想されます。厚手の防寒着を着用し、屋外での滞在時間を制限してください";
    return "Temperatures between -10 and -15°C are expected in the next 24 hours. Wear warm clothing and limit time outdoors.";
  }

  static String stringAlertLowTemperature15ormore(String idioma) {
    if (idioma == 'es')
      return "Se esperan temperaturas inferiores a -15°C en las próximas 24 horas. Ten especial cuidado si sales, el frío extremo puede ser peligroso.";
    if (idioma == 'fr')
      return "Des températures inférieures à -15°C sont attendues dans les prochaines 24 heures. Soyez très vigilant si vous devez sortir, le froid extrême peut être dangereux.";
    if (idioma == 'it')
      return "Sono previste temperature inferiori a -15°C nelle prossime 24 ore. Presta massima attenzione se esci, il freddo estremo può essere pericoloso.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Temperaturen unter -15°C erwartet. Seien Sie besonders vorsichtig, wenn Sie nach draußen gehen, extreme Kälte kann gefährlich sein.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается температура ниже -15°C. Будьте особенно осторожны при выходе на улицу, экстремальный холод опасен для здоровья.";
    if (idioma == 'pt')
      return "Esperam-se temperaturas inferiores a -15°C nas próximas 24 horas. Tenha muito cuidado se sair, o frio extremo pode ser perigoso.";
    if (idioma == 'ca')
      return "S'esperen temperatures inferiors a -15°C en les pròximes 24 hores. Tingues especial cura si surts, el fred extrem pot ser perillós.";
    if (idioma == 'he')
      return "צפויות טמפרטורות מתחת ל-15- מעלות ב-24 השעות הקרובות. נקוט זהירות רבה אם אתה יוצא, קור קיצוני עלול להיות מסוכן.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується температура нижче -15°С. Будьте надзвичайно обережні у разі виходу на вулицю, екстремальний холод є небезпечним.";
    if (idioma == 'ar')
      return "يُتوقع أن تنخفض درجات الحرارة إلى أقل من -15 درجة مئوية خلال الـ 24 ساعة القادمة. توخَ الحذر الشديد، فالبرد القارس قد يكون خطيراً";
    if (idioma == 'zh') return "预计未来24小时内气温将低于-15°C。外出请格外小心，极寒天气可能非常危险";
    if (idioma == 'ko')
      return "향후 24시간 내에 기온이 -15°C 이하로 예상됩니다. 외출 시 각별히 주의하세요. 극심한 추위는 위험할 수 있습니다";
    if (idioma == 'ja')
      return "今後24時間以内に気温が-15°C以下の極寒になると予想されます。外出の際は厳重に警戒してください。極度の酷寒は危険を伴います";
    return "Temperatures below -15°C are expected in the next 24 hours. Take extra care if you go out, extreme cold can be dangerous.";
  }

  static String stringAlertRainAmount15to30(String idioma) {
    if (idioma == 'es')
      return "Se estima probabilidad de lluvias de entre 15 y 30 l/m² en una hora durante las próximas 24 horas, tenga cuidado";
    if (idioma == 'fr')
      return "De fortes pluies entre 15 et 30 l/m² par heure sont prévues dans les prochaines 24 heures. Soyez prudent.";
    if (idioma == 'it')
      return "Sono previste piogge intense tra 15 e 30 l/m² all'ora nelle prossime 24 ore. Si prega di prestare attenzione.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden wird starker Regen zwischen 15 und 30 l/m² pro Stunde erwartet. Bitte seien Sie vorsichtig.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается сильный дождь от 15 до 30 л/м² в час. Пожалуйста, будьте осторожны.";
    if (idioma == 'pt')
      return "Previsão de chuva forte entre 15 e 30 l/m² por hora nas próximas 24 horas, tenha cuidado.";
    if (idioma == 'ca')
      return "S'estima probabilitat de pluges d'entre 15 i 30 l/m² en una hora durant les pròximes 24 hores, tingueu cura";
    if (idioma == 'he')
      return "צפוי גשם כבד בין 15 ל-30 ליטר/מ\"ר לשעה ב-24 השעות הקروבות. נא להישמר.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується сильний дощ від 15 до 30 л/м² за годину. Будьте обережні.";
    if (idioma == 'ar')
      return "يُتوقع هطول أمطار غزيرة بين 15 و30 لتر/متر مربع خلال ساعة واحدة في الـ 24 ساعة القادمة، يرجى توخي الحذر";
    if (idioma == 'zh') return "预计未来24小时内将出现每小时15至30升/平方米的强降雨。请注意安全";
    if (idioma == 'ko') return "향후 24시간 내에 시간당 15~30 l/m²의 강한 비가 예상됩니다. 주의하세요";
    if (idioma == 'ja') return "今後24時間以内に1時間に15〜30 l/m²の激しい雨が予想されます。警戒してください";
    return "Heavy rain between 15 and 30 l/m² per hour is expected in the next 24 hours. Please be careful.";
  }

  static String stringAlertRainAmount30to60(String idioma) {
    if (idioma == 'es')
      return "Se estima probabilidad de lluvias de entre 30 y 60 l/m² en una hora durante las próximas 24 horas, tenga mucho cuidado";
    if (idioma == 'fr')
      return "Des pluies torrentielles entre 30 et 60 l/m² par heure sont prévues dans les prochaines 24 heures. Prenez des précautions supplémentaires.";
    if (idioma == 'it')
      return "Sono previste piogge torrenziali tra 30 e 60 l/m² all'ora nelle prossime 24 ore. Prendere precauzioni extra.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden wird sintflutartiger Regen zwischen 30 und 60 l/m² pro Stunde erwartet. Treffen Sie zusätzliche Vorsichtsmaßnahmen.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается проливной дождь от 30 до 60 л/м² в час. Примите дополнительные меры предосторожности.";
    if (idioma == 'pt')
      return "Previsão de chuva torrencial entre 30 e 60 l/m² por hora nas próximas 24 horas, tome precauções redobradas.";
    if (idioma == 'ca')
      return "S'estima probabilitat de pluges d'entre 30 i 60 l/m² en una hora durant les pròximes 24 hores, tingueu molta cura";
    if (idioma == 'he')
      return "צפוי גשם שוטף בין 30 ל-60 ליטר/מ\"ר לשעה ב-24 השעות הקروבות. נא לנקוט אמצעי זהירות משנה.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується проливний дощ від 30 до 60 л/м² за годину. Прийміть додаткові міри безпеки.";
    if (idioma == 'ar')
      return "يُتوقع هطول أمطار غزيرة جداً بين 30 و60 لتر/متر مربع خلال ساعة واحدة في الـ 24 ساعة القادمة، يرجى توخي الحذر الشديد";
    if (idioma == 'zh') return "预计未来24小时内将出现每小时30至60升/平方米的暴雨。请采取额外的防范措施";
    if (idioma == 'ko')
      return "향후 24시간 내에 시간당 30~60 l/m²의 폭우가 예상됩니다. 추가적인 예방 조치를 취하세요";
    if (idioma == 'ja')
      return "今後24時間以内に1時間に30〜60 l/m²の非常に激しい豪雨が予想されます。厳重に警戒してください";
    return "Torrential rain between 30 and 60 l/m² per hour is expected in the next 24 hours. Take extra precautions.";
  }

  static String stringAlertRainAmount60ormore(String idioma) {
    if (idioma == 'es')
      return "Se estima probabilidad de lluvias de 60 l/m² o más en una hora durante las próximas 24 horas, procure no salir de casa y protéjase";
    if (idioma == 'fr')
      return "Des pluies sévères de 60 l/m² ou plus par heure sont prévues dans les prochaines 24 heures. Restez à l'intérieur si possible et restez en sécurité.";
    if (idioma == 'it')
      return "Sono previste piogge violente di 60 l/m² o superiori all'ora nelle prossime 24 ore. Restare al chiuso se possibile e mettersi al sicuro.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden wird schwerer Regen von 60 l/m² oder mehr pro Stunde erwartet. Bleiben Sie nach Möglichkeit im Haus und schützen Sie sich.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается опасный ливень от 60 л/м² и более в час. По возможности оставайтесь дома и будьте в безопасности.";
    if (idioma == 'pt')
      return "Previsão de chuva severa de 60 l/m² ou mais por hora nas próximas 24 horas, evite sair de casa e proteja-se.";
    if (idioma == 'ca')
      return "S'estima probabilitat de pluges de 60 l/m² o més en una hora durant les pròximes 24 hores, procureu no sortir de casa i protegiu-vos";
    if (idioma == 'he')
      return "צפוי גשם עז של 60 ליטר/מ\"ר ומעלה לשעה ב-24 השעות הקروבות. מומלץ להישאר במבנה מוגן.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується екстремальна злива від 60 л/м² і більше за годину. По можливості залишайтеся вдома.";
    if (idioma == 'ar')
      return "يُتوقع هطول أمطار كارثية تبلغ 60 لتر/متر مربع أو أكثر خلال ساعة واحدة في الـ 24 ساعة القادمة، يرجى البقاء في المنازل لحمايتكم";
    if (idioma == 'zh') return "预计未来24小时内将出现每小时60升/平方米或以上的特大暴雨。请尽量留在室内确保安全";
    if (idioma == 'ko')
      return "향후 24시간 내에 시간당 60 l/m² 이상의 극심한 폭우가 예상됩니다. 가능한 한 실내에 머무르고 안전을 확보하세요";
    if (idioma == 'ja')
      return "今後24時間以内に1時間に60 l/m²以上の猛烈な大雨が予想されます。不要不急 la 外出は避け、屋内で安全を確保してください";
    return "Severe rain of 60 l/m² or more per hour is expected in the next 24 hours. Stay indoors if possible and stay safe.";
  }

  static String stringAlertWindSpeedYellow(String idioma) {
    if (idioma == 'es')
      return "Se esperan vientos de entre 50 y 70 km/h en las próximas 24 horas. Ten precaución al circular en vehículos altos o motos y asegura objetos sueltos en exteriores.";
    if (idioma == 'fr')
      return "Des vents de 50 à 70 km/h sont attendus dans les prochaines 24 heures. Soyez prudent en conduisant des véhicules hauts ou des motos et fixez les objets légers à l'extérieur.";
    if (idioma == 'it')
      return "Sono previsti venti tra 50 e 70 km/h nelle prossime 24 ore. Prestare attenzione alla guida di veicoli alti o motocicli e assicurare oggetti sciolti all'aperto.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Winde von 50 bis 70 km/h erwartet. Seien Sie vorsichtig beim Führen von hohen Fahrzeugen oder Motorrädern und sichern Sie lose Gegenstände im Freien.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается ветер от 50 до 70 км/ч. Будьте осторожны при вождении высоких транспортных средств или мотоциклов и закрепите предметы на улице.";
    if (idioma == 'pt')
      return "Esperam-se ventos entre 50 e 70 km/h nas próximas 24 horas. Tenha cuidado ao conduzir veículos altos ou motos e fixe objetos soltos no exterior.";
    if (idioma == 'ca')
      return "S'esperen vents d'entre 50 i 70 km/h en les pròximes 24 hores. Tingues precaució en circular amb vehicles alts o motos i assegura objectes solts en exteriors.";
    if (idioma == 'he')
      return "צפויות רוחות במהירות 50 עד 70 קמ\"ש ב-24 השעות הקרובות. נהג בזהירות ברכב גבוה או באופנוع ואבטח חפצים רופפים בחוץ.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується вітер від 50 до 70 км/год. Будьте обережні під час керування високим транспортом чи мотоциклами та закріпіть речі на вулиці.";
    if (idioma == 'ar')
      return "يُتوقع هبوب رياح تتراوح سرعتها بين 50 و70 كم/ساعة خلال الـ 24 ساعة القادمة. توخَ الحذر عند قيادة المركبات المرتفعة أو الدراجات، وثبّت الأشياء غير المستقرة بالخارج";
    if (idioma == 'zh')
      return "预计未来24小时内将出现50至70公里/小时的风。驾驶高大车辆或摩托车时请注意安全，并固定好室外的易碎物品";
    if (idioma == 'ko')
      return "향후 24시간 내에 50~70 km/h의 바람이 예상됩니다. 대형 차량이나 오토바이 운전 시 주의하고 실외의 물건들을 고정하세요";
    if (idioma == 'ja')
      return "今後24時間以内に風速50〜70 km/hの風が予想されます。車高の高い車やバイクの運転には注意し、屋外の荷物を固定してください";
    return "Winds of 50 to 70 km/h are expected in the next 24 hours. Take care when driving tall vehicles or motorcycles and secure loose objects outdoors.";
  }

  static String stringAlertWindSpeedOrange(String idioma) {
    if (idioma == 'es')
      return "Se esperan vientos de entre 70 y 90 km/h en las próximas 24 horas. Evita actividades al aire libre en zonas expuestas, retira objetos sueltos y extrema la precaución al conducir.";
    if (idioma == 'fr')
      return "Des vents de 70 à 90 km/h sont attendus dans les prochaines 24 heures. Évitez les activités en plein air dans les zones exposées, rangez les objets légers et redoublez de prudence au volant.";
    if (idioma == 'it')
      return "Sono previsti venti tra 70 e 90 km/h nelle prossime 24 ore. Evitare attività all'aperto in zone esposte, rimuovere oggetti sciolti e prestare massima attenzione alla guida.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Winde von 70 bis 90 km/h erwartet. Vermeiden Sie Aktivitäten im Freien in exponierten Bereichen, entfernen Sie lose Gegenstände und seien Sie besonders vorsichtig beim Fahren.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается ветер от 70 до 90 км/ч. Избегайте пребывания на открытом воздухе, уберите незакрепленные предметы и будьте осторожны за рулем.";
    if (idioma == 'pt')
      return "Esperam-se ventos entre 70 e 90 km/h nas próximas 24 horas. Evite atividades ao ar livre em zonas expostas, retire objetos soltos e extreme os cuidados ao conduzir.";
    if (idioma == 'ca')
      return "S'esperen vents d'entre 70 i 90 km/h en les pròximes 24 hores. Evita activitats a l'aire lliure en zones exposades, retira objectes solts i extrema la precaució en conduir.";
    if (idioma == 'he')
      return "צפויות רוחות במהירות 70 עד 90 קמ\"ש ב-24 השעות הקרובות. הימנע מפעילות בשטחים פתוחים חשופים, פנה חפצים רופפים ונקוט זהירות יתרה בנהיגה.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується вітер від 70 до 90 км/год. Уникайте перебування на відкритому просторі, приберіть хиткі предмети та будьте максимально уважні за кермом.";
    if (idioma == 'ar')
      return "يُتوقع هبوب رياح تتراوح سرعتها بين 70 و90 كم/ساعة خلال الـ 24 ساعة القادمة. تجنب الأنشطة الخارجية في المناطق المفتوحة، وأزل الأشياء الطائرة، وتوخَ الحذر الشديد أثناء القيادة";
    if (idioma == 'zh')
      return "预计未来24小时内将出现70至90公里/小时的风。请避免在开阔区域进行户外活动，收回室外杂物，并在驾驶时特别小心";
    if (idioma == 'ko')
      return "향후 24시간 내에 70~90 km/h의 강풍이 예상됩니다. 노출된 장소에서의 야외 활동을 자제하고, 날아갈 수 있는 물건을 정리하며 운전 시 각별히 주의하세요";
    if (idioma == 'ja')
      return "今後24時間以内に風速70〜90 km/hの強風が予想されます。開けた場所での屋外活動は避け、飛散物を確認し、運転の際は厳重に警戒してください";
    return "Winds of 70 to 90 km/h are expected in the next 24 hours. Avoid outdoor activities in exposed areas, remove loose objects and take extra care when driving.";
  }

  static String stringAlertWindSpeedRed(String idioma) {
    if (idioma == 'es')
      return "Se esperan vientos superiores a 90 km/h en las próximas 24 horas. Evita salir si no es necesario, aléjate de árboles y estructuras inestables, y no conduzcas vehículos vulnerables al viento.";
    if (idioma == 'fr')
      return "Des vents supérieurs à 90 km/h sont attendus dans les prochaines 24 heures. Évitez de sortir sauf nécessité, éloignez-vous des arbres et des structures instables, et ne conduisez pas de véhicules vulnérables au vent.";
    if (idioma == 'it')
      return "Sono previsti venti superiori a 90 km/h nelle prossime 24 ore. Evitare di uscire se non necessario, stare lontani da alberi e strutture instabili e non guidare veicoli vulnerabili al vento.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden Winde über 90 km/h erwartet. Vermeiden Sie es nach Möglichkeit, nach draußen zu gehen, halten Sie sich von Bäumen und instabilen Strukturen fern und führen Sie keine windanfälligen Fahrzeuge.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидается ветер скоростью более 90 км/ч. Не выходите на улицу без необходимости, держитесь подальше от деревьев и неустойчивых конструкций.";
    if (idioma == 'pt')
      return "Esperam-se ventos superiores a 90 km/h nas próximas 24 horas. Evite sair desnecessariamente, afaste-se de árvores e estruturas instáveis e não conduza veículos vulneráveis.";
    if (idioma == 'ca')
      return "S'esperen vents superiors a 90 km/h en les pròximes 24 hores. Evita sortir si no és necessari, allunya't d'arbres i estructures inestables, i no condueixis vehicles vulnerables al vent.";
    if (idioma == 'he')
      return "צפויות רוחות מעل 90 קמ\"ש ב-24 השעות הקרובות. הימנע מיציאה מיותרת, התרחק מעצים ומבנים ארעיים, ואל תנהг בכלי רכב הרגישים לרוח.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікується руйнівний вітер понад 90 км/год. Не виходьте на вулицю без нагальної потреби, тримайтеся подалі від дерев та нестійких конструкцій.";
    if (idioma == 'ar')
      return "يُتوقع هبوب رياح تتجاوز سرعتها 90 كم/ساعة خلال الـ 24 ساعة القادمة. تجنب الخروج إلا للضرورة القصوى، وابتعد عن الأشجار والمباني الهشة، ولا تَقُد مركبات معرضة للخطر";
    if (idioma == 'zh')
      return "预计未来24小时内将出现超过90公里/小时的强风。非必要请勿外出，远离树木和不稳固的建筑，请勿驾驶易受风力影响的车辆";
    if (idioma == 'ko')
      return "향후 24시간 내에 90 km/h 이상의 극심한 강풍이 예상됩니다. 불필요한 외출을 자제하고, 나무나 불안정한 구조물에서 멀리 떨어지며, 바람에 취약한 차량의 운행을 중단하세요";
    if (idioma == 'ja')
      return "今後24時間以内に風速90 km/h以上の猛烈な風が予想されます。不要不急の外出は避け、倒木や建造物の倒壊に警戒し、風に弱い車両の運転は控えてください";
    return "Winds above 90 km/h are expected in the next 24 hours. Avoid going out unless necessary, stay away from trees and unstable structures, and do not drive vehicles vulnerable to wind.";
  }

  static String stringAlertWindGustsYellow(String idioma) {
    if (idioma == 'es')
      return "Se esperan rachas máximas de entre 70 y 90 km/h en las próximas 24 horas. Ten cuidado con objetos sueltos en balcones, terrazas o exteriores.";
    if (idioma == 'fr')
      return "Des rafales maximales entre 70 et 90 km/h sont attendues dans les prochaines 24 heures. Faites attention aux objets non fixés sur les balcons, terrasses ou à l'extérieur.";
    if (idioma == 'it')
      return "Sono previste raffiche massime tra 70 e 90 km/h nelle prossime 24 ore. Fare attenzione agli oggetti sciolti su balconi, terrazze o aree esterne.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden maximale Böen von 70 bis 90 km/h erwartet. Achten Sie auf lose Gegenstände auf Balkonen, Terrassen oder im Freien.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидаются порывы ветра от 70 до 90 км/ч. Будьте осторожны с незакрепленными предметами на балконах, террасах и площадках.";
    if (idioma == 'pt')
      return "Esperam-se rajadas máximas entre 70 e 90 km/h nas próximas 24 horas. Atenção aos objetos soltos em varandas, terraços ou exteriores.";
    if (idioma == 'ca')
      return "S'esperen ràfegues màximes d'entre 70 i 90 km/h en les pròximes 24 hores. Tingues cura amb objectes solts en balcons, terrasses o exteriors.";
    if (idioma == 'he')
      return "צפויים משבי רוח מרביים של 70 עד 90 קמ\"ש ב-24 השעות הקרובות. שים לב לחפצים חופשיים במרפסות או בחצרות.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікуються пориви вітру від 70 до 90 км/год. Стежте за незакріпленими речами на балконах, терасах та відкритих зонах.";
    if (idioma == 'ar')
      return "يُتوقع تسجيل هبات رياح قصوى بين 70 و90 كم/ساعة خلال الـ 24 ساعة القادمة. انتبه للأشياء الطائرة في الشرفات والأسطح";
    if (idioma == 'zh') return "预计未来24小时内最大阵风将达到70至90公里/小时。请注意阳台、露台或室外的易散落物品";
    if (idioma == 'ko')
      return "향후 24시간 내에 70~90 km/h의 최대 돌풍이 예상됩니다. 발코니, 테라스 또는 실외의 물건들이 날아가지 않도록 주의하세요";
    if (idioma == 'ja')
      return "今後24時間以内に最大瞬間風速70〜90 km/hの突風が予想されます。ベランダやテラス、屋外の荷物の飛散に注意してください";
    return "Maximum gusts of 70 to 90 km/h are expected in the next 24 hours. Be careful with loose objects on balconies, terraces or outdoor areas.";
  }

  static String stringAlertWindGustsOrange(String idioma) {
    if (idioma == 'es')
      return "Se esperan rachas máximas de entre 90 y 120 km/h en las próximas 24 horas. Evita zonas con árboles o construcciones inestables y refuerza puertas y ventanas.";
    if (idioma == 'fr')
      return "Des rafales maximales entre 90 et 120 km/h sont attendues dans les prochaines 24 heures. Évitez les zones arborées ou les structures instables, et renforcez les portes et fenêtres.";
    if (idioma == 'it')
      return "Sono previste raffiche massime tra 90 e 120 km/h nelle prossime 24 ore. Evitare aree con alberi o strutture instabili e rinforzare porte e finestre.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden maximale Böen von 90 bis 120 km/h erwartet. Meiden Sie Bereiche mit Bäumen oder instabilen Strukturen und sichern Sie Türen und Fenster.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидаются порывы ветра от 90 до 120 км/ч. Избегайте мест с деревьями или шаткими постройками, укрепите окна и двери.";
    if (idioma == 'pt')
      return "Esperam-se rajadas máximas entre 90 e 120 km/h nas próximas 24 horas. Evite zonas com árvores ou estruturas instáveis e reforce portas e janelas.";
    if (idioma == 'ca')
      return "S'esperen ràfegues màximes d'entre 90 i 120 km/h en les pròximes 24 hores. Evita zones amb arbres o construccions inestables i reforça portes i finestres.";
    if (idioma == 'he')
      return "צפויים משבי רוח מרביים של 90 עד 120 קמ\"ש ב-24 השעות הקרובות. התרחק מאזורי עצים או מבנים רעועים וחזק פתחים.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікуються пориви вітру від 90 до 120 км/год. Уникайте ділянок із деревами чи хитками спорудами, зміцніть вікна та двері.";
    if (idioma == 'ar')
      return "يُتوقع تسجيل هبات رياح قصوى بين 90 و120 كم/ساعة خلال الـ 24 ساعة القادمة. تجنب التواجد قرب الأشجار أو الأبنية غير المستقرة، وحكّم إغلاق الأبواب والنوافذ";
    if (idioma == 'zh')
      return "预计未来24小时内最大阵风将达到90至120公里/小时。请远离树木或不稳固的建筑物，并加固门窗";
    if (idioma == 'ko')
      return "향후 24시간 내에 90~120 km/h의 최대 돌풍이 예상됩니다. 나무가 많은 곳이나 불안정한 건축물 주변을 피하고 문과 창문을 점검하세요";
    if (idioma == 'ja')
      return "今後24時間以内に最大瞬間風速90〜120 km/hの非常に強い突風が予想されます。樹木や不安定な建造物の近くには近づかず、窓やドアを補強してください";
    return "Maximum gusts of 90 to 120 km/h are expected in the next 24 hours. Avoid areas with trees or unstable structures and reinforce doors and windows.";
  }

  static String stringAlertWindGustsRed(String idioma) {
    if (idioma == 'es')
      return "Se esperan rachas máximas superiores a 120 km/h en las próximas 24 horas. Permanece en un lugar seguro, aléjate de ventanas y evita desplazamientos innecesarios.";
    if (idioma == 'fr')
      return "Des rafales maximales supérieures à 120 km/h sont attendues dans les prochaines 24 heures. Restez dans un endroit sûr, éloignez-vous des fenêtres et évitez les déplacements inutiles.";
    if (idioma == 'it')
      return "Sono previste raffiche massime superiori a 120 km/h nelle prossime 24 ore. Rimanere in un luogo sicuro, allontanarsi dalle finestre ed evitare spostamenti non necessari.";
    if (idioma == 'de')
      return "In den nächsten 24 Stunden werden maximale Böen von über 120 km/h erwartet. Bleiben Sie an einem sicheren Ort, halten Sie sich von Fenstern fern und vermeiden Sie unnötige Wege.";
    if (idioma == 'ru')
      return "В ближайшие 24 часа ожидаются порывы ветра более 120 км/ч. Оставайтесь в безопасном месте, держитесь подальше от окон и избегайте поездок.";
    if (idioma == 'pt')
      return "Esperam-se rajadas máximas superiores a 120 km/h nas próximas 24 horas. Permaneça em local seguro, afaste-se de janelas e evite deslocamentos.";
    if (idioma == 'ca')
      return "S'esperen ràfegues màximes superiors a 120 km/h en les pròximes 24 hores. Roman en un lloc segur, allunya't de finestres i evita desplaçaments innecessaris.";
    if (idioma == 'he')
      return "צפויים משבי רוח מרביים מעל 120 קמ\"ש ב-24 השעות הקרובות. שהה במרחב מוגן ובטוח, התרחק מחלונות ומנע נסיעות שאינן דחופות.";
    if (idioma == 'uk')
      return "У найближчі 24 години очікуються пориви вітру понад 120 км/год. Перебувайте в безпечному місці, тримайтеся подалі від вікон та скасуйте будь-які поїздки.";
    if (idioma == 'ar')
      return "يُتوقع تسجيل هبات رياح قصوى تتجاوز 120 كم/ساعة خلال الـ 24 ساعة القادمة. ابقَ في مكان آمن تماماً، وابتعد عن النوافذ وتجنب أي تنقلات غير ضرورية";
    if (idioma == 'zh')
      return "预计未来24小时内最大阵风将超过120公里/小时。请待 na 安全的地方，远离窗户，避免不必要的出行";
    if (idioma == 'ko')
      return "향후 24시간 내에 120 km/h를 초과하는 파괴적인 돌풍이 예상됩니다. 안전한 실내에 머무르고, 창문에서 멀리 떨어지며, 불필요한 이동을 전면 취소하세요";
    if (idioma == 'ja')
      return "今後24時間以内に最大瞬間風速120 km/h以上の猛烈な突風が予想されます。安全な場所に滞在し、窓から離れ、不要不急の移動は避けてください";
    return "Maximum gusts above 120 km/h are expected in the next 24 hours. Stay in a safe place, keep away from windows and avoid unnecessary travel.";
  }

  static String stringAlertSnowYellow(String idioma) {
    if (idioma == 'es')
      return "Se esperan acumulaciones de nieve de entre 5 y 10 cm. Tenga precaución al desplazarse.";
    if (idioma == 'fr')
      return "Des accumulations de neige entre 5 et 10 cm sont attendues. Soyez prudent lors de vos déplacements.";
    if (idioma == 'it')
      return "Sono previsti accumuli di neve tra 5 e 10 cm. Fare attenzione durante gli spostamenti.";
    if (idioma == 'de')
      return "Es werden Schneemengen zwischen 5 und 10 cm erwartet. Seien Sie vorsichtig im Verkehr.";
    if (idioma == 'ru')
      return "Ожидается накопление снега от 5 до 10 см. Будьте осторожны при передвижении.";
    if (idioma == 'pt')
      return "Esperam-se acumulações de neve entre 5 e 10 cm. Tenha cuidado nas deslocações.";
    if (idioma == 'ca')
      return "S'esperen acumulacions de neu d'entre 5 i 10 cm. Tingueu precaució en els desplaçaments.";
    if (idioma == 'he')
      return "צפויות הצטברויות שלג בין 5 ל-10 ס\"מ. יש לנקוט זהירות בדרכים.";
    if (idioma == 'uk')
      return "Очікується накопичення снігу від 5 до 10 см. Будьте обережні під час пересування.";
    if (idioma == 'ar')
      return "من المتوقع تراكم الثلوج بين 5 و 10 سم. يرجى توخي الحذر عند التنقل.";
    if (idioma == 'zh') return "预计积雪量在5至10厘米之间。出行请注意安全。";
    if (idioma == 'ko') return "5~10cm의 눈이 쌓일 것으로 예상됩니다. 이동 시 주의하세요.";
    if (idioma == 'ja') return "5〜10cmの積雪が予想されます。移動の際はご注意ください。";
    return "Snow accumulations between 5 and 10 cm are expected. Exercise caution when traveling.";
  }

  static String stringAlertSnowOrange(String idioma) {
    if (idioma == 'es')
      return "Se esperan acumulaciones de nieve de entre 10 y 20 cm. Evite desplazamientos innecesarios.";
    if (idioma == 'fr')
      return "Des accumulations de neige entre 10 et 20 cm sont attendues. Évitez les déplacements inutiles.";
    if (idioma == 'it')
      return "Sono previsti accumuli di neve tra 10 e 20 cm. Evitare spostamenti non necessari.";
    if (idioma == 'de')
      return "Es werden Schneemengen zwischen 10 und 20 cm erwartet. Vermeiden Sie unnötige Fahrten.";
    if (idioma == 'ru')
      return "Ожидается накопление снега от 10 до 20 см. Избегайте ненужных поездок.";
    if (idioma == 'pt')
      return "Esperam-se acumulações de neve entre 10 e 20 cm. Evite deslocações desnecessárias.";
    if (idioma == 'ca')
      return "S'esperen acumulacions de neu d'entre 10 i 20 cm. Eviteu els desplaçaments innecessaris.";
    if (idioma == 'he')
      return "צפויות הצטברויות שלג בין 10 ל-20 ס\"מ. הימנעו מנסיעות שאינן הכרחיות.";
    if (idioma == 'uk')
      return "Очікується накопичення снігу від 10 до 20 см. Уникайте непотрібних поїздок.";
    if (idioma == 'ar')
      return "من المتوقع تراكم الثلوج بين 10 و 20 سم. تجنب التنقلات غير الضرورية.";
    if (idioma == 'zh') return "预计积雪量在10至20厘米之间。请避免不必要的出行。";
    if (idioma == 'ko') return "10~20cm의 눈이 쌓일 것으로 예상됩니다. 불필요한 이동을 자제하세요.";
    if (idioma == 'ja') return "10〜20cmの積雪が予想されます。不要不急の外出は控えてください。";
    return "Snow accumulations between 10 and 20 cm are expected. Avoid unnecessary travel.";
  }

  static String stringAlertSnowRed(String idioma) {
    if (idioma == 'es')
      return "Se esperan acumulaciones de nieve superiores a 20 cm. Peligro extremo, no viaje.";
    if (idioma == 'fr')
      return "Des accumulations de neige supérieures à 20 cm sont attendues. Danger extrême, ne voyagez pas.";
    if (idioma == 'it')
      return "Sono previsti accumuli di neve superiori a 20 cm. Pericolo estremo, non mettersi in viaggio.";
    if (idioma == 'de')
      return "Es werden Schneemengen von über 20 cm erwartet. Extreme Gefahr, fahren Sie nicht.";
    if (idioma == 'ru')
      return "Ожидается накопление снега более 20 см. Чрезвычайная опасность, не выезжайте.";
    if (idioma == 'pt')
      return "Esperam-se acumulações de neve superiores a 20 cm. Perigo extremo, não viaje.";
    if (idioma == 'ca')
      return "S'esperen acumulacions de neu superiors a 20 cm. Perill extrem, no viatgeu.";
    if (idioma == 'he')
      return "צפויות הצטברויות שלג של מעל 20 ס\"מ. סכנה חמורה, אין לנסוע.";
    if (idioma == 'uk')
      return "Очікується накопичення снігу понад 20 см. Надзвичайна небезпека, не виїжджайте.";
    if (idioma == 'ar')
      return "من المتوقع تراكم الثلوج بأكثر من 20 سم. خطر شديد، لا تسافر.";
    if (idioma == 'zh') return "预计积雪量将超过20厘米。极度危险，请勿出行。";
    if (idioma == 'ko') return "20cm 이상의 눈이 쌓일 것으로 예상됩니다. 매우 위험하므로 이동하지 마세요.";
    if (idioma == 'ja') return "20cm以上の積雪が予想されます。極めて危険ですので、移動しないでください。";
    return "Snow accumulations of more than 20 cm are expected. Extreme danger, do not travel.";
  }

  static String stringCheckYourConextion(String idioma) {
    if (idioma == 'es')
      return 'Comprueba tu conexión a internet e inténtalo de nuevo';
    if (idioma == 'fr')
      return 'Veuillez vérifier votre connexion Internet et réessayer';
    if (idioma == 'it')
      return 'Controlla la tua connessione Internet e riprova';
    if (idioma == 'de')
      return 'Bitte überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut';
    if (idioma == 'ru')
      return 'Проверьте подключение к интернету и повторите попытку';
    if (idioma == 'pt')
      return 'Verifique sua conexão com a internet e tente novamente';
    if (idioma == 'ca')
      return 'Comprova la teva connexió a internet i torna-ho a intentar';
    if (idioma == 'he') return 'אנא בדוק את חיבור האינטרנט ונסה שנית';
    if (idioma == 'uk')
      return 'Перевірте підключення до інтернету та спробуйте ще раз';
    if (idioma == 'ar')
      return 'يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى';
    if (idioma == 'zh') return '请检查您的网络连接并重试';
    if (idioma == 'ko') return '인터넷 연결을 확인하고 다시 시도하세요';
    if (idioma == 'ja') return 'インターネット接続を確認して、もう一度お試しください';
    return 'Check your internet connection and try again';
  }

  static String stringHour(String idioma) {
    if (idioma == 'es') return 'Hora';
    if (idioma == 'fr') return 'Heure';
    if (idioma == 'it') return 'Ora';
    if (idioma == 'de') return 'Stunde';
    if (idioma == 'ru') return 'Час';
    if (idioma == 'pt') return 'Hora';
    if (idioma == 'ca') return 'Hora';
    if (idioma == 'he') return 'שעה';
    if (idioma == 'uk') return 'Година';
    if (idioma == 'ar') return 'ساعة';
    if (idioma == 'zh') return '小时'; // Chino Mandarín
    if (idioma == 'ko') return '시간';
    if (idioma == 'ja') return '時間';
    return 'Hour';
  }

  static List<FlSpot> getPuntosRayosUva(WeatherProvider weatherProvider) {
    List<FlSpot> puntosRayosUva = [];

    // Pillamos las próximas 24 horas exactas de tu API
    final totalHoras = weatherProvider.tiempoHoras!.time.take(24).length;

    for (var i = 0; i < totalHoras; i++) {
      if (i == 0) {
        puntosRayosUva.add(
          FlSpot(i.toDouble(), weatherProvider.tiempoActual!.current.uvIndex!),
        );
      } else {
        puntosRayosUva.add(
          FlSpot(i.toDouble(), weatherProvider.tiempoHoras!.uvIndex[i]),
        );
      }
    }
    return puntosRayosUva;
  }

  static List<double> getAmountRainData12hrs(
    WeatherProvider? weatherProvider,
    TiempoHoras? tiempoHoras,
  ) {
    return weatherProvider != null
        ? weatherProvider.tiempoHoras!.precipitation.take(8).toList()
        : tiempoHoras!.precipitation.take(8).toList();
  }

  static List<LluviaLevelModel> getRainLevelData(
    WeatherProvider? weatherProvider,
    TiempoHoras? tiempoHoras,
  ) {
    int i = 0;
    List<LluviaLevelModel> listaADevolver = [];
    List<double> amountRainData = getAmountRainData12hrs(
      weatherProvider,
      tiempoHoras,
    );
    List<String> hours = weatherProvider != null
        ? weatherProvider.tiempoHoras!.time.take(12).toList()
        : tiempoHoras!.time.take(12).toList();

    amountRainData.forEach((rainData) {
      if (rainData >= 60) {
        listaADevolver.add(LluviaLevelModel(nivelLluvia: 5, hora: hours[i]));
      } else if (rainData >= 30) {
        listaADevolver.add(LluviaLevelModel(nivelLluvia: 4, hora: hours[i]));
      } else if (rainData >= 10) {
        listaADevolver.add(LluviaLevelModel(nivelLluvia: 3, hora: hours[i]));
      } else if (rainData >= 2) {
        listaADevolver.add(LluviaLevelModel(nivelLluvia: 2, hora: hours[i]));
      } else if (rainData >= 0.1) {
        listaADevolver.add(LluviaLevelModel(nivelLluvia: 1, hora: hours[i]));
      } else {
        listaADevolver.add(LluviaLevelModel(nivelLluvia: 0, hora: hours[i]));
      }
      i++;
    });

    return listaADevolver;
  }

  static Widget devolverPrevisionGraficaLluvia(
    double screenWidth,
    WeatherProvider weatherProvider,
    String idioma,
  ) {
    List<LluviaLevelModel> rainBarCharData = getRainLevelData(
      weatherProvider,
      null,
    );

    if (rainBarCharData.isEmpty ||
        !rainBarCharData.any((rainData) => rainData.nivelLluvia >= 1)) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            children: [
              Text(
                Utils.mensajeLluviaDinamico(rainBarCharData, idioma),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(
                height: 200,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width:
                        rainBarCharData.length *
                        60.0, // Subido un poco para dar aire a las etiquetas
                    child: BarChart(
                      BarChartData(
                        minY: 0,
                        maxY: 6,
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (group) => Colors.black87,
                            tooltipMargin: 10,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final index = group.x;
                              if (index < 0 || index >= rainBarCharData.length)
                                return null;

                              final horaReal = rainBarCharData[index].hora
                                  .substring(11, 13);

                              return BarTooltipItem(
                                '${Utils.stringHour(idioma)}: $horaReal:00\n',
                                const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        '${Utils.stringRain(idioma)}: ${getAmountRainData12hrs(weatherProvider, null)[index]} l/m²',
                                    style: const TextStyle(
                                      color: Colors.lightBlueAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),

                          // 👇 AQUÍ SE CONFIGURA EL EJE CON TUS NUEVOS TEXTOS TRADUCIDOS
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize:
                                  65, // Aumentado para que los textos largos no se corten
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                String textoNivel = '';

                                switch (value.toInt()) {
                                  case 1:
                                    if (idioma == 'es')
                                      textoNivel = 'Débil';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Légère';
                                    else if (idioma == 'it')
                                      textoNivel = 'Leggera';
                                    else if (idioma == 'de')
                                      textoNivel = 'Leicht';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Слабый';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Fraca';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Feble';
                                    else if (idioma == 'he')
                                      textoNivel = 'קל';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Слабкий';
                                    else if (idioma == 'ar')
                                      textoNivel = 'خفيف';
                                    else if (idioma == 'zh')
                                      textoNivel = '小雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '약함';
                                    else if (idioma == 'ja')
                                      textoNivel = '弱い';
                                    else
                                      textoNivel = 'Light';
                                    break;
                                  case 2:
                                    if (idioma == 'es')
                                      textoNivel = 'Moderada';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Modérée';
                                    else if (idioma == 'it')
                                      textoNivel = 'Moderata';
                                    else if (idioma == 'de')
                                      textoNivel = 'Mäßig';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Умеренный';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Moderada';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Moderat';
                                    else if (idioma == 'he')
                                      textoNivel = 'מתון';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Помірний';
                                    else if (idioma == 'ar')
                                      textoNivel = 'متوسط';
                                    else if (idioma == 'zh')
                                      textoNivel = '中雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '보통';
                                    else if (idioma == 'ja')
                                      textoNivel = 'やや強い';
                                    else
                                      textoNivel = 'Moderate';
                                    break;
                                  case 3:
                                    if (idioma == 'es')
                                      textoNivel = 'Fuerte';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Forte';
                                    else if (idioma == 'it')
                                      textoNivel = 'Forte';
                                    else if (idioma == 'de')
                                      textoNivel = 'Stark';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Сильный';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Forte';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Fort';
                                    else if (idioma == 'he')
                                      textoNivel = 'חזק';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Сильний';
                                    else if (idioma == 'ar')
                                      textoNivel = 'قوي';
                                    else if (idioma == 'zh')
                                      textoNivel = '大雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '강함';
                                    else if (idioma == 'ja')
                                      textoNivel = '強い';
                                    else
                                      textoNivel = 'Heavy';
                                    break;
                                  case 4:
                                    if (idioma == 'es')
                                      textoNivel = 'Intensa';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Intense';
                                    else if (idioma == 'it')
                                      textoNivel = 'Molto forte';
                                    else if (idioma == 'de')
                                      textoNivel = 'Heftig';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Интенсив.';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Intensa';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Intens';
                                    else if (idioma == 'he')
                                      textoNivel = 'עז';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Інтенсив.';
                                    else if (idioma == 'ar')
                                      textoNivel = 'شديد';
                                    else if (idioma == 'zh')
                                      textoNivel = '暴雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '매우강함';
                                    else if (idioma == 'ja')
                                      textoNivel = '激しい';
                                    else
                                      textoNivel = 'Intense';
                                    break;
                                  case 5:
                                    if (idioma == 'es')
                                      textoNivel = 'Extrema';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Violente';
                                    else if (idioma == 'it')
                                      textoNivel = 'Estrema';
                                    else if (idioma == 'de')
                                      textoNivel = 'Extrem';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Экстрем.';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Extrema';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Extrem';
                                    else if (idioma == 'he')
                                      textoNivel = 'קיצוני';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Екстрем.';
                                    else if (idioma == 'ar')
                                      textoNivel = 'عنيف';
                                    else if (idioma == 'zh')
                                      textoNivel = '特大暴雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '극심함';
                                    else if (idioma == 'ja')
                                      textoNivel = '猛烈な';
                                    else
                                      textoNivel = 'Extreme';
                                    break;
                                  default:
                                    return const SizedBox.shrink(); // Para el nivel 0 no pintamos texto en el eje
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(right: 4.0),
                                  child: Text(
                                    textoNivel,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.end,
                                  ),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 35,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 ||
                                    index >= rainBarCharData.length) {
                                  return const SizedBox.shrink();
                                }

                                final horaReal =
                                    rainBarCharData[index].hora.substring(
                                      11,
                                      13,
                                    ) +
                                    ":00";

                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    horaReal,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.withOpacity(0.1),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: List.generate(rainBarCharData.length, (
                          index,
                        ) {
                          final item = rainBarCharData[index];
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: item.nivelLluvia.toDouble(),
                                color: Colors.blue.withOpacity(0.7),
                                width: 14,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(4),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String mensajeLluviaDinamico(
    List<LluviaLevelModel> rainBarCharData,
    String idioma,
  ) {
    if (rainBarCharData.isEmpty) return "";

    String mensajeADevolver = "";

    // Contamos cuántas horas de margen plano
    int horasHastaLluvia = rainBarCharData
        .takeWhile((rainData) => rainData.nivelLluvia == 0)
        .length;

    // Contamos el total de horas que van a tener lluvia en la predicción
    int horasDeLluvia = rainBarCharData
        .takeWhile((rainData) => rainData.nivelLluvia >= 1)
        .length;

    if (horasHastaLluvia > 0) {
      if (horasHastaLluvia == 1) {
        if (idioma == 'es')
          mensajeADevolver = 'La lluvia comenzará en menos de una hora';
        if (idioma == 'fr')
          mensajeADevolver = 'La pluie commencera dans moins d\'une heure';
        if (idioma == 'it')
          mensajeADevolver = 'La pioggia inizierà in meno di un\'ora';
        if (idioma == 'de')
          mensajeADevolver = 'Der Regen beginnt in weniger als einer Stunde';
        if (idioma == 'ru')
          mensajeADevolver = 'Дождь начнется меньше чем через час';
        if (idioma == 'pt')
          mensajeADevolver = 'A chuva começará em menos de uma hora';
        if (idioma == 'ca')
          mensajeADevolver = 'La pluja començarà en menys d\'una hora';
        if (idioma == 'he') mensajeADevolver = 'הגשם יתחיל בעוד פחות משעה';
        if (idioma == 'uk')
          mensajeADevolver = 'Дощ почнеться менш ніж через годину';
        if (idioma == 'ar') mensajeADevolver = 'سيبدأ المطر خلال أقل من ساعة';
        if (idioma == 'zh') mensajeADevolver = '降雨将在不到一小时内开始';
        if (idioma == 'ko') mensajeADevolver = '한 시간 이내에 비가 시작될 예정입니다';
        if (idioma == 'ja') mensajeADevolver = '1時間以内に雨が降り始める見込みです';
        if (mensajeADevolver.isEmpty)
          mensajeADevolver = 'Rain will start in less than an hour';
      } else {
        // Si quedan 2 o más horas
        if (idioma == 'es')
          mensajeADevolver = 'La lluvia comenzará en $horasHastaLluvia horas';
        if (idioma == 'fr')
          mensajeADevolver =
              'La pluie commencera dans $horasHastaLluvia heures';
        if (idioma == 'it')
          mensajeADevolver = 'La pioggia inizierà tra $horasHastaLluvia ore';
        if (idioma == 'de')
          mensajeADevolver = 'Der Regen beginnt in $horasHastaLluvia Stunden';
        if (idioma == 'ru')
          mensajeADevolver = 'Дождь начнется через $horasHastaLluvia ч.';
        if (idioma == 'pt')
          mensajeADevolver = 'A chuva começará em $horasHastaLluvia horas';
        if (idioma == 'ca')
          mensajeADevolver = 'La pluja començarà en $horasHastaLluvia hores';
        if (idioma == 'he')
          mensajeADevolver = 'הגשם יתחיל בעוד $horasHastaLluvia שעות';
        if (idioma == 'uk')
          mensajeADevolver = 'Дощ почнеться через $horasHastaLluvia год.';
        if (idioma == 'ar')
          mensajeADevolver = 'سيبدأ المطر خلال $horasHastaLluvia ساعات';
        if (idioma == 'zh') mensajeADevolver = '降雨将在 $horasHastaLluvia 小时内开始';
        if (idioma == 'ko') mensajeADevolver = '$horasHastaLluvia时间后开始下雨';
        if (idioma == 'ja')
          mensajeADevolver = '$horasHastaLluvia時間後に雨が降り始める見込みです';
        if (mensajeADevolver.isEmpty)
          mensajeADevolver = 'Rain will start in $horasHastaLluvia hours';
      }
    } else if (horasDeLluvia > 0) {
      if (horasDeLluvia == 1) {
        // CUANDO SOLO QUEDA UNA HORA DE LLUVIA
        if (idioma == 'es')
          mensajeADevolver = 'La lluvia continuará durante la próxima hora';
        if (idioma == 'fr')
          mensajeADevolver = 'La pluie continuera pendant la prochaine heure';
        if (idioma == 'it')
          mensajeADevolver = 'La pioggia continuerà nella prossima ora';
        if (idioma == 'de')
          mensajeADevolver = 'Der Regen wird in der nächsten Stunde anhalten';
        if (idioma == 'ru')
          mensajeADevolver = 'Дождь продолжится в ближайший час';
        if (idioma == 'pt')
          mensajeADevolver = 'A chuva continuará na próxima hora';
        if (idioma == 'ca')
          mensajeADevolver = 'La pluja continuarà durant la pròxima hora';
        if (idioma == 'he') mensajeADevolver = 'הגشם יימשך במהלך השעה הקרובה';
        if (idioma == 'uk')
          mensajeADevolver = 'Дощ триватиме протягом наступної години';
        if (idioma == 'ar')
          mensajeADevolver = 'سيستمر المطر خلال الساعة القادمة';
        if (idioma == 'zh') mensajeADevolver = '降雨将持续接下来的一个小时';
        if (idioma == 'ko') mensajeADevolver = '앞으로 한 시간 동안 비가 계속될 예정입니다';
        if (idioma == 'ja') mensajeADevolver = '今後1時間、雨が降り続く見込みです';
        if (mensajeADevolver.isEmpty)
          mensajeADevolver = 'Rain will continue for the next hour';
      } else {
        // CUANDO QUEDAN DOS O MÁS HORAS
        if (idioma == 'es')
          mensajeADevolver =
              'La lluvia continuará durante las próximas $horasDeLluvia horas';
        if (idioma == 'fr')
          mensajeADevolver =
              'La pluie continuera pendant les $horasDeLluvia prochaines heures'; // Corregido "próximas" en español que se había colado
        if (idioma == 'it')
          mensajeADevolver =
              'La pioggia continuerà nelle prossime $horasDeLluvia ore';
        if (idioma == 'de')
          mensajeADevolver =
              'Der Regen wird in den nächsten $horasDeLluvia Stunden anhalten'; // Corregido el return intruso
        if (idioma == 'ru')
          mensajeADevolver = 'Дождь продолжится в ближайшие $horasDeLluvia ч.';
        if (idioma == 'pt')
          mensajeADevolver =
              'A chuva continuará nas próximas $horasDeLluvia horas';
        if (idioma == 'ca')
          mensajeADevolver =
              'La pluja continuarà durant les pròximes $horasDeLluvia hores';
        if (idioma == 'he')
          mensajeADevolver = 'הגשם יימשך במהלך $horasDeLluvia השעות הקרובות';
        if (idioma == 'uk')
          mensajeADevolver =
              'Дощ триватиме протягом наступних $horasDeLluvia год.';
        if (idioma == 'ar')
          mensajeADevolver =
              'سيستمر المطر خلال الـ $horasDeLluvia ساعة القادمة';
        if (idioma == 'zh') mensajeADevolver = '降雨将持续接下来的 $horasDeLluvia 小时';
        if (idioma == 'ko')
          mensajeADevolver = '앞으로 $horasDeLluvia시간 동안 비가 계속될 예정입니다';
        if (idioma == 'ja') mensajeADevolver = '今後$horasDeLluvia時間、雨が降り続く見込みです';
        if (mensajeADevolver.isEmpty)
          mensajeADevolver =
              'Rain will continue for the next $horasDeLluvia hours';
      }
    }

    if (rainBarCharData.any((rainData) => rainData.nivelLluvia >= 4)) {
      String avisoAguaceros = "";
      if (idioma == 'es') avisoAguaceros = '. Se esperan fuertes aguaceros';
      if (idioma == 'fr') avisoAguaceros = '. De fortes averses sont attendues';
      if (idioma == 'it') avisoAguaceros = '. Sono previsti forti rovesci';
      if (idioma == 'de')
        avisoAguaceros = '. Es werden starke Regenschauer erwartet';
      if (idioma == 'ru') avisoAguaceros = '. Ожидаются сильные ливни';
      if (idioma == 'pt') avisoAguaceros = '. Esperam-se fortes aguaceiros';
      if (idioma == 'ca') avisoAguaceros = '. S\'esperen forts ruixats';
      if (idioma == 'he') avisoAguaceros = '. צפויים ממטרים עזים';
      if (idioma == 'uk') avisoAguaceros = '. Очікуються сильні зливи';
      if (idioma == 'ar') avisoAguaceros = '. يُتوقع هطول زخات مطر غزيرة';
      if (idioma == 'zh') avisoAguaceros = '。预计会有强阵雨';
      if (idioma == 'ko') avisoAguaceros = '. 강한 소나기가 예상됩니다';
      if (idioma == 'ja') avisoAguaceros = '。激しい大雨が予想されます';
      if (avisoAguaceros.isEmpty)
        avisoAguaceros = '. Heavy downpours are expected';

      mensajeADevolver += avisoAguaceros;
    }

    return mensajeADevolver;
  }

  static String stringRain(String idioma) {
    if (idioma == 'es') return 'Lluvia';
    if (idioma == 'fr') return 'Pluie';
    if (idioma == 'it') return 'Pioggia';
    if (idioma == 'de') return 'Regen';
    if (idioma == 'ru') return 'Дождь';
    if (idioma == 'pt') return 'Chuva';
    if (idioma == 'ca') return 'Pluja';
    if (idioma == 'he') return 'גשם';
    if (idioma == 'uk') return 'Дощ';
    if (idioma == 'ar') return 'مطر';
    if (idioma == 'zh') return '降雨'; // Chino Mandarín
    if (idioma == 'ko') return '비';
    if (idioma == 'ja') return '雨';
    return 'Rain';
  }

  static String stringErrorApp(String idioma) {
    if (idioma == 'es')
      return 'Error en la aplicación. Cierre la app y vuelva a abrirla';
    if (idioma == 'fr')
      return 'Erreur dans l\'application. Fermez l\'application et rouvrez-la';
    if (idioma == 'it') return 'Errore nell\'app. Chiudi l\'app e riaprila';
    if (idioma == 'de')
      return 'Ein Fehler ist aufgetreten. Schließen Sie die App und öffnen Sie sie erneut';
    if (idioma == 'ru')
      return 'Ошибка в приложении. Закройте приложение и откройте его снова';
    if (idioma == 'pt')
      return 'Erro no aplicativo. Feche o app e abra novamente';
    if (idioma == 'ca')
      return 'Error a l\'aplicació. Tanqueu l\'aplicació i torneu-la a obrir';
    if (idioma == 'he') return 'שגיאה באפליקציה. סגור את האפליקציה ופתח שוב';
    if (idioma == 'uk')
      return 'Помилка в додатку. Закрийте додаток і відкрийте його знову';
    if (idioma == 'ar')
      return 'حدث خطأ في التطبيق. أغلق التطبيق وافتحه مرة أخرى';
    if (idioma == 'zh') return '应用程序出现错误。请关闭应用并重新打开';
    if (idioma == 'ko') return '앱에 오류가 발생했습니다. 앱을 닫고 다시 열어주세요';
    if (idioma == 'ja') return 'アプリでエラーが発生しました。アプリを閉じて再度開いてください';
    return 'An error has occurred in the app. Close the app and open it again';
  }

  static String stringErrorTimeout(String idioma) {
    if (idioma == 'es')
      return 'Está tardando demasiado, compruebe su conexión a internet, cierre la app y vuelva a abrirla';
    if (idioma == 'fr')
      return 'Cela prend trop de temps, vérifiez votre connexion internet, fermez l\'application et rouvrez-la';
    if (idioma == 'it')
      return 'Ci sta mettendo troppo tempo, controlla la tua connessione internet, chiudi l\'app e riaprila';
    if (idioma == 'de')
      return 'Es dauert zu lange. Bitte überprüfen Sie Ihre Internetverbindung, schließen Sie die App und öffnen Sie sie erneut';
    if (idioma == 'ru')
      return 'Занимает слишком много времени, проверьте подключение к интернету, закройте приложение и откройте его снова';
    if (idioma == 'pt')
      return 'Está demorando muito. Verifique sua conexão com a internet, feche o app e abra novamente';
    if (idioma == 'ca')
      return 'Està trigant massa, comproveu la connexió a internet, tanqueu l\'aplicació i torneu-la a obrir';
    if (idioma == 'he')
      return 'זה לוקח יותר מדי זמן, בדוק את חיבור האינטרנט שלך, סגור את האפליקציה ופתח שוב';
    if (idioma == 'uk')
      return 'Займає надто багато часу, перевірте підключення до інтернету, закрийте додаток і відкрийте його знову';
    if (idioma == 'ar')
      return 'يستغرق الأمر وقتاً طويلاً، تحقق من اتصالك بالإنترنت، أغلق التطبيق وافتحه مرة أخرى';
    if (idioma == 'zh') return '响应时间过长，请检查您的网络连接，关闭应用并重新打开';
    if (idioma == 'ko') return '시간이 너무 오래 걸립니다. 인터넷 연결을 확인하고 앱을 닫은 후 다시 열어주세요';
    if (idioma == 'ja') return '時間がかかりすぎています。インターネット接続を確認し、アプリを閉じて再度開いてください';
    return 'It is taking a long time, check your internet connection, close the app and open it again';
  }

  static String dynamicStringSplashScreen(String idioma, double value) {
    if (value > 25.0 && value <= 87.5) {
      return stringGettingData(idioma);
    } else if (value == 0.0 || value == 12.5) {
      return stringCheckingUpdates(idioma);
    } else if (value == 25) {
      return stringCheckingLocation(idioma);
    } else {
      /*Valor por defecto*/
      return stringLoading(idioma);
    }
  }

  static String stringCheckingLocation(String idioma) {
    if (idioma == 'es') return 'Comprobando ubicación y permisos...';
    if (idioma == 'fr')
      return 'Vérification de l\'emplacement et des autorisations...';
    if (idioma == 'it') return 'Controllo della posizione e dei permessi...';
    if (idioma == 'de')
      return 'Standort und Berechtigungen werden überprüft...';
    if (idioma == 'ru') return 'Проверка местоположения и разрешений...';
    if (idioma == 'pt') return 'Verificando localização e permissões...';
    if (idioma == 'ca') return 'Comprovant la ubicació i els permisos...';
    if (idioma == 'he') return 'בודק מיקום והרשאות...';
    if (idioma == 'uk') return 'Перевірка місцезнаходження та дозволів...';
    if (idioma == 'ar') return 'جاري التحقق من الموقع والأذونات...';
    if (idioma == 'zh') return '正在检查位置和权限...';
    if (idioma == 'ko') return '위치 및 권한 확인 중...';
    if (idioma == 'ja') return '位置情報と権限を確認中...';
    return 'Checking location and permissions...';
  }

  static String stringGettingData(String idioma) {
    if (idioma == 'es') return 'Obteniendo datos...';
    if (idioma == 'fr') return 'Obtention des données...';
    if (idioma == 'it') return 'Recupero dati...';
    if (idioma == 'de') return 'Daten werden abgerufen...';
    if (idioma == 'ru') return 'Получение данных...';
    if (idioma == 'pt') return 'Obtendo dados...';
    if (idioma == 'ca') return 'Obtenint dades...';
    if (idioma == 'he') return 'מקבל נתונים...';
    if (idioma == 'uk') return 'Отримання даних...';
    if (idioma == 'ar') return 'جاري الحصول على البيانات...';
    if (idioma == 'zh') return '正在获取数据...';
    if (idioma == 'ko') return '데이터 가져오는 중...';
    if (idioma == 'ja') return 'データを取得中...';
    return 'Getting data...';
  }

  static String stringLoading(String idioma) {
    if (idioma == 'es') return 'Cargando...';
    if (idioma == 'fr') return 'Chargement...';
    if (idioma == 'it') return 'Caricamento...';
    if (idioma == 'de') return 'Lädt...';
    if (idioma == 'ru') return 'Загрузка...';
    if (idioma == 'pt') return 'Carregando...';
    if (idioma == 'ca') return 'Carregant...';
    if (idioma == 'he') return 'טוען...';
    if (idioma == 'uk') return 'Завантаження...';
    if (idioma == 'ar') return 'جاري التحميل...';
    if (idioma == 'zh') return '加载中...';
    if (idioma == 'ko') return '로딩 중...';
    if (idioma == 'ja') return '読み込み中...';
    return 'Loading...';
  }

  static String stringCheckingUpdates(String idioma) {
    if (idioma == 'es') return 'Buscando actualizaciones...';
    if (idioma == 'fr') return 'Recherche de mises à jour...';
    if (idioma == 'it') return 'Controllo aggiornamenti...';
    if (idioma == 'de') return 'Suche nach Updates...';
    if (idioma == 'ru') return 'Проверка обновлений...';
    if (idioma == 'pt') return 'Verificando atualizações...';
    if (idioma == 'ca') return 'Buscant actualitzacions...';
    if (idioma == 'he') return 'בודק עדכונים...';
    if (idioma == 'uk') return 'Перевірка оновлень...';
    if (idioma == 'ar') return 'جاري التحقق من التحديثات...';
    if (idioma == 'zh') return '正在检查更新...';
    if (idioma == 'ko') return '업데이트 확인 중...';
    if (idioma == 'ja') return 'アップデートを確認中...';
    return 'Checking for updates...';
  }

  static bool isNevando(int weatherCode) {
    const codigosNieve = {71, 73, 75, 77, 85, 86};
    return codigosNieve.contains(weatherCode);
  }

  static bool isLloviendo(int weatherCode) {
    const codigosLluvia = {
      51,
      53,
      55,
      56,
      57,
      61,
      63,
      65,
      66,
      67,
      80,
      81,
      82,
      95,
      96,
      99,
    };
    return codigosLluvia.contains(weatherCode);
  }

  static Widget devolverPrevisionGraficaNieve(
    double screenWidth,
    WeatherProvider weatherProvider,
    String idioma,
  ) {
    List<SnowLevelModel> snowBarCharData = getSnowLevelData(
      weatherProvider,
      null,
    );

    if (snowBarCharData.isEmpty ||
        !snowBarCharData.any((snowData) => snowData.nivelSnow >= 1)) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            children: [
              Text(
                Utils.mensajeSnowDinamico(snowBarCharData, idioma),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(
                height: 200,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width:
                        snowBarCharData.length *
                        60.0, // Subido un poco para dar aire a las etiquetas
                    child: BarChart(
                      BarChartData(
                        minY: 0,
                        maxY: 6,
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (group) => Colors.black87,
                            tooltipMargin: 10,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final index = group.x;
                              if (index < 0 || index >= snowBarCharData.length)
                                return null;

                              final horaReal = snowBarCharData[index].hora
                                  .substring(11, 13);

                              return BarTooltipItem(
                                '${Utils.stringHour(idioma)}: $horaReal:00\n',
                                const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        '${Utils.stringSnow(idioma)}: ${getAmountSnowData12hrs(weatherProvider, null)[index]} cm',
                                    style: TextStyle(
                                      color: Colors.blue[200],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),

                          // 👇 AQUÍ SE CONFIGURA EL EJE CON TUS NUEVOS TEXTOS TRADUCIDOS
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize:
                                  65, // Aumentado para que los textos largos no se corten
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                String textoNivel = '';

                                switch (value.toInt()) {
                                  case 1:
                                    if (idioma == 'es')
                                      textoNivel = 'Débil';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Légère';
                                    else if (idioma == 'it')
                                      textoNivel = 'Leggera';
                                    else if (idioma == 'de')
                                      textoNivel = 'Leicht';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Слабый';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Fraca';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Feble';
                                    else if (idioma == 'he')
                                      textoNivel = 'קל';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Слабкий';
                                    else if (idioma == 'ar')
                                      textoNivel = 'خفيف';
                                    else if (idioma == 'zh')
                                      textoNivel = '小雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '약함';
                                    else if (idioma == 'ja')
                                      textoNivel = '弱い';
                                    else
                                      textoNivel = 'Light';
                                    break;
                                  case 2:
                                    if (idioma == 'es')
                                      textoNivel = 'Moderada';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Modérée';
                                    else if (idioma == 'it')
                                      textoNivel = 'Moderata';
                                    else if (idioma == 'de')
                                      textoNivel = 'Mäßig';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Умеренный';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Moderada';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Moderat';
                                    else if (idioma == 'he')
                                      textoNivel = 'מתון';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Помірний';
                                    else if (idioma == 'ar')
                                      textoNivel = 'متوسط';
                                    else if (idioma == 'zh')
                                      textoNivel = '中雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '보통';
                                    else if (idioma == 'ja')
                                      textoNivel = 'やや強い';
                                    else
                                      textoNivel = 'Moderate';
                                    break;
                                  case 3:
                                    if (idioma == 'es')
                                      textoNivel = 'Fuerte';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Forte';
                                    else if (idioma == 'it')
                                      textoNivel = 'Forte';
                                    else if (idioma == 'de')
                                      textoNivel = 'Stark';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Сильный';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Forte';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Fort';
                                    else if (idioma == 'he')
                                      textoNivel = 'חזק';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Сильний';
                                    else if (idioma == 'ar')
                                      textoNivel = 'قوي';
                                    else if (idioma == 'zh')
                                      textoNivel = '大雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '강함';
                                    else if (idioma == 'ja')
                                      textoNivel = '強い';
                                    else
                                      textoNivel = 'Heavy';
                                    break;
                                  case 4:
                                    if (idioma == 'es')
                                      textoNivel = 'Intensa';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Intense';
                                    else if (idioma == 'it')
                                      textoNivel = 'Molto forte';
                                    else if (idioma == 'de')
                                      textoNivel = 'Heftig';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Интенсив.';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Intensa';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Intens';
                                    else if (idioma == 'he')
                                      textoNivel = 'עז';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Інтенсив.';
                                    else if (idioma == 'ar')
                                      textoNivel = 'شديد';
                                    else if (idioma == 'zh')
                                      textoNivel = '暴雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '매우강함';
                                    else if (idioma == 'ja')
                                      textoNivel = '激しい';
                                    else
                                      textoNivel = 'Intense';
                                    break;
                                  case 5:
                                    if (idioma == 'es')
                                      textoNivel = 'Extrema';
                                    else if (idioma == 'fr')
                                      textoNivel = 'Violente';
                                    else if (idioma == 'it')
                                      textoNivel = 'Estrema';
                                    else if (idioma == 'de')
                                      textoNivel = 'Extrem';
                                    else if (idioma == 'ru')
                                      textoNivel = 'Экстрем.';
                                    else if (idioma == 'pt')
                                      textoNivel = 'Extrema';
                                    else if (idioma == 'ca')
                                      textoNivel = 'Extrem';
                                    else if (idioma == 'he')
                                      textoNivel = 'קיצוני';
                                    else if (idioma == 'uk')
                                      textoNivel = 'Екстрем.';
                                    else if (idioma == 'ar')
                                      textoNivel = 'عنيف';
                                    else if (idioma == 'zh')
                                      textoNivel = '特大暴雨';
                                    else if (idioma == 'ko')
                                      textoNivel = '극심함';
                                    else if (idioma == 'ja')
                                      textoNivel = '猛烈な';
                                    else
                                      textoNivel = 'Extreme';
                                    break;
                                  default:
                                    return const SizedBox.shrink(); // Para el nivel 0 no pintamos texto en el eje
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(right: 4.0),
                                  child: Text(
                                    textoNivel,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.end,
                                  ),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 35,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 ||
                                    index >= snowBarCharData.length) {
                                  return const SizedBox.shrink();
                                }

                                final horaReal =
                                    snowBarCharData[index].hora.substring(
                                      11,
                                      13,
                                    ) +
                                    ":00";

                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    horaReal,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.withOpacity(0.1),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: List.generate(snowBarCharData.length, (
                          index,
                        ) {
                          final item = snowBarCharData[index];
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: item.nivelSnow.toDouble(),
                                color: Colors.blue[200],
                                width: 14,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(4),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<double> getAmountSnowData12hrs(
    WeatherProvider? weatherProvider,
    TiempoHoras? tiempoHoras,
  ) {
    return weatherProvider != null
        ? weatherProvider.tiempoHoras!.snowfall.take(8).toList()
        : tiempoHoras!.snowfall.take(8).toList();
  }

  static String mensajeSnowDinamico(
    List<SnowLevelModel> snowBarCharData,
    String idioma,
  ) {
    if (snowBarCharData.isEmpty) return "";

    String mensajeADevolver = "";

    int horasHastaSnow = snowBarCharData
        .takeWhile((snowData) => snowData.nivelSnow == 0)
        .length;

    int horasDeSnow = snowBarCharData
        .where((snowData) => snowData.nivelSnow >= 1)
        .length;

    if (horasHastaSnow > 0) {
      if (horasHastaSnow == 1) {
        if (idioma == 'es')
          mensajeADevolver = 'La nieve comenzará en menos de una hora';
        if (idioma == 'fr')
          mensajeADevolver = 'La neige commencera dans moins d\'une heure';
        if (idioma == 'it')
          mensajeADevolver = 'La neve inizierà in meno di un\'ora';
        if (idioma == 'de')
          mensajeADevolver = 'Der Schnee beginnt in weniger als einer Stunde';
        if (idioma == 'ru')
          mensajeADevolver = 'Снег начнется менее чем через час';
        if (idioma == 'pt')
          mensajeADevolver = 'A neve começará em menos de uma hora';
        if (idioma == 'ca')
          mensajeADevolver = 'La neu començarà en menys d\'una hora';
        if (idioma == 'he') mensajeADevolver = 'השלג יתחיל בעוד פחות משעה';
        if (idioma == 'uk')
          mensajeADevolver = 'Сніг почнеться менш ніж через годину';
        if (idioma == 'ar') mensajeADevolver = 'ستبدأ الثلوج خلال أقل من ساعة';
        if (idioma == 'zh') mensajeADevolver = '降雪将在不到一小时内开始';
        if (idioma == 'ko') mensajeADevolver = '한 시간 이내에 눈이 시작될 예정입니다';
        if (idioma == 'ja') mensajeADevolver = '1時間以内に雪が降り始める見込みです';
        if (mensajeADevolver.isEmpty)
          mensajeADevolver = 'Snow will start in less than an hour';
      } else {
        if (idioma == 'es')
          mensajeADevolver = 'La nieve comenzará en $horasHastaSnow horas';
        if (idioma == 'fr')
          mensajeADevolver = 'La neige commencera dans $horasHastaSnow heures';
        if (idioma == 'it')
          mensajeADevolver = 'La neve inizierà tra $horasHastaSnow ore';
        if (idioma == 'de')
          mensajeADevolver = 'Der Schnee beginnt in $horasHastaSnow Stunden';
        if (idioma == 'ru')
          mensajeADevolver = 'Снег начнется через $horasHastaSnow ч.';
        if (idioma == 'pt')
          mensajeADevolver = 'A neve começará em $horasHastaSnow horas';
        if (idioma == 'ca')
          mensajeADevolver = 'La neu començarà en $horasHastaSnow hores';
        if (idioma == 'he')
          mensajeADevolver = 'השלג יתחיל בעוד $horasHastaSnow שעות';
        if (idioma == 'uk')
          mensajeADevolver = 'Сніг почнеться через $horasHastaSnow год.';
        if (idioma == 'ar')
          mensajeADevolver = 'ستبدأ الثلوج خلال $horasHastaSnow ساعات';
        if (idioma == 'zh') mensajeADevolver = '降雪将在 $horasHastaSnow 小时内开始';
        if (idioma == 'ko')
          mensajeADevolver = '$horasHastaSnow시간 후에 눈이 시작될 예정입니다';
        if (idioma == 'ja')
          mensajeADevolver = '$horasHastaSnow時間後に雪が降り始める見込みです';
        if (mensajeADevolver.isEmpty)
          mensajeADevolver = 'Snow will start in $horasHastaSnow hours';
      }
    } else if (horasDeSnow > 0) {
      if (horasDeSnow == 1) {
        if (idioma == 'es')
          mensajeADevolver = 'La nieve continuará durante la próxima hora';
        if (idioma == 'fr')
          mensajeADevolver = 'La neige continuera pendant la prochaine heure';
        if (idioma == 'it')
          mensajeADevolver = 'La neve continuerà nella prossima ora';
        if (idioma == 'de')
          mensajeADevolver = 'Der Schnee wird in der nächsten Stunde anhalten';
        if (idioma == 'ru')
          mensajeADevolver = 'Снег продолжится в ближайший час';
        if (idioma == 'pt')
          mensajeADevolver = 'A neve continuará na próxima hora';
        if (idioma == 'ca')
          mensajeADevolver = 'La neu continuarà durant la pròxima hora';
        if (idioma == 'he') mensajeADevolver = 'השלג יימשך במהלך השעה הקרובה';
        if (idioma == 'uk')
          mensajeADevolver = 'Сніг триватиме протягом наступної години';
        if (idioma == 'ar')
          mensajeADevolver = 'ستستمر الثلوج خلال الساعة القادمة';
        if (idioma == 'zh') mensajeADevolver = '降雪将持续接下来的一个小时';
        if (idioma == 'ko') mensajeADevolver = '앞으로 한 시간 동안 눈이 계속될 예정입니다';
        if (idioma == 'ja') mensajeADevolver = '今後1時間、雪が降り続く見込みです';
        if (mensajeADevolver.isEmpty)
          mensajeADevolver = 'Snow will continue for the next hour';
      } else {
        if (idioma == 'es')
          mensajeADevolver =
              'La nieve continuará durante las próximas $horasDeSnow horas';
        if (idioma == 'fr')
          mensajeADevolver =
              'La neige continuera pendant les $horasDeSnow prochaines heures';
        if (idioma == 'it')
          mensajeADevolver =
              'La neve continuerà nelle prossime $horasDeSnow ore';
        if (idioma == 'de')
          mensajeADevolver =
              'Der Schnee wird in den nächsten $horasDeSnow Stunden anhalten';
        if (idioma == 'ru')
          mensajeADevolver = 'Снег продолжится в ближайшие $horasDeSnow ч.';
        if (idioma == 'pt')
          mensajeADevolver =
              'A neve continuará nas próximas $horasDeSnow horas';
        if (idioma == 'ca')
          mensajeADevolver =
              'La neu continuarà durant les pròximes $horasDeSnow hores';
        if (idioma == 'he')
          mensajeADevolver = 'השלג יימשך במהלך $horasDeSnow השעות הקרובות';
        if (idioma == 'uk')
          mensajeADevolver =
              'Сніг триватиме протягом наступних $horasDeSnow год.';
        if (idioma == 'ar')
          mensajeADevolver = 'ستستمر الثلوج خلال الـ $horasDeSnow ساعة القادمة';
        if (idioma == 'zh') mensajeADevolver = '降雪将持续接下来的 $horasDeSnow 小时';
        if (idioma == 'ko')
          mensajeADevolver = '앞으로 $horasDeSnow시간 동안 눈이 계속될 예정입니다';
        if (idioma == 'ja') mensajeADevolver = '今後$horasDeSnow時間、雪が降り続く見込みです';
        if (mensajeADevolver.isEmpty)
          mensajeADevolver =
              'Snow will continue for the next $horasDeSnow hours';
      }
    }

    if (snowBarCharData.any((snowData) => snowData.nivelSnow >= 4)) {
      String avisoNieveFuerte = "";
      if (idioma == 'es') avisoNieveFuerte = '. Se esperan nevadas intensas';
      if (idioma == 'fr')
        avisoNieveFuerte = '. De fortes chutes de neige sont attendues';
      if (idioma == 'it') avisoNieveFuerte = '. Sono previste intense nevicate';
      if (idioma == 'de')
        avisoNieveFuerte = '. Starke Schneefälle werden erwartet';
      if (idioma == 'ru') avisoNieveFuerte = '. Ожидается сильный снегопад';
      if (idioma == 'pt') avisoNieveFuerte = '. Esperam-se nevadas intensas';
      if (idioma == 'ca') avisoNieveFuerte = '. S\'esperen nevades intenses';
      if (idioma == 'he') avisoNieveFuerte = '. צפויות שלגים כבדים';
      if (idioma == 'uk') avisoNieveFuerte = '. Очікується сильний снігопад';
      if (idioma == 'ar') avisoNieveFuerte = '. يُتوقع تساقط كثيف للثلوج';
      if (idioma == 'zh') avisoNieveFuerte = '。预计会有强降雪';
      if (idioma == 'ko') avisoNieveFuerte = '. 강한 눈이 예상됩니다';
      if (idioma == 'ja') avisoNieveFuerte = '。激しい降雪が予想されます';
      if (avisoNieveFuerte.isEmpty)
        avisoNieveFuerte = '. Heavy snowfall is expected';

      mensajeADevolver += avisoNieveFuerte;
    }

    return mensajeADevolver;
  }

  static List<SnowLevelModel> getSnowLevelData(
    WeatherProvider? weatherProvider,
    TiempoHoras? tiempoHoras,
  ) {
    int i = 0;
    List<SnowLevelModel> listaADevolver = [];
    List<double> amountSnowData = getAmountSnowData12hrs(
      weatherProvider,
      tiempoHoras,
    );
    List<String> hours = weatherProvider != null
        ? weatherProvider.tiempoHoras!.time.take(12).toList()
        : tiempoHoras!.time.take(12).toList();

    amountSnowData.forEach((snowData) {
      if (snowData >= 10) {
        listaADevolver.add(SnowLevelModel(nivelSnow: 5, hora: hours[i]));
      } else if (snowData >= 6) {
        listaADevolver.add(SnowLevelModel(nivelSnow: 4, hora: hours[i]));
      } else if (snowData >= 3) {
        listaADevolver.add(SnowLevelModel(nivelSnow: 3, hora: hours[i]));
      } else if (snowData >= 1) {
        listaADevolver.add(SnowLevelModel(nivelSnow: 2, hora: hours[i]));
      } else if (snowData >= 0.01) {
        listaADevolver.add(SnowLevelModel(nivelSnow: 1, hora: hours[i]));
      } else {
        listaADevolver.add(SnowLevelModel(nivelSnow: 0, hora: hours[i]));
      }
      i++;
    });

    return listaADevolver;
  }

  static String stringSnow(String idioma) {
    if (idioma == 'es') return 'Nieve';
    if (idioma == 'fr') return 'Neige';
    if (idioma == 'it') return 'Neve';
    if (idioma == 'de') return 'Schnee';
    if (idioma == 'ru') return 'Снег';
    if (idioma == 'pt') return 'Neve';
    if (idioma == 'ca') return 'Neu';
    if (idioma == 'he') return 'שלג';
    if (idioma == 'uk') return 'Сніг';
    if (idioma == 'ar') return 'ثلج';
    if (idioma == 'zh') return '雪';
    if (idioma == 'ko') return '눈';
    if (idioma == 'ja') return '雪';
    return 'Snow';
  }

  static devolverPrevisionMezclaNieveYLluvia(
    double screenWidth,
    String idiomaActual,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            Utils.stringMixSnowAndRain(idiomaActual),
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  static String stringMixSnowAndRain(String idioma) {
    if (idioma == 'es') return 'Mezcla de agua y nieve hasta nuevo aviso';
    if (idioma == 'fr')
      return 'Mélange de pluie et de neige jusqu\'à nouvel ordre';
    if (idioma == 'it') return 'Misto di pioggia e neve fino a nuovo avviso';
    if (idioma == 'de') return 'Mischung aus Regen und Schnee bis auf Weiteres';
    if (idioma == 'ru') return 'Смесь дождя и снега до дальнейшего уведомления';
    if (idioma == 'pt') return 'Mistura de chuva e neve até novo aviso';
    if (idioma == 'ca') return 'Barreja d\'aigua i neu fins a nou avís';
    if (idioma == 'he') return 'תערובת של גשם ושלג עד להודעה חדשה';
    if (idioma == 'uk') return 'Суміш дощу та снігу до подальшого повідомлення';
    if (idioma == 'ar') return 'مزيج من المطر والثلج حتى إشعار آخر';
    if (idioma == 'zh') return '雨雪混合，直到另行通知';
    if (idioma == 'ko') return '추후 공지가 있을 때까지 비와 눈이 섞여 내림';
    if (idioma == 'ja') return '追って通知があるまで雨と雪が混ざる';
    return 'Mix of rain and snow until further notice';
  }

  static String stringActualMoonPhase(String idioma) {
    if (idioma == 'es') return 'Fase lunar actual🌙';
    if (idioma == 'fr') return 'Phase lunaire actuelle🌙';
    if (idioma == 'it') return 'Fase lunare attuale🌙';
    if (idioma == 'de') return 'Aktuelle Mondphase🌙';
    if (idioma == 'ru') return 'Текущая фаза луны🌙';
    if (idioma == 'pt') return 'Fase lunar atual🌙';
    if (idioma == 'ca') return 'Fase lunar actual🌙';
    if (idioma == 'he') return 'שלב הירח הנוכחי🌙';
    if (idioma == 'uk') return 'Поточна фаза місяця🌙';
    if (idioma == 'ar') return 'مرحلة القمر الحالية🌙';
    if (idioma == 'zh') return '当前月相🌙';
    if (idioma == 'ko') return '현재 달의 위상🌙';
    if (idioma == 'ja') return '現在の月相🌙';
    return 'Current lunar phase🌙';
  }

  static String stringMoonPhase(String idioma) {
    if (idioma == 'es') return 'Fase lunar🌙';
    if (idioma == 'fr') return 'Phase lunaire🌙';
    if (idioma == 'it') return 'Fase lunare🌙';
    if (idioma == 'de') return 'Mondphase🌙';
    if (idioma == 'ru') return 'Фаза луны🌙';
    if (idioma == 'pt') return 'Fase lunar🌙';
    if (idioma == 'ca') return 'Fase lunar🌙';
    if (idioma == 'he') return 'שלב הירח🌙';
    if (idioma == 'uk') return 'Фаза місяця🌙';
    if (idioma == 'ar') return 'مرحلة القمر🌙';
    if (idioma == 'zh') return '月相🌙';
    if (idioma == 'ko') return '달의 위상🌙';
    if (idioma == 'ja') return '月相🌙';
    return 'Moon phase🌙';
  }

  static String stringFaseLunarDinamica(double fase, String idioma) {
    // 1. Convertimos el valor (0.0 a 1.0) en un índice del 0 al 7.
    int i;
    // Márgenes estrictos (1.5%) para que cuadre exacto con el dibujo
    if (fase <= 0.015 || fase >= 0.985)
      i = 0; // Nueva (casi 100% oscura)
    else if (fase < 0.235)
      i = 1; // Creciente
    else if (fase <= 0.265)
      i = 2; // Cuarto creciente
    else if (fase < 0.485)
      i = 3; // Gibosa creciente
    else if (fase <= 0.515)
      i = 4; // Llena (casi 100% iluminada)
    else if (fase < 0.735)
      i = 5; // Gibosa menguante
    else if (fase <= 0.765)
      i = 6; // Cuarto menguante
    else
      i = 7; // Menguante

    // 2. Devolvemos el array correspondiente a cada idioma en base a ese índice
    if (idioma == 'es')
      return [
        'Luna nueva',
        'Luna creciente',
        'Cuarto creciente',
        'Luna gibosa creciente',
        'Luna llena',
        'Luna gibosa menguante',
        'Cuarto menguante',
        'Luna menguante',
      ][i];
    if (idioma == 'fr')
      return [
        'Nouvelle lune',
        'Premier croissant',
        'Premier quartier',
        'Gibbeuse croissante',
        'Pleine lune',
        'Gibbeuse décroissante',
        'Dernier quartier',
        'Dernier croissant',
      ][i];
    if (idioma == 'it')
      return [
        'Luna nuova',
        'Luna crescente',
        'Primo quarto',
        'Gibbosa crescente',
        'Luna piena',
        'Gibbosa calante',
        'Ultimo quarto',
        'Luna calante',
      ][i];
    if (idioma == 'de')
      return [
        'Neumond',
        'Zunehmende Sichel',
        'Erstes Viertel',
        'Zunehmender Mond',
        'Vollmond',
        'Abnehmender Mond',
        'Letztes Viertel',
        'Abnehmende Sichel',
      ][i];
    if (idioma == 'ru')
      return [
        'Новолуние',
        'Растущий серп',
        'Первая четверть',
        'Растущая луна',
        'Полнолуние',
        'Убывающая луна',
        'Последняя четверть',
        'Убывающий серп',
      ][i];
    if (idioma == 'pt')
      return [
        'Lua nova',
        'Lua crescente',
        'Quarto crescente',
        'Gibosa crescente',
        'Lua cheia',
        'Gibosa minguante',
        'Quarto minguante',
        'Lua minguante',
      ][i];
    if (idioma == 'ca')
      return [
        'Lluna nova',
        'Lluna creixent',
        'Quart creixent',
        'Gibosa creixent',
        'Lluna plena',
        'Gibosa minvant',
        'Quart minvant',
        'Lluna minvant',
      ][i];
    if (idioma == 'he')
      return [
        'ירח חדש',
        'סהר מתמלא',
        'רבע ראשון',
        'ירח מתמלא',
        'ירח מלא',
        'ירח חסר',
        'רבע אחרון',
        'סהר חסר',
      ][i];
    if (idioma == 'uk')
      return [
        'Новий місяць',
        'Зростаючий серп',
        'Перша чверть',
        'Зростаючий місяць',
        'Повний місяць',
        'Спадаючий місяць',
        'Остання чверть',
        'Спадаючий серп',
      ][i];
    if (idioma == 'ar')
      return [
        'قمر جديد',
        'هلال متزايد',
        'تربيع أول',
        'أحدب متزايد',
        'قمر مكتمل',
        'أحدب متناقص',
        'تربيع أخير',
        'هلال متناقص',
      ][i];
    if (idioma == 'zh')
      return ['新月', '蛾眉月', '上弦月', '盈凸月', '满月', '亏凸月', '下弦月', '残月'][i];
    if (idioma == 'ko')
      return ['신월', '초승달', '상현달', '차오르는 달', '보름달', '기우는 달', '하현달', '그믐달'][i];
    if (idioma == 'ja')
      return ['新月', '三日月', '上弦の月', '満ちていく月', '満月', '欠けていく月', '下弦の月', '二十六夜'][i];

    // Fallback por defecto (Inglés)
    return [
      'New Moon',
      'Waxing Crescent',
      'First Quarter',
      'Waxing Gibbous',
      'Full Moon',
      'Waning Gibbous',
      'Last Quarter',
      'Waning Crescent',
    ][i];
  }

  static String stringDistanciaLunarDinamica(double fase, String idioma) {
    print(fase);
    // 1. Convertimos el valor (0.0 a 1.0) en un índice del 0 al 3.
    int i;
    // Damos un margen del 5% para considerar que está "en" el punto exacto
    if (fase <= 0.05 || fase >= 0.95) {
      i = 0; // Perigeo
    } else if (fase > 0.05 && fase < 0.45) {
      i = 1; // DE 0.05 A 0.45: Alejándose del perigeo / Aproximándose al apogeo
    } else if (fase >= 0.45 && fase <= 0.55) {
      i = 2; // Apogeo
    } else {
      // fase > 0.55 && fase < 0.95
      i = 3; // DE 0.55 A 0.95: Alejándose del apogeo / Aproximándose al perigeo
    }

    // 2. Devolvemos el array correspondiente a cada idioma en base a ese índice
    if (idioma == 'es')
      return [
        'Perigeo',
        'Aproximándose al apogeo',
        'Apogeo',
        'Aproximándose al perigeo',
      ][i];
    if (idioma == 'fr')
      return [
        'Périgée',
        'Approchant de l\'apogée',
        'Apogée',
        'Approchant du périgée',
      ][i];
    if (idioma == 'it')
      return [
        'Perigeo',
        'In avvicinamento all\'apogeo',
        'Apogeo',
        'In avvicinamento al perigeo',
      ][i];
    if (idioma == 'de')
      return [
        'Perigäum',
        'Annäherung ans Apogäum',
        'Apogäum',
        'Annäherung ans Perigäum',
      ][i];
    if (idioma == 'ru')
      return [
        'Перигей',
        'Приближение к апогею',
        'Апогей',
        'Приближение к перигею',
      ][i];
    if (idioma == 'pt')
      return [
        'Perigeu',
        'Aproximando-se do apogeu',
        'Apogeu',
        'Aproximando-se do perigeu',
      ][i];
    if (idioma == 'ca')
      return [
        'Perigeu',
        'Aproximant-se a l\'apogeu',
        'Apogeu',
        'Aproximant-se al perigeu',
      ][i];
    if (idioma == 'he')
      return ['פריגיאה', 'מתקרב לאפוגיאה', 'אפוגיאה', 'מתקרב לפריגיאה'][i];
    if (idioma == 'uk')
      return [
        'Перигей',
        'Наближення до апогею',
        'Апогей',
        'Наближення до перигею',
      ][i];
    if (idioma == 'ar')
      return ['الحضيض', 'يقترب من الأوج', 'الأوج', 'يقترب من الحضيض'][i];
    if (idioma == 'zh') return ['近地点', '接近远地点', '远地点', '接近近地点'][i];
    if (idioma == 'ko') return ['근지점', '원지점 접근 중', '원지점', '근지점 접근 중'][i];
    if (idioma == 'ja') return ['近地点', '遠地点に接近中', '遠地点', '近地点に接近中'][i];

    // Fallback por defecto (Inglés)
    return [
      'Perigee',
      'Approaching apogee',
      'Apogee',
      'Approaching perigee',
    ][i];
  }

  static double calcularFaseLunarByFecha(DateTime fecha) {
    DateTime lunaLlenaReferencia = DateTime(2000, 1, 6); // Luna llena conocida
    // Calculamos los días exactos con decimales usando los segundos para máxima precisión
    double diasDesde = fecha.difference(lunaLlenaReferencia).inSeconds / 86400;
    // El ciclo lunar exacto en días
    const double cicloLunar = 29.530588;

    //Calculamos la fase del 0-1
    return (diasDesde % cicloLunar) / cicloLunar;
  }

  static double obtenerPosicionOrbitaLunarByFecha(DateTime fechaActual) {
    const double cicloAnomalistico = 27.55455; // Duración del ciclo en días

    // Cambiamos a un perigeo real muy cercano para eliminar el desfase acumulado
    DateTime perigeoConocido = DateTime.utc(
      2026,
      9,
      6,
      6,
      9,
    ); // 6 de Septiembre de 2026 a las 06:09 UTC

    // Tu misma lógica exacta
    int diferenciaMilisegundos = fechaActual
        .difference(perigeoConocido)
        .inMilliseconds;
    double diasTranscurridos = diferenciaMilisegundos / (1000 * 60 * 60 * 24);

    // Evitamos problemas si la fecha consultada es anterior al nuevo perigeo de referencia
    if (diasTranscurridos < 0) {
      diasTranscurridos =
          cicloAnomalistico + (diasTranscurridos % cicloAnomalistico);
    }

    double diasDesdeUltimoPerigeo = diasTranscurridos % cicloAnomalistico;
    double posicionOrbital = diasDesdeUltimoPerigeo / cicloAnomalistico;

    return posicionOrbital;
  }

  static String adviseOfTheNextFullOrNewMoon(
    double fase,
    String idioma,
    WeatherProvider weatherProvider,
  ) {
    // Si la fase está entre que empieza la Luna Nueva (0.985) cruzando el 0
    // hasta antes de que empiece la Luna Llena (0.485), lo próximo es la Llena.
    if (fase >= 0.985 || fase < 0.485) {
      return stringNextFullMoon(idioma, weatherProvider);
    }
    // En cuanto pisamos el margen de Luna Llena (0.485) y mientras va menguando,
    // lo próximo es la Nueva.
    else {
      return stringNextNewMoon(idioma, weatherProvider);
    }
  }

  static String stringNextFullMoon(
    String idioma,
    WeatherProvider weatherProvider,
  ) {
    String fechaFormatted =
        '${weatherProvider.fechaProximaLunaLlena.day} ${Utils.stringOf(idioma)} ${Utils.obtenerMes(weatherProvider.fechaProximaLunaLlena.month, idioma)}';

    if (idioma == 'es') return 'Próxima luna llena: $fechaFormatted';
    if (idioma == 'fr') return 'Prochaine pleine lune : $fechaFormatted';
    if (idioma == 'it') return 'Prossima luna piena: $fechaFormatted';
    if (idioma == 'de') return 'Nächster Vollmond: $fechaFormatted';
    if (idioma == 'ru') return 'Следующее полнолуние: $fechaFormatted';
    if (idioma == 'pt') return 'Próxima lua cheia: $fechaFormatted';
    if (idioma == 'ca') return 'Propera lluna plena: $fechaFormatted';
    if (idioma == 'he') return 'ירח מלא הבא: $fechaFormatted';
    if (idioma == 'uk') return 'Наступний повний місяць: $fechaFormatted';
    if (idioma == 'ar') return 'القمر المكتمل القادم: $fechaFormatted';
    if (idioma == 'zh') return '下一次满月: $fechaFormatted';
    if (idioma == 'ko') return '다음 보름달: $fechaFormatted';
    if (idioma == 'ja') return '次の満月: $fechaFormatted';

    return 'Next full moon: $fechaFormatted';
  }

  static String stringNextNewMoon(
    String idioma,
    WeatherProvider weatherProvider,
  ) {
    String fechaFormatted =
        '${weatherProvider.fechaProximaLunaNueva.day} ${Utils.stringOf(idioma)} ${Utils.obtenerMes(weatherProvider.fechaProximaLunaNueva.month, idioma)}';
    if (idioma == 'es') return 'Próxima luna nueva: $fechaFormatted';
    if (idioma == 'fr') return 'Prochaine nouvelle lune : $fechaFormatted';
    if (idioma == 'it') return 'Prossima luna nuova: $fechaFormatted';
    if (idioma == 'de') return 'Nächster Neumond: $fechaFormatted';
    if (idioma == 'ru') return 'Следующее новолуние: $fechaFormatted';
    if (idioma == 'pt') return 'Próxima lua nova: $fechaFormatted';
    if (idioma == 'ca') return 'Propera lluna nova: $fechaFormatted';
    if (idioma == 'he') return 'ירח חדש הבא: $fechaFormatted';
    if (idioma == 'uk') return 'Наступний новий місяць: $fechaFormatted';
    if (idioma == 'ar') return 'القمر الجديد القادم: $fechaFormatted';
    if (idioma == 'zh') return '下一次新月: $fechaFormatted';
    if (idioma == 'ko') return '다음 신월: $fechaFormatted';
    if (idioma == 'ja') return '次の新月: $fechaFormatted';

    return 'Next new moon: $fechaFormatted';
  }

  static String stringNotAvailable(String idiomaActual) {
    if (idiomaActual == 'es') return 'No disponible';
    if (idiomaActual == 'fr') return 'Non disponible';
    if (idiomaActual == 'it') return 'Non disponibile';
    if (idiomaActual == 'de') return 'Nicht verfügbar';
    if (idiomaActual == 'ru') return 'Недоступно';
    if (idiomaActual == 'pt') return 'Não disponível';
    if (idiomaActual == 'ca') return 'No disponible';
    if (idiomaActual == 'he') return 'לא זמין';
    if (idiomaActual == 'uk') return 'Недоступно';
    if (idiomaActual == 'ar') return 'غير متوفر';
    if (idiomaActual == 'zh') return '不可用';
    if (idiomaActual == 'ko') return '이용 불가';
    if (idiomaActual == 'ja') return '利用不可';

    return 'Not available';
  }

  static String stringNotifications(String idiomaActual) {
    if (idiomaActual == 'es') return 'Notificaciones';
    if (idiomaActual == 'fr') return 'Notifications';
    if (idiomaActual == 'it') return 'Notifiche';
    if (idiomaActual == 'de') return 'Benachrichtigungen';
    if (idiomaActual == 'ru') return 'Уведомления';
    if (idiomaActual == 'pt') return 'Notificações';
    if (idiomaActual == 'ca') return 'Notificacions';
    if (idiomaActual == 'he') return 'התראות';
    if (idiomaActual == 'uk') return 'Сповіщення';
    if (idiomaActual == 'ar') return 'إشعارات';
    if (idiomaActual == 'zh') return '通知';
    if (idiomaActual == 'ko') return '알림';
    if (idiomaActual == 'ja') return '通知';

    return 'Notifications';
  }

  static String stringAlertTitleRedUV(String idioma) {
    if (idioma == 'es') return '🔴Alerta roja por rayos UVA🔴';
    if (idioma == 'fr') return '🔴Alerte rouge aux rayons UV🔴';
    if (idioma == 'it') return '🔴Allerta rossa per raggi UV🔴';
    if (idioma == 'de') return '🔴Rote Warnung vor UV-Strahlung🔴';
    if (idioma == 'ru') return '🔴Красный уровень опасности УФ-излучения🔴';
    if (idioma == 'pt') return '🔴Alerta vermelho para raios UV🔴';
    if (idioma == 'ca') return '🔴Alerta vermella per raigs UV🔴';
    if (idioma == 'he') return '🔴התראת קרינת UV אדומה🔴';
    if (idioma == 'uk')
      return '🔴Червоний рівень небезпеки УФ-випромінювання🔴';
    if (idioma == 'ar') return '🔴تنبيه أحمر للأشعة فوق البنفسجية🔴';
    if (idioma == 'zh') return '🔴紫外线红色预警🔴';
    if (idioma == 'ko') return '🔴자외선 적색 경보🔴';
    if (idioma == 'ja') return '🔴紫外線レッドアラート🔴';

    return '🔴Red UV Alert🔴';
  }

  // ==========================================
  // TÍTULOS DE AVISOS POR LLUVIA
  // ==========================================
  static String stringAlertTitleYellowRain(String idioma) {
    if (idioma == 'es') return '🟡 Aviso amarillo por lluvias 🟡';
    if (idioma == 'fr') return '🟡 Alerte jaune pluie 🟡';
    if (idioma == 'it') return '🟡 Allerta gialla pioggia 🟡';
    if (idioma == 'de') return '🟡 Gelbe Regenwarnung 🟡';
    if (idioma == 'ru') return '🟡 Желтый уровень: дождь 🟡';
    if (idioma == 'pt') return '🟡 Alerta amarelo de chuva 🟡';
    if (idioma == 'ca') return '🟡 Avís groc per pluges 🟡';
    if (idioma == 'he') return '🟡 התראת גשם צהובה 🟡';
    if (idioma == 'uk') return '🟡 Жовтий рівень: дощ 🟡';
    if (idioma == 'ar') return '🟡 إنذار أصفر للأمطار 🟡';
    if (idioma == 'zh') return '🟡 降雨黄色预警 🟡';
    if (idioma == 'ko') return '🟡 강우 황색 경보 🟡';
    if (idioma == 'ja') return '🟡 降雨イエローアラート 🟡';
    return '🟡 Yellow rain alert 🟡';
  }

  static String stringAlertTitleOrangeRain(String idioma) {
    if (idioma == 'es') return '🟠 Aviso naranja por lluvias 🟠';
    if (idioma == 'fr') return '🟠 Alerte orange pluie 🟠';
    if (idioma == 'it') return '🟠 Allerta arancione pioggia 🟠';
    if (idioma == 'de') return '🟠 Orange Regenwarnung 🟠';
    if (idioma == 'ru') return '🟠 Оранжевый уровень: дождь 🟠';
    if (idioma == 'pt') return '🟠 Alerta laranja de chuva 🟠';
    if (idioma == 'ca') return '🟠 Avís taronja per pluges 🟠';
    if (idioma == 'he') return '🟠 התראת גשם כתומה 🟠';
    if (idioma == 'uk') return '🟠 Помаранчевий рівень: дощ 🟠';
    if (idioma == 'ar') return '🟠 إنذار برتقالي للأمطار 🟠';
    if (idioma == 'zh') return '🟠 降雨橙色预警 🟠';
    if (idioma == 'ko') return '🟠 강우 주황색 경보 🟠';
    if (idioma == 'ja') return '🟠 降雨オレンジアラート 🟠';
    return '🟠 Orange rain alert 🟠';
  }

  static String stringAlertTitleRedRain(String idioma) {
    if (idioma == 'es') return '🔴 Aviso rojo por lluvias 🔴';
    if (idioma == 'fr') return '🔴 Alerte rouge pluie 🔴';
    if (idioma == 'it') return '🔴 Allerta rossa pioggia 🔴';
    if (idioma == 'de') return '🔴 Rote Regenwarnung 🔴';
    if (idioma == 'ru') return '🔴 Красный уровень: дождь 🔴';
    if (idioma == 'pt') return '🔴 Alerta vermelho de chuva 🔴';
    if (idioma == 'ca') return '🔴 Avís vermell per pluges 🔴';
    if (idioma == 'he') return '🔴 התראת גשם אדומה 🔴';
    if (idioma == 'uk') return '🔴 Червоний рівень: дощ 🔴';
    if (idioma == 'ar') return '🔴 إنذار أحمر للأمطار 🔴';
    if (idioma == 'zh') return '🔴 降雨红色预警 🔴';
    if (idioma == 'ko') return '🔴 강우 적색 경보 🔴';
    if (idioma == 'ja') return '🔴 降雨レッドアラート 🔴';
    return '🔴 Red rain alert 🔴';
  }

  // ==========================================
  // TÍTULOS DE AVISOS POR ALTAS TEMPERATURAS
  // ==========================================
  static String stringAlertTitleYellowTemp(String idioma) {
    if (idioma == 'es') return '🟡 Aviso amarillo por altas temperaturas 🟡';
    if (idioma == 'fr') return '🟡 Alerte jaune canicule 🟡';
    if (idioma == 'it') return '🟡 Allerta gialla alte temperature 🟡';
    if (idioma == 'de') return '🟡 Gelbe Hitzewarnung 🟡';
    if (idioma == 'ru') return '🟡 Желтый уровень: жара 🟡';
    if (idioma == 'pt') return '🟡 Alerta amarelo de calor 🟡';
    if (idioma == 'ca') return '🟡 Avís groc per altes temperatures 🟡';
    if (idioma == 'he') return '🟡 התראת חום צהובה 🟡';
    if (idioma == 'uk') return '🟡 Жовтий рівень: спека 🟡';
    if (idioma == 'ar') return '🟡 إنذار أصفر للحرارة 🟡';
    if (idioma == 'zh') return '🟡 高温黄色预警 🟡';
    if (idioma == 'ko') return '🟡 폭염 황색 경보 🟡';
    if (idioma == 'ja') return '🟡 高温イエローアラート 🟡';
    return '🟡 Yellow high temperature alert 🟡';
  }

  static String stringAlertTitleOrangeTemp(String idioma) {
    if (idioma == 'es') return '🟠 Aviso naranja por altas temperaturas 🟠';
    if (idioma == 'fr') return '🟠 Alerte orange canicule 🟠';
    if (idioma == 'it') return '🟠 Allerta arancione alte temperature 🟠';
    if (idioma == 'de') return '🟠 Orange Hitzewarnung 🟠';
    if (idioma == 'ru') return '🟠 Оранжевый уровень: жара 🟠';
    if (idioma == 'pt') return '🟠 Alerta laranja de calor 🟠';
    if (idioma == 'ca') return '🟠 Avís taronja per altes temperatures 🟠';
    if (idioma == 'he') return '🟠 התראת חום כתומה 🟠';
    if (idioma == 'uk') return '🟠 Помаранчевий рівень: спека 🟠';
    if (idioma == 'ar') return '🟠 إنذار برتقالي للحرارة 🟠';
    if (idioma == 'zh') return '🟠 高温橙色预警 🟠';
    if (idioma == 'ko') return '🟠 폭염 주황색 경보 🟠';
    if (idioma == 'ja') return '🟠 高温オレンジアラート 🟠';
    return '🟠 Orange high temperature alert 🟠';
  }

  static String stringAlertTitleRedTemp(String idioma) {
    if (idioma == 'es') return '🔴 Aviso rojo por altas temperaturas 🔴';
    if (idioma == 'fr') return '🔴 Alerte rouge canicule 🔴';
    if (idioma == 'it') return '🔴 Allerta rossa alte temperature 🔴';
    if (idioma == 'de') return '🔴 Rote Hitzewarnung 🔴';
    if (idioma == 'ru') return '🔴 Красный уровень: жара 🔴';
    if (idioma == 'pt') return '🔴 Alerta vermelho de calor 🔴';
    if (idioma == 'ca') return '🔴 Avís vermell per altes temperatures 🔴';
    if (idioma == 'he') return '🔴 התראת חום אדומה 🔴';
    if (idioma == 'uk') return '🔴 Червоний рівень: спека 🔴';
    if (idioma == 'ar') return '🔴 إنذار أحمر للحرارة 🔴';
    if (idioma == 'zh') return '🔴 高温红色预警 🔴';
    if (idioma == 'ko') return '🔴 폭염 적색 경보 🔴';
    if (idioma == 'ja') return '🔴 高温レッドアラート 🔴';
    return '🔴 Red high temperature alert 🔴';
  }

  // ==========================================
  // TÍTULOS DE AVISOS POR BAJAS TEMPERATURAS
  // ==========================================
  static String stringAlertTitleYellowLowTemp(String idioma) {
    if (idioma == 'es') return '🟡 Aviso amarillo por bajas temperaturas 🟡';
    if (idioma == 'fr') return '🟡 Alerte jaune grand froid 🟡';
    if (idioma == 'it') return '🟡 Allerta gialla basse temperature 🟡';
    if (idioma == 'de') return '🟡 Gelbe Kältewarnung 🟡';
    if (idioma == 'ru') return '🟡 Желтый уровень: мороз 🟡';
    if (idioma == 'pt') return '🟡 Alerta amarelo de frio 🟡';
    if (idioma == 'ca') return '🟡 Avís groc per baixes temperatures 🟡';
    if (idioma == 'he') return '🟡 התראת קור צהובה 🟡';
    if (idioma == 'uk') return '🟡 Жовтий рівень: мороз 🟡';
    if (idioma == 'ar') return '🟡 إنذار أصفر للبرودة 🟡';
    if (idioma == 'zh') return '🟡 低温黄色预警 🟡';
    if (idioma == 'ko') return '🟡 한파 황색 경보 🟡';
    if (idioma == 'ja') return '🟡 低温イエローアラート 🟡';
    return '🟡 Yellow low temperature alert 🟡';
  }

  static String stringAlertTitleOrangeLowTemp(String idioma) {
    if (idioma == 'es') return '🟠 Aviso naranja por bajas temperaturas 🟠';
    if (idioma == 'fr') return '🟠 Alerte orange grand froid 🟠';
    if (idioma == 'it') return '🟠 Allerta arancione basse temperature 🟠';
    if (idioma == 'de') return '🟠 Orange Kältewarnung 🟠';
    if (idioma == 'ru') return '🟠 Оранжевый уровень: мороз 🟠';
    if (idioma == 'pt') return '🟠 Alerta laranja de frio 🟠';
    if (idioma == 'ca') return '🟠 Avís taronja per baixes temperatures 🟠';
    if (idioma == 'he') return '🟠 התראת קור כתומה 🟠';
    if (idioma == 'uk') return '🟠 Помаранчевий рівень: мороз 🟠';
    if (idioma == 'ar') return '🟠 إنذار برتقالي للبرودة 🟠';
    if (idioma == 'zh') return '🟠 低温橙色预警 🟠';
    if (idioma == 'ko') return '🟠 한파 주황색 경보 🟠';
    if (idioma == 'ja') return '🟠 低温オレンジアラート 🟠';
    return '🟠 Orange low temperature alert 🟠';
  }

  static String stringAlertTitleRedLowTemp(String idioma) {
    if (idioma == 'es') return '🔴 Aviso rojo por bajas temperaturas 🔴';
    if (idioma == 'fr') return '🔴 Alerte rouge grand froid 🔴';
    if (idioma == 'it') return '🔴 Allerta rossa basse temperature 🔴';
    if (idioma == 'de') return '🔴 Rote Kältewarnung 🔴';
    if (idioma == 'ru') return '🔴 Красный уровень: мороз 🔴';
    if (idioma == 'pt') return '🔴 Alerta vermelho de frio 🔴';
    if (idioma == 'ca') return '🔴 Avís vermell per baixes temperatures 🔴';
    if (idioma == 'he') return '🔴 התראת קור אדומה 🔴';
    if (idioma == 'uk') return '🔴 Червоний рівень: мороз 🔴';
    if (idioma == 'ar') return '🔴 إنذار أحمر للبرودة 🔴';
    if (idioma == 'zh') return '🔴 低温红色预警 🔴';
    if (idioma == 'ko') return '🔴 한파 적색 경보 🔴';
    if (idioma == 'ja') return '🔴 低温レッドアラート 🔴';
    return '🔴 Red low temperature alert 🔴';
  }

  // ==========================================
  // TÍTULOS DE AVISOS POR VIENTO
  // ==========================================
  static String stringAlertTitleYellowWind(String idioma) {
    if (idioma == 'es') return '🟡 Aviso amarillo por viento 🟡';
    if (idioma == 'fr') return '🟡 Alerte jaune vent 🟡';
    if (idioma == 'it') return '🟡 Allerta gialla vento 🟡';
    if (idioma == 'de') return '🟡 Gelbe Sturmwarnung 🟡';
    if (idioma == 'ru') return '🟡 Желтый уровень: ветер 🟡';
    if (idioma == 'pt') return '🟡 Alerta amarelo de vento 🟡';
    if (idioma == 'ca') return '🟡 Avís groc per vent 🟡';
    if (idioma == 'he') return '🟡 התראת רוח צהובה 🟡';
    if (idioma == 'uk') return '🟡 Жовтий рівень: вітер 🟡';
    if (idioma == 'ar') return '🟡 إنذار أصفر للرياح 🟡';
    if (idioma == 'zh') return '🟡 大风黄色预警 🟡';
    if (idioma == 'ko') return '🟡 강풍 황색 경보 🟡';
    if (idioma == 'ja') return '🟡 強風イエローアラート 🟡';
    return '🟡 Yellow wind alert 🟡';
  }

  static String stringAlertTitleOrangeWind(String idioma) {
    if (idioma == 'es') return '🟠 Aviso naranja por viento 🟠';
    if (idioma == 'fr') return '🟠 Alerte orange vent 🟠';
    if (idioma == 'it') return '🟠 Allerta arancione vento 🟠';
    if (idioma == 'de') return '🟠 Orange Sturmwarnung 🟠';
    if (idioma == 'ru') return '🟠 Оранжевый уровень: ветер 🟠';
    if (idioma == 'pt') return '🟠 Alerta laranja de vento 🟠';
    if (idioma == 'ca') return '🟠 Avís taronja per vent 🟠';
    if (idioma == 'he') return '🟠 התראת רוח כתומה 🟠';
    if (idioma == 'uk') return '🟠 Помаранчевий рівень: вітер 🟠';
    if (idioma == 'ar') return '🟠 إنذار برتقالي للرياح 🟠';
    if (idioma == 'zh') return '🟠 大风橙色预警 🟠';
    if (idioma == 'ko') return '🟠 강풍 주황색 경보 🟠';
    if (idioma == 'ja') return '🟠 強風オレンジアラート 🟠';
    return '🟠 Orange wind alert 🟠';
  }

  static String stringAlertTitleRedWind(String idioma) {
    if (idioma == 'es') return '🔴 Aviso rojo por viento 🔴';
    if (idioma == 'fr') return '🔴 Alerte rouge vent 🔴';
    if (idioma == 'it') return '🔴 Allerta rossa vento 🔴';
    if (idioma == 'de') return '🔴 Rote Sturmwarnung 🔴';
    if (idioma == 'ru') return '🔴 Красный уровень: ветер 🔴';
    if (idioma == 'pt') return '🔴 Alerta vermelho de vento 🔴';
    if (idioma == 'ca') return '🔴 Avís vermell per vent 🔴';
    if (idioma == 'he') return '🔴 התראת רוח אדומה 🔴';
    if (idioma == 'uk') return '🔴 Червоний рівень: вітер 🔴';
    if (idioma == 'ar') return '🔴 إنذار أحمر للرياح 🔴';
    if (idioma == 'zh') return '🔴 大风红色预警 🔴';
    if (idioma == 'ko') return '🔴 강풍 적색 경보 🔴';
    if (idioma == 'ja') return '🔴 強風レッドアラート 🔴';
    return '🔴 Red wind alert 🔴';
  }

  // ==========================================
  // TÍTULOS DE AVISOS POR RACHAS DE VIENTO
  // ==========================================
  static String stringAlertTitleYellowGust(String idioma) {
    if (idioma == 'es') return '🟡 Aviso amarillo por rachas de viento 🟡';
    if (idioma == 'fr') return '🟡 Alerte jaune rafales 🟡';
    if (idioma == 'it') return '🟡 Allerta gialla raffiche di vento 🟡';
    if (idioma == 'de') return '🟡 Gelbe Windböenwarnung 🟡';
    if (idioma == 'ru') return '🟡 Желтый уровень: порывы ветра 🟡';
    if (idioma == 'pt') return '🟡 Alerta amarelo para rajadas de vento 🟡';
    if (idioma == 'ca') return '🟡 Avís groc per ratxes de vent 🟡';
    if (idioma == 'he') return '🟡 התראת משבי רוח צהובה 🟡';
    if (idioma == 'uk') return '🟡 Жовтий рівень: пориви вітру 🟡';
    if (idioma == 'ar') return '🟡 إنذار أصفر لهبات الرياح 🟡';
    if (idioma == 'zh') return '🟡 阵风黄色预警 🟡';
    if (idioma == 'ko') return '🟡 돌풍 황색 경보 🟡';
    if (idioma == 'ja') return '🟡 突風イエローアラート 🟡';
    return '🟡 Yellow wind gusts alert 🟡';
  }

  static String stringAlertTitleOrangeGust(String idioma) {
    if (idioma == 'es') return '🟠 Aviso naranja por rachas de viento 🟠';
    if (idioma == 'fr') return '🟠 Alerte orange rafales 🟠';
    if (idioma == 'it') return '🟠 Allerta arancione raffiche di vento 🟠';
    if (idioma == 'de') return '🟠 Orange Windböenwarnung 🟠';
    if (idioma == 'ru') return '🟠 Оранжевый уровень: порывы ветра 🟠';
    if (idioma == 'pt') return '🟠 Alerta laranja para rajadas de vento 🟠';
    if (idioma == 'ca') return '🟠 Avís taronja per ratxes de vent 🟠';
    if (idioma == 'he') return '🟠 התראת משבי רוח כתומה 🟠';
    if (idioma == 'uk') return '🟠 Помаранчевий рівень: пориви вітру 🟠';
    if (idioma == 'ar') return '🟠 إنذار برتقالي لهبات الرياح 🟠';
    if (idioma == 'zh') return '🟠 阵风橙色预警 🟠';
    if (idioma == 'ko') return '🟠 돌풍 주황색 경보 🟠';
    if (idioma == 'ja') return '🟠 突風オレンジアラート 🟠';
    return '🟠 Orange wind gusts alert 🟠';
  }

  static String stringAlertTitleRedGust(String idioma) {
    if (idioma == 'es') return '🔴 Aviso rojo por rachas de viento 🔴';
    if (idioma == 'fr') return '🔴 Alerte rouge rafales 🔴';
    if (idioma == 'it') return '🔴 Allerta rossa raffiche di vento 🔴';
    if (idioma == 'de') return '🔴 Rote Windböenwarnung 🔴';
    if (idioma == 'ru') return '🔴 Красный уровень: порывы ветра 🔴';
    if (idioma == 'pt') return '🔴 Alerta vermelho para rajadas de vento 🔴';
    if (idioma == 'ca') return '🔴 Avís vermell per ratxes de vent 🔴';
    if (idioma == 'he') return '🔴 התראת משבי רוח אדומה 🔴';
    if (idioma == 'uk') return '🔴 Червоний рівень: пориви вітру 🔴';
    if (idioma == 'ar') return '🔴 إنذار أحمر لهبات الرياح 🔴';
    if (idioma == 'zh') return '🔴 阵风红色预警 🔴';
    if (idioma == 'ko') return '🔴 돌풍 적색 경보 🔴';
    if (idioma == 'ja') return '🔴 突風レッドアラート 🔴';
    return '🔴 Red wind gusts alert 🔴';
  }

  // ==========================================
  // TÍTULOS DE AVISOS POR NIEVE
  // ==========================================
  static String stringAlertTitleYellowSnow(String idioma) {
    if (idioma == 'es') return '🟡 Aviso amarillo por nieve 🟡';
    if (idioma == 'fr') return '🟡 Alerte jaune neige 🟡';
    if (idioma == 'it') return '🟡 Allerta gialla neve 🟡';
    if (idioma == 'de') return '🟡 Gelbe Schneewarnung 🟡';
    if (idioma == 'ru') return '🟡 Желтый уровень: снег 🟡';
    if (idioma == 'pt') return '🟡 Alerta amarelo de neve 🟡';
    if (idioma == 'ca') return '🟡 Avís groc per neu 🟡';
    if (idioma == 'he') return '🟡 התראת שלג צהובה 🟡';
    if (idioma == 'uk') return '🟡 Жовтий рівень: сніг 🟡';
    if (idioma == 'ar') return '🟡 إنذار أصفر للثلوج 🟡';
    if (idioma == 'zh') return '🟡 降雪黄色预警 🟡';
    if (idioma == 'ko') return '🟡 대설 황색 경보 🟡';
    if (idioma == 'ja') return '🟡 降雪イエローアラート 🟡';
    return '🟡 Yellow snow alert 🟡';
  }

  static String stringAlertTitleOrangeSnow(String idioma) {
    if (idioma == 'es') return '🟠 Aviso naranja por nieve 🟠';
    if (idioma == 'fr') return '🟠 Alerte orange neige 🟠';
    if (idioma == 'it') return '🟠 Allerta arancione neve 🟠';
    if (idioma == 'de') return '🟠 Orange Schneewarnung 🟠';
    if (idioma == 'ru') return '🟠 Оранжевый уровень: снег 🟠';
    if (idioma == 'pt') return '🟠 Alerta laranja de neve 🟠';
    if (idioma == 'ca') return '🟠 Avís taronja per neu 🟠';
    if (idioma == 'he') return '🟠 התראת שלג כתומה 🟠';
    if (idioma == 'uk') return '🟠 Помаранчевий рівень: сніг 🟠';
    if (idioma == 'ar') return '🟠 إنذار برتقالي للثلوج 🟠';
    if (idioma == 'zh') return '🟠 降雪橙色预警 🟠';
    if (idioma == 'ko') return '🟠 대설 주황색 경보 🟠';
    if (idioma == 'ja') return '🟠 降雪オレンジアラート 🟠';
    return '🟠 Orange snow alert 🟠';
  }

  static String stringAlertTitleRedSnow(String idioma) {
    if (idioma == 'es') return '🔴 Aviso rojo por nieve 🔴';
    if (idioma == 'fr') return '🔴 Alerte rouge neige 🔴';
    if (idioma == 'it') return '🔴 Allerta rossa neve 🔴';
    if (idioma == 'de') return '🔴 Rote Schneewarnung 🔴';
    if (idioma == 'ru') return '🔴 Красный уровень: снег 🔴';
    if (idioma == 'pt') return '🔴 Alerta vermelho de neve 🔴';
    if (idioma == 'ca') return '🔴 Avís vermell per neu 🔴';
    if (idioma == 'he') return '🔴 התראת שלג אדומה 🔴';
    if (idioma == 'uk') return '🔴 Червоний рівень: сніг 🔴';
    if (idioma == 'ar') return '🔴 إنذار أحمر للثلوج 🔴';
    if (idioma == 'zh') return '🔴 降雪红色预警 🔴';
    if (idioma == 'ko') return '🔴 대설 적색 경보 🔴';
    if (idioma == 'ja') return '🔴 降雪レッドアラート 🔴';
    return '🔴 Red snow alert 🔴';
  }

  static Future<void> devolverNotificacionesAvisos(
    String idioma,
    TiempoHoras tiempoHoras,
  ) async {
    List<double> uvData = tiempoHoras.uvIndex.take(24).toList();
    List<double> amountRainData = tiempoHoras.precipitation.take(24).toList();
    List<double> temperatureData = tiempoHoras.temperature2M.take(24).toList();
    List<double> windSpeedData = tiempoHoras.windSpeed10M.take(24).toList();
    List<double> windGustData = tiempoHoras.windGusts10M.take(24).toList();
    List<double> snowCmData = tiempoHoras.snowfall.take(24).toList();

    // Calculamos el nivel más alto de cada categoría
    int nivelLluvia = 0;
    if (amountRainData.any((e) => e >= 60))
      nivelLluvia = 3;
    else if (amountRainData.any((e) => e >= 30))
      nivelLluvia = 2;
    else if (amountRainData.any((e) => e >= 15))
      nivelLluvia = 1;

    int nivelTempAlta = 0;
    if (temperatureData.any((e) => e.round() > 44))
      nivelTempAlta = 3;
    else if (temperatureData.any((e) => e.round() >= 39))
      nivelTempAlta = 2;
    else if (temperatureData.any((e) => e.round() >= 36))
      nivelTempAlta = 1;

    int nivelTempBaja = 0;
    if (temperatureData.any((e) => e.round() < -15))
      nivelTempBaja = 3;
    else if (temperatureData.any((e) => e.round() <= -10))
      nivelTempBaja = 2;
    else if (temperatureData.any((e) => e.round() <= -5))
      nivelTempBaja = 1;

    int nivelWindSpeed = 0;
    if (windSpeedData.any((e) => e.round() >= 90))
      nivelWindSpeed = 3;
    else if (windSpeedData.any((e) => e.round() >= 70))
      nivelWindSpeed = 2;
    else if (windSpeedData.any((e) => e.round() >= 50))
      nivelWindSpeed = 1;

    int nivelWindGust = 0;
    if (windGustData.any((e) => e.round() >= 120))
      nivelWindGust = 3;
    else if (windGustData.any((e) => e.round() >= 90))
      nivelWindGust = 2;
    else if (windGustData.any((e) => e.round() >= 70))
      nivelWindGust = 1;

    int nivelSnowAlert = 0;
    if (snowCmData.any((e) => e.round() > 20))
      nivelSnowAlert = 3;
    else if (snowCmData.any((e) => e.round() >= 10))
      nivelSnowAlert = 2;
    else if (snowCmData.any((e) => e.round() >= 5))
      nivelSnowAlert = 1;

    // Guardamos los IDs de las alertas que siguen activas en esta comprobación (cada 15 min)
    final Set<int> idsActivos = {};

    // AVISOS RAYOS UVA
    if (uvData.any((e) => e.round() >= 8)) {
      idsActivos.add(2);
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleRedUV(idioma),
        cuerpo: Utils.stringAlertUV8(idioma),
        id: 2,
      );
    }

    // LÓGICA AVISOS NIVEL LLUVIA
    if (nivelLluvia == 1)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleYellowRain(idioma),
        cuerpo: Utils.stringAlertRainAmount15to30(idioma),
        id: 3,
      );
    if (nivelLluvia == 2)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleOrangeRain(idioma),
        cuerpo: Utils.stringAlertRainAmount30to60(idioma),
        id: 4,
      );
    if (nivelLluvia == 3) {
      idsActivos.add(5);
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleRedRain(idioma),
        cuerpo: Utils.stringAlertRainAmount60ormore(idioma),
        id: 5,
      );
    }

    // LÓGICA AVISOS ALTAS TEMPERATURAS
    if (nivelTempAlta == 1)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleYellowTemp(idioma),
        cuerpo: Utils.stringAlertTemperature36to39(idioma),
        id: 6,
      );
    if (nivelTempAlta == 2)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleOrangeTemp(idioma),
        cuerpo: Utils.stringAlertTemperature40to44(idioma),
        id: 7,
      );
    if (nivelTempAlta == 3) {
      idsActivos.add(8);
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleRedTemp(idioma),
        cuerpo: Utils.stringAlertTemperature44ormore(idioma),
        id: 8,
      );
    }

    // LÓGICA AVISOS BAJAS TEMPERATURAS
    if (nivelTempBaja == 1)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleYellowLowTemp(idioma),
        cuerpo: Utils.stringAlertLowTemperature5to10(idioma),
        id: 9,
      );
    if (nivelTempBaja == 2)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleOrangeLowTemp(idioma),
        cuerpo: Utils.stringAlertLowTemperature10to15(idioma),
        id: 10,
      );
    if (nivelTempBaja == 3) {
      idsActivos.add(11);
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleRedLowTemp(idioma),
        cuerpo: Utils.stringAlertLowTemperature15ormore(idioma),
        id: 11,
      );
    }

    // LÓGICA AVISOS VELOCIDAD VIENTO
    if (nivelWindSpeed == 1)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleYellowWind(idioma),
        cuerpo: Utils.stringAlertWindSpeedYellow(idioma),
        id: 12,
      );
    if (nivelWindSpeed == 2)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleOrangeWind(idioma),
        cuerpo: Utils.stringAlertWindSpeedOrange(idioma),
        id: 13,
      );
    if (nivelWindSpeed == 3) {
      idsActivos.add(14);
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleRedWind(idioma),
        cuerpo: Utils.stringAlertWindSpeedRed(idioma),
        id: 14,
      );
    }

    // LÓGICA AVISOS RACHAS MÁXIMAS DE VIENTO
    if (nivelWindGust == 1)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleYellowGust(idioma),
        cuerpo: Utils.stringAlertWindGustsYellow(idioma),
        id: 15,
      );
    if (nivelWindGust == 2)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleOrangeGust(idioma),
        cuerpo: Utils.stringAlertWindGustsOrange(idioma),
        id: 16,
      );
    if (nivelWindGust == 3) {
      idsActivos.add(17);
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleRedGust(idioma),
        cuerpo: Utils.stringAlertWindGustsRed(idioma),
        id: 17,
      );
    }

    // LÓGICA NIEVE
    if (nivelSnowAlert == 1)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleYellowSnow(idioma),
        cuerpo: Utils.stringAlertSnowYellow(idioma),
        id: 18,
      );
    if (nivelSnowAlert == 2)
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleOrangeSnow(idioma),
        cuerpo: Utils.stringAlertSnowOrange(idioma),
        id: 19,
      );
    if (nivelSnowAlert == 3) {
      idsActivos.add(20);
      await NotificationService.mostrarNotificacion(
        titulo: Utils.stringAlertTitleRedSnow(idioma),
        cuerpo: Utils.stringAlertSnowRed(idioma),
        id: 20,
      );
    }

    // Destruimos los avisos críticos (los que se muestran incluso con notificaciones desactivadas)
    // si pasados los 15 minutos ya no hay aviso activo para ese ID
    const List<int> idsAvisosCriticos = [2, 5, 8, 11, 14, 17, 20];
    for (final id in idsAvisosCriticos) {
      if (!idsActivos.contains(id)) {
        await NotificationService.cancelarNotificacion(id);
      }
    }
  }

  static String getWeatherEmoji(int weatherCode) {
    switch (weatherCode) {
      case 0:
        return '☀️'; // Despejado
      case 1:
        return '🌤️'; // Mayormente despejado
      case 2:
        return '⛅'; // Parcialmente nublado
      case 3:
        return '☁️'; // Nublado
      case 45:
      case 48:
        return '🌫️'; // Niebla
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return '🌦️'; // Llovizna
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
      case 80:
      case 81:
      case 82:
        return '🌧️'; // Lluvia
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return '🌨️'; // Nieve
      case 95:
      case 96:
      case 99:
        return '⛈️'; // Tormenta
      default:
        return '🌡️'; // Por defecto si hay un código desconocido
    }
  }

  static Future<void> mandarNotificacionTiempoActual(
    int tempMax,
    int tempMin,
    Tiempo tiempoUbi,
    String nombreCiudad,
    String idiomaActual,
  ) async {
    String tituloNotificacion =
        "${Utils.getWeatherEmoji(tiempoUbi.current.weatherCode)} ${tiempoUbi.current.temperature2M.round()}ºC | ${Utils.obtenerTiempoText(tiempoUbi.current.weatherCode, idiomaActual)} ${Utils.stringIn(idiomaActual)} $nombreCiudad";
    String cuerpoNotificacion =
        "MAX☀️: $tempMax / MIN❄️: $tempMin (${Utils.stringOnlyLocalTime(idiomaActual)}: ${Utils.formatearHora(DateTime.parse(tiempoUbi.current.time))})";
    await NotificationService.mostrarNotificacion(
      titulo: tituloNotificacion,
      cuerpo: cuerpoNotificacion,
      id: 1,
    );
  }

  static String stringTituloPermisoDialogNotifications(String idioma) {
    if (idioma == 'es') return 'Permiso denegado';
    if (idioma == 'fr') return 'Permission refusée';
    if (idioma == 'it') return 'Permesso negato';
    if (idioma == 'de') return 'Berechtigung verweigert';
    if (idioma == 'ru') return 'В доступе отказано';
    if (idioma == 'pt') return 'Permissão negada';
    if (idioma == 'ca') return 'Permís denegat';
    if (idioma == 'he') return 'ההרשאה נדחתה';
    if (idioma == 'uk') return 'У доступі відмовлено';
    if (idioma == 'ar') return 'تم رفض الإذن';
    if (idioma == 'zh') return '权限被拒绝';
    if (idioma == 'ko') return '권한 거부됨';
    if (idioma == 'ja') return 'アクセスが拒否されました';
    return 'Permission denied';
  }

  static String stringCuerpoPermisoDialogNotifications(String idioma) {
    if (idioma == 'es')
      return 'Para recibir alertas del tiempo, necesitas activar las notificaciones en los ajustes de tu móvil.';
    if (idioma == 'fr')
      return 'Pour recevoir les alertes météo, vous devez activer les notifications dans les paramètres de votre appareil.';
    if (idioma == 'it')
      return 'Per ricevere gli avvisi meteo, devi attivare le notifiche nelle impostazioni del tuo dispositivo.';
    if (idioma == 'de')
      return 'Um Wetterwarnungen zu erhalten, müssen Sie die Benachrichtigungen in den Geräteeinstellungen aktivieren.';
    if (idioma == 'ru')
      return 'Чтобы получать оповещения о погоде, необходимо включить уведомления в настройках вашего устройства.';
    if (idioma == 'pt')
      return 'Para receber alertas meteorológicos, você precisa ativar as notificações nas configurações do seu dispositivo.';
    if (idioma == 'ca')
      return "Per rebre alertes del temps, has d'activar les notificacions a la configuració del teu mòbil.";
    if (idioma == 'he')
      return 'כדי לקבל התראות מזג אוויר, עליך להפעיל התראות בהגדרות המכשיר שלך.';
    if (idioma == 'uk')
      return 'Щоб отримувати сповіщення про погоду, потрібно ввімкнути їх у налаштуваннях вашого пристрою.';
    if (idioma == 'ar')
      return 'لتلقي تنبيهات الطقس، تحتاج إلى تمكين الإشعارات في إعدادات جهازك.';
    if (idioma == 'zh') return '要接收天气警报，您需要在设备设置中开启通知。';
    if (idioma == 'ko') return '날씨 알림을 받으려면 기기 설정에서 알림을 활성화해야 합니다.';
    if (idioma == 'ja') return '天気アラートを受け取るには、デバイスの設定で通知を有効にする必要があります。';
    return 'To receive weather alerts, you need to enable notifications in your device settings.';
  }

  static String stringCancelarDialog(String idioma) {
    if (idioma == 'es') return 'Cancelar';
    if (idioma == 'fr') return 'Annuler';
    if (idioma == 'it') return 'Annulla';
    if (idioma == 'de') return 'Abbrechen';
    if (idioma == 'ru') return 'Отмена';
    if (idioma == 'pt') return 'Cancelar';
    if (idioma == 'ca') return 'Cancel·lar';
    if (idioma == 'he') return 'ביטול';
    if (idioma == 'uk') return 'Скасувати';
    if (idioma == 'ar') return 'إلغاء';
    if (idioma == 'zh') return '取消';
    if (idioma == 'ko') return '취소';
    if (idioma == 'ja') return 'キャンセル';
    return 'Cancel';
  }

  static String stringIrAjustesDialog(String idioma) {
    if (idioma == 'es') return 'Ir a Ajustes';
    if (idioma == 'fr') return 'Aller aux paramètres';
    if (idioma == 'it') return 'Vai alle impostazioni';
    if (idioma == 'de') return 'Zu den Einstellungen';
    if (idioma == 'ru') return 'Перейти в настройки';
    if (idioma == 'pt') return 'Ir para Configurações';
    if (idioma == 'ca') return 'Anar a Configuració';
    if (idioma == 'he') return 'עבור להגדרות';
    if (idioma == 'uk') return 'Перейти до налаштувань';
    if (idioma == 'ar') return 'الذهاب إلى الإعدادات';
    if (idioma == 'zh') return '前往设置';
    if (idioma == 'ko') return '설정으로 이동';
    if (idioma == 'ja') return '設定に移動';
    return 'Go to Settings';
  }

  static String stringShowingResultsFor(String idioma) {
    if (idioma == 'es') return 'Mostrando resultados de';
    if (idioma == 'fr') return 'Affichage des résultats pour';
    if (idioma == 'it') return 'Mostrando i risultati per';
    if (idioma == 'de') return 'Zeige Ergebnisse für';
    if (idioma == 'ru') return 'Показаны результаты для';
    if (idioma == 'pt') return 'Mostrando resultados para';
    if (idioma == 'ca') return 'Mostrant resultats de';
    if (idioma == 'he') return 'מציג תוצאות עבור';
    if (idioma == 'uk') return 'Показані результати для';
    if (idioma == 'ar') return 'عرض النتائج لـ';
    if (idioma == 'zh') return '正在显示以下结果：';
    if (idioma == 'ko') return '다음의 결과 표시:';
    if (idioma == 'ja') return '次の結果を表示中:';
    return 'Showing results for';
  }

  static List<Widget> devolverWidgetCardAvisos(
    String idioma,
    TiempoHoras tiempoHoras,
  ) {
    List<double> uvData = tiempoHoras.uvIndex.take(24).toList();
    List<double> amountRainData = tiempoHoras.precipitation.take(24).toList();
    List<double> temperatureData = tiempoHoras.temperature2M.take(24).toList();
    List<double> windSpeedData = tiempoHoras.windSpeed10M.take(24).toList();
    List<double> windGustData = tiempoHoras.windGusts10M.take(24).toList();
    List<double> snowCmData = tiempoHoras.snowfall.take(24).toList();

    // Calculamos el nivel más alto de cada categoría
    int nivelLluvia = 0;
    if (amountRainData.any((e) => e >= 60))
      nivelLluvia = 3;
    else if (amountRainData.any((e) => e >= 30))
      nivelLluvia = 2;
    else if (amountRainData.any((e) => e >= 15))
      nivelLluvia = 1;

    int nivelTempAlta = 0;
    if (temperatureData.any((e) => e.round() > 44))
      nivelTempAlta = 3;
    else if (temperatureData.any((e) => e.round() >= 39))
      nivelTempAlta = 2;
    else if (temperatureData.any((e) => e.round() >= 36))
      nivelTempAlta = 1;

    int nivelTempBaja = 0;
    if (temperatureData.any((e) => e.round() < -15))
      nivelTempBaja = 3;
    else if (temperatureData.any((e) => e.round() <= -10))
      nivelTempBaja = 2;
    else if (temperatureData.any((e) => e.round() <= -5))
      nivelTempBaja = 1;

    int nivelWindSpeed = 0;
    if (windSpeedData.any((e) => e.round() >= 90))
      nivelWindSpeed = 3;
    else if (windSpeedData.any((e) => e.round() >= 70))
      nivelWindSpeed = 2;
    else if (windSpeedData.any((e) => e.round() >= 50))
      nivelWindSpeed = 1;

    int nivelWindGust = 0;
    if (windGustData.any((e) => e.round() >= 120))
      nivelWindGust = 3;
    else if (windGustData.any((e) => e.round() >= 90))
      nivelWindGust = 2;
    else if (windGustData.any((e) => e.round() >= 70))
      nivelWindGust = 1;

    int nivelSnowAlert = 0;
    if (snowCmData.any((e) => e.round() > 20))
      nivelSnowAlert = 3;
    else if (snowCmData.any((e) => e.round() >= 10))
      nivelSnowAlert = 2;
    else if (snowCmData.any((e) => e.round() >= 5))
      nivelSnowAlert = 1;

    List<Widget> avisos = [];

    // AVISOS RAYOS UVA
    if (uvData.any((e) => e.round() >= 8))
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringUVRays(idioma),
          color: Colors.red,
        ),
      );

    // LÓGICA AVISOS NIVEL LLUVIA
    if (nivelLluvia == 1)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringRain(idioma),
          color: Colors.yellow,
        ),
      );

    if (nivelLluvia == 2)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringRain(idioma),
          color: Colors.orange,
        ),
      );

    if (nivelLluvia == 3)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringRain(idioma),
          color: Colors.red,
        ),
      );

    // LÓGICA AVISOS ALTAS TEMPERATURAS
    if (nivelTempAlta == 1)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringHighTemperatures(idioma),
          color: Colors.yellow,
        ),
      );

    if (nivelTempAlta == 2)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringHighTemperatures(idioma),
          color: Colors.orange,
        ),
      );

    if (nivelTempAlta == 3)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringHighTemperatures(idioma),
          color: Colors.red,
        ),
      );

    // LÓGICA AVISOS BAJAS TEMPERATURAS
    if (nivelTempBaja == 1)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringLowTemperatures(idioma),
          color: Colors.yellow,
        ),
      );

    if (nivelTempBaja == 2)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringLowTemperatures(idioma),
          color: Colors.orange,
        ),
      );

    if (nivelTempBaja == 3)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringLowTemperatures(idioma),
          color: Colors.red,
        ),
      );

    // LÓGICA AVISOS VELOCIDAD VIENTO
    if (nivelWindSpeed == 1)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringWind(idioma),
          color: Colors.yellow,
        ),
      );

    if (nivelWindSpeed == 2)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringWind(idioma),
          color: Colors.orange,
        ),
      );

    if (nivelWindSpeed == 3)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringWind(idioma),
          color: Colors.red,
        ),
      );

    // LÓGICA AVISOS RACHAS MÁXIMAS DE VIENTO
    if (nivelWindGust == 1)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringWindGusts(idioma),
          color: Colors.yellow,
        ),
      );

    if (nivelWindGust == 2)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringWindGusts(idioma),
          color: Colors.orange,
        ),
      );

    if (nivelWindGust == 3)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringWindGusts(idioma),
          color: Colors.red,
        ),
      );

    // LÓGICA NIEVE
    if (nivelSnowAlert == 1)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringSnow(idioma),
          color: Colors.yellow,
        ),
      );

    if (nivelSnowAlert == 2)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringSnow(idioma),
          color: Colors.orange,
        ),
      );

    if (nivelSnowAlert == 3)
      avisos.add(
        CardHomeWidgetAlertWidget(
          cuerpo: Utils.stringSnow(idioma),
          color: Colors.red,
        ),
      );

    return avisos;
  }

  static String stringHighTemperatures(String idioma) {
    if (idioma == 'es') return 'Altas temperaturas';
    if (idioma == 'fr') return 'Températures élevées';
    if (idioma == 'it') return 'Alte temperature';
    if (idioma == 'de') return 'Hohe Temperaturen';
    if (idioma == 'ru') return 'Высокие температуры';
    if (idioma == 'pt') return 'Altas temperaturas';
    if (idioma == 'ca') return 'Altes temperatures';
    if (idioma == 'he') return 'טמפרטורות גבוהות';
    if (idioma == 'uk') return 'Високі температури';
    if (idioma == 'ar') return 'درجات حرارة مرتفعة';
    if (idioma == 'zh') return '高温';
    if (idioma == 'ko') return '고온';
    if (idioma == 'ja') return '高温';
    return 'High temperatures';
  }

  static String stringLowTemperatures(String idioma) {
    if (idioma == 'es') return 'Bajas temperaturas';
    if (idioma == 'fr') return 'Basses températures';
    if (idioma == 'it') return 'Basse temperature';
    if (idioma == 'de') return 'Niedrige Temperaturen';
    if (idioma == 'ru') return 'Низкие температуры';
    if (idioma == 'pt') return 'Baixas temperaturas';
    if (idioma == 'ca') return 'Baixes temperatures';
    if (idioma == 'he') return 'טמפרטורות נמוכות';
    if (idioma == 'uk') return 'Низькі температури';
    if (idioma == 'ar') return 'درجات حرارة منخفضة';
    if (idioma == 'zh') return '低温';
    if (idioma == 'ko') return '저온';
    if (idioma == 'ja') return '低温';
    return 'Low temperatures';
  }

  static String stringWindGusts(String idioma) {
    if (idioma == 'es') return 'Rachas de viento';
    if (idioma == 'fr') return 'Rafales de vent';
    if (idioma == 'it') return 'Raffiche di vento';
    if (idioma == 'de') return 'Windböen';
    if (idioma == 'ru') return 'Порывы ветра';
    if (idioma == 'pt') return 'Rajadas de vento';
    if (idioma == 'ca') return 'Ratxes de vent';
    if (idioma == 'he') return 'משבי רוח';
    if (idioma == 'uk') return 'Пориви вітру';
    if (idioma == 'ar') return 'هبات الرياح';
    if (idioma == 'zh') return '阵风';
    if (idioma == 'ko') return '돌풍';
    if (idioma == 'ja') return '突風';
    return 'Wind gusts';
  }

  static String stringSuper(String idioma) {
    if (idioma == 'es') return 'Súper';
    if (idioma == 'fr') return 'Super';
    if (idioma == 'it') return 'Super';
    if (idioma == 'de') return 'Super';
    if (idioma == 'ru') return 'Супер';
    if (idioma == 'pt') return 'Super';
    if (idioma == 'ca') return 'Súper';
    if (idioma == 'he') return 'סופר';
    if (idioma == 'uk') return 'Супер';
    if (idioma == 'ar')
      return 'سوبر'; // transliteración común, o 'رائع' (genial)
    if (idioma == 'zh') return '超级';
    if (idioma == 'ko') return '슈퍼';
    if (idioma == 'ja') return 'スーパー';
    return 'Super';
  }

  static String stringSuperFullMoonAdvisory(String idioma) {
    if (idioma == 'es') return '¡Súper luna llena visible solo hoy!';
    if (idioma == 'fr')
      return 'Super pleine lune visible seulement aujourd\'hui !';
    if (idioma == 'it') return 'Super luna piena visibile solo oggi!';
    if (idioma == 'de') return 'Supervollmond nur heute sichtbar!';
    if (idioma == 'ru') return 'Суперполнолуние видно только сегодня!';
    if (idioma == 'pt') return 'Superlua cheia visível apenas hoje!';
    if (idioma == 'ca') return 'Súper lluna plena visible només avui!';
    if (idioma == 'he') return 'סופר ירח מלא גלוי רק היום!';
    if (idioma == 'uk') return 'Суперповня видима лише сьогодні!';
    if (idioma == 'ar') return 'بدر عملاق مرئي اليوم فقط!';
    if (idioma == 'zh') return '超级满月仅限今日可见！';
    if (idioma == 'ko') return '슈퍼 보름달은 오늘만 볼 수 있습니다!';
    if (idioma == 'ja') return 'スーパー満月が見られるのは今日だけ！';

    // Fallback por defecto (Inglés)
    return 'Super full moon visible only today!';
  }

  static String stringSuperFullMoonDetailNotification(String idioma) {
    if (idioma == 'es')
      return 'Disfruta de una súper luna llena. Se verá más grande y brillante de lo habitual.';
    if (idioma == 'fr')
      return 'Profitez d\'une super pleine lune. Elle paraîtra plus grande et plus brillante que d\'habitude.';
    if (idioma == 'it')
      return 'Goditi una super luna piena. Apparirà più grande e luminosa del solito.';
    if (idioma == 'de')
      return 'Genieße einen Supervollmond. Er wird größer und heller als gewöhnlich erscheinen.';
    if (idioma == 'ru')
      return 'Наслаждайтесь суперполнолунием. Луна будет казаться больше и ярче, чем обычно.';
    if (idioma == 'pt')
      return 'Desfrute de uma superlua cheia. Ela parecerá maior e mais brilhante que o normal.';
    if (idioma == 'ca')
      return 'Gaudeix d\'una súper lluna plena. Es veurà més gran i brillant de l\'habitual.';
    if (idioma == 'he')
      return 'תיהנו מסופר ירח מלא. הוא ייראה גדול ובהיר מהרגיל.';
    if (idioma == 'uk')
      return 'Насолоджуйтесь суперповнею. Місяць здаватиметься більшим і яскравішим, ніж зазвичай.';
    if (idioma == 'ar')
      return 'استمتع ببدر عملاق. سيبدو القمر أكبر وأكثر إشراقاً من المعتاد.';
    if (idioma == 'zh') return '欣赏超级满月。它会比平时看起来更大更亮。';
    if (idioma == 'ko') return '슈퍼 보름달을 즐겨보세요. 평소보다 더 크고 밝게 보일 것입니다.';
    if (idioma == 'ja') return 'スーパー満月をお楽しみください。普段より大きく明るく見えます。';

    return 'Enjoy a super full moon. It will appear larger and brighter than usual.';
  }

  static String stringQuestionWhatArePerigeeApogee(String idioma) {
    if (idioma == 'es') return '¿Qué son el perigeo y el apogeo?';
    if (idioma == 'fr') return 'Que sont le périgée et l\'apogée ?';
    if (idioma == 'it') return 'Cosa sono il perigeo e l\'apogeo?';
    if (idioma == 'de') return 'Was sind Perigäum und Apogäum?';
    if (idioma == 'ru') return 'Что такое перигей и апогей?';
    if (idioma == 'pt') return 'O que são o perigeu e o apogeu?';
    if (idioma == 'ca') return 'Què són el perigeu i l\'apogeu?';
    if (idioma == 'he') return 'מהם פריגיאה ואפוגיאה?';
    if (idioma == 'uk') return 'Що таке перигей і апогей?';
    if (idioma == 'ar') return 'ما هو الحضيض والأوج؟';
    if (idioma == 'zh') return '什么是近地点和远地点？';
    if (idioma == 'ko') return '근지점과 원지점이란 무엇인가요?';
    if (idioma == 'ja') return '近地点と遠地点とは何ですか？';

    return 'What are perigee and apogee?';
  }

  static String stringExplanationPerigeeApogee(String idioma) {
    if (idioma == 'es')
      return 'La órbita de la Luna no es un círculo perfecto, sino una elipse. El perigeo es el punto donde la Luna está más cerca de la Tierra y se ve más grande y brillante. El apogeo es el punto donde está más lejos. Si el perigeo coincide con la luna llena, se produce una "súper luna".';
    if (idioma == 'fr')
      return 'L\'orbite de la Lune n\'est pas un cercle parfait, mais une ellipse. Le périgée est le point où la Lune est la plus proche de la Terre, paraissant plus grande et plus brillante. L\'apogée est le point où elle est la plus éloignée. Si le périgée coïncide avec la pleine lune, on l\'appelle une "super lune".';
    if (idioma == 'it')
      return 'L\'orbita della Luna non è un cerchio perfetto, ma un\'ellisse. Il perigeo è il punto in cui la Luna è più vicina alla Terra, apparendo più grande e luminosa. L\'apogeo è il punto in cui è più lontana. Se il perigeo coincide con la luna piena, si verifica una "super luna".';
    if (idioma == 'de')
      return 'Die Umlaufbahn des Mondes ist kein perfekter Kreis, sondern eine Ellipse. Das Perigäum ist der Punkt, an dem der Mond der Erde am nächsten ist und größer und heller erscheint. Das Apogäum ist der Punkt, an dem er am weitesten entfernt ist. Fällt das Perigäum mit dem Vollmond zusammen, spricht man von einem "Supervollmond".';
    if (idioma == 'ru')
      return 'Орбита Луны — не идеальный круг, а эллипс. Перигей — это точка, где Луна находится ближе всего к Земле и кажется больше и ярче. Апогей — точка, где она находится дальше всего. Если перигей совпадает с полнолунием, происходит «суперлуние».';
    if (idioma == 'pt')
      return 'A órbita da Lua não é um círculo perfeito, mas uma elipse. O perigeu é o ponto onde a Lua está mais próxima da Terra, parecendo maior e mais brilhante. O apogeu é o ponto onde está mais distante. Se o perigeu coincide com a lua cheia, ocorre uma "superlua".';
    if (idioma == 'ca')
      return 'L\'òrbita de la Lluna no és un cercle perfecte, sinó una el·lipse. El perigeu és el punt on la Lluna està més a prop de la Terra i es veu més gran i brillant. L\'apogeu és el punt on està més lluny. Si el perigeu coincideix amb la lluna plena, es produeix una "súper lluna".';
    if (idioma == 'he')
      return 'מסלול הירח אינו מעגל מושלם, אלא אליפסה. פריגיאה היא הנקודה שבה הירח קרוב ביותר לכדור הארץ ונראה גדול ובהיר יותר. אפוגיאה היא הנקודה שבה הוא רחוק ביותר. אם הפריגיאה חופפת לירח מלא, מתרחש "סופר ירח".';
    if (idioma == 'uk')
      return 'Орбіта Місяця — не ідеальне коло, а еліпс. Перигей — це точка, де Місяць знаходиться найближче до Землі і здається більшим та яскравішим. Апогей — точка, де він знаходиться найдалі. Якщо перигей збігається з повнею, виникає «супермісяць».';
    if (idioma == 'ar')
      return 'مدار القمر ليس دائرة مثالية، بل شكل بيضاوي. الحضيض هو النقطة التي يكون فيها القمر أقرب إلى الأرض ويبدو أكبر وأكثر إشراقاً. الأوج هو النقطة التي يكون فيها أبعد ما يمكن. إذا تزامن الحضيض مع اكتمال القمر، يحدث ما يسمى "القمر العملاق".';
    if (idioma == 'zh')
      return '月球的轨道不是一个完美的圆，而是一个椭圆。近地点是月球离地球最近的点，看起来更大更亮。远地点是月球离地球最远的点。如果近地点碰巧遇上满月，就会出现“超级满月”。';
    if (idioma == 'ko')
      return '달의 궤도는 완벽한 원이 아니라 타원입니다. 근지점은 달이 지구와 가장 가까운 지점으로, 더 크고 밝게 보입니다. 원지점은 가장 먼 지점입니다. 근지점이 보름달과 겹치면 \'슈퍼문\'이 발생합니다.';
    if (idioma == 'ja')
      return '月の軌道は完全な円ではなく楕円です。近地点は月が地球に最も近づく点であり、より大きく明るく見えます。遠地点は最も遠ざかる点です。近地点と満月が重なると「スーパームーン」になります。';

    return 'The Moon\'s orbit is not a perfect circle, but an ellipse. Perigee is the point where the Moon is closest to Earth, appearing larger and brighter. Apogee is the point where it is farthest. If perigee coincides with a full moon, a "supermoon" occurs.';
  }

  static String stringUnderstood(String idioma) {
    if (idioma == 'es') return 'Entendido';
    if (idioma == 'fr') return 'Compris';
    if (idioma == 'it') return 'Capito';
    if (idioma == 'de') return 'Verstanden';
    if (idioma == 'ru') return 'Понятно';
    if (idioma == 'pt') return 'Entendi';
    if (idioma == 'ca') return 'Entès';
    if (idioma == 'he') return 'מובן';
    if (idioma == 'uk') return 'Зрозуміло';
    if (idioma == 'ar') return 'مفهوم';
    if (idioma == 'zh') return '明白';
    if (idioma == 'ko') return '이해함';
    if (idioma == 'ja') return '了解';

    return 'Understood';
  }

  static String stringErrorTimeoutUbiSearchScreen(String idioma) {
    if (idioma == 'es')
      return 'No se puede obtener la ubicación en estos momentos';
    if (idioma == 'fr')
      return 'Impossible d\'obtenir la position pour le moment';
    if (idioma == 'it') return 'Impossibile ottenere la posizione al momento';
    if (idioma == 'de') return 'Standort kann derzeit nicht abgerufen werden';
    if (idioma == 'ru')
      return 'Не удается получить местоположение в данный момент';
    if (idioma == 'pt') return 'Não é possível obter a localização no momento';
    if (idioma == 'ca')
      return 'No es pot obtenir la ubicació en aquests moments';
    if (idioma == 'he') return 'לא ניתן לקבל את המיקום כעת';
    if (idioma == 'uk') return 'Наразі неможливо отримати місцезнаходження';
    if (idioma == 'ar') return 'لا يمكن الحصول على الموقع في الوقت الحالي';
    if (idioma == 'zh') return '目前无法获取位置';
    if (idioma == 'ko') return '현재 위치를 가져올 수 없습니다';
    if (idioma == 'ja') return '現在、位置情報を取得できません';
    return 'Cannot get the location right now';
  }

  static String stringAdviceWeatherLocationNotAvailable(String idioma) {
    if (idioma == 'es') return 'No disponible ahora mismo';
    if (idioma == 'fr') return 'Indisponible pour le moment';
    if (idioma == 'it') return 'Non disponibile al momento';
    if (idioma == 'de') return 'Derzeit nicht verfügbar';
    if (idioma == 'ru') return 'В данный момент недоступно';
    if (idioma == 'pt') return 'Indisponível no momento';
    if (idioma == 'ca') return 'No disponible ara mateix';
    if (idioma == 'he') return 'לא זמין כרגע';
    if (idioma == 'uk') return 'Зараз недоступно';
    if (idioma == 'ar') return 'غير متوفر حالياً';
    if (idioma == 'zh') return '目前不可用';
    if (idioma == 'ko') return '현재 이용할 수 없습니다';
    if (idioma == 'ja') return '現在利用できません';
    return 'Not available right now';
  }

  static String stringDescNotificationSetting(String idioma) {
    if (idioma == 'es')
      return 'No aplica para notificación de actualización de la app y avisos extremos';
    if (idioma == 'fr')
      return 'Ne s\'applique pas aux notifications de mise à jour de l\'application et aux alertes extrêmes';
    if (idioma == 'it')
      return 'Non si applica alle notifiche di aggiornamento dell\'app e agli avvisi estremi';
    if (idioma == 'de')
      return 'Gilt nicht für App-Update-Benachrichtigungen und Extremwarnungen';
    if (idioma == 'ru')
      return 'Не применяется к уведомлениям об обновлении приложения и экстренным предупреждениям';
    if (idioma == 'pt')
      return 'Não se aplica a notificações de atualização do app e avisos extremos';
    if (idioma == 'ca')
      return 'No s\'aplica a les notificacions d\'actualització de l\'app i avisos extrems';
    if (idioma == 'he')
      return 'לא חל על התראות עדכון אפליקציה והתראות קיצוניות';
    if (idioma == 'uk')
      return 'Не застосовується до сповіщень про оновлення додатку та екстрених попереджень';
    if (idioma == 'ar')
      return 'لا ينطبق على إشعارات تحديث التطبيق والتنبيهات القصوى';
    if (idioma == 'zh') return '不适用于应用更新通知和极端预警';
    if (idioma == 'ko') return '앱 업데이트 알림 및 극한 경보에는 적용되지 않습니다';
    if (idioma == 'ja') return 'アプリの更新通知および緊急警報には適用されません';
    return 'Does not apply to app update notifications and extreme alerts';
  }

  static String stringLocationSettings(String idioma) {
    if (idioma == 'es') return 'Ajustes de ubicación';
    if (idioma == 'fr') return 'Paramètres de localisation';
    if (idioma == 'it') return 'Impostazioni sulla posizione';
    if (idioma == 'de') return 'Standorteinstellungen';
    if (idioma == 'ru') return 'Настройки местоположения';
    if (idioma == 'pt') return 'Configurações de localização';
    if (idioma == 'ca') return 'Configuració d\'ubicació';
    if (idioma == 'he') return 'הגדרות מיקום';
    if (idioma == 'uk') return 'Налаштування місцезнаходження';
    if (idioma == 'ar') return 'إعدادات الموقع';
    if (idioma == 'zh') return '位置设置';
    if (idioma == 'ko') return '위치 설정';
    if (idioma == 'ja') return '位置情報の設定';
    return 'Location settings';
  }

  static String stringLocationOnboardingTitle(String idioma) {
    if (idioma == 'es') return 'Elige tu ubicación';
    if (idioma == 'fr') return 'Choisissez votre position';
    if (idioma == 'it') return 'Scegli la tua posizione';
    if (idioma == 'de') return 'Wähle deinen Standort';
    if (idioma == 'ru') return 'Выберите ваше местоположение';
    if (idioma == 'pt') return 'Escolha a sua localização';
    if (idioma == 'ca') return 'Tria la teva ubicació';
    if (idioma == 'he') return 'בחר את המיקום שלך';
    if (idioma == 'uk') return 'Виберіть своє місцезнаходження';
    if (idioma == 'ar') return 'اختر موقعك';
    if (idioma == 'zh') return '选择您的位置';
    if (idioma == 'ko') return '위치를 선택하세요';
    if (idioma == 'ja') return '場所を選択';
    return 'Choose your location';
  }

  static String stringTituloGpsDialogLocation(String idioma) {
    if (idioma == 'es') return 'La ubicación del dispositivo está desactivada';
    if (idioma == 'fr') return 'La localisation de l\'appareil est désactivée';
    if (idioma == 'it') return 'La posizione del dispositivo è disattivata';
    if (idioma == 'de') return 'Der Gerätestandort ist deaktiviert';
    if (idioma == 'ru') return 'Геолокация устройства отключена';
    if (idioma == 'pt') return 'A localização do dispositivo está desativada';
    if (idioma == 'ca') return 'La ubicació del dispositiu està desactivada';
    if (idioma == 'he') return 'מיקום המכשיר מושבת';
    if (idioma == 'uk') return 'Геолокацію пристрою вимкнено';
    if (idioma == 'ar') return 'تم إيقاف تشغيل موقع الجهاز';
    if (idioma == 'zh') return '设备位置信息已关闭';
    if (idioma == 'ko') return '기기 위치 서비스가 꺼져 있습니다';
    if (idioma == 'ja') return 'デバイスの位置情報がオフになっています';
    return 'The device location is disabled';
  }

  static String stringCuerpoGpsDialogLocation(String idioma) {
    if (idioma == 'es')
      return 'Debes activar tu ubicación en tu dispositivo para poder recibir el tiempo en tu zona';
    if (idioma == 'fr')
      return 'Vous devez activer la localisation sur votre appareil pour recevoir la météo de votre zone';
    if (idioma == 'it')
      return 'Devi attivare la posizione sul tuo dispositivo per ricevere il meteo della tua zona';
    if (idioma == 'de')
      return 'Du musst den Standort auf deinem Gerät aktivieren, um das Wetter in deiner Region zu erhalten';
    if (idioma == 'ru')
      return 'Вам необходимо включить геолокацию на вашем устройстве, чтобы получать прогноз погоды в вашем районе';
    if (idioma == 'pt')
      return 'Deve ativar a localização no seu dispositivo para poder receber a meteorologia na sua zona';
    if (idioma == 'ca')
      return 'Has d\'activar la ubicació al teu dispositiu per poder rebre el temps a la teva zona';
    if (idioma == 'he')
      return 'עליך להפעיל את שירותי המיקום במכשיר שלך כדי לקבל את מזג האוויר באזורך';
    if (idioma == 'uk')
      return 'Ви повинні ввімкнути геолокацію на своєму пристрої, щоб отримувати погоду у вашому регіоні';
    if (idioma == 'ar')
      return 'يجب عليك تفعيل الموقع على جهازك لتتمكن من تلقي حالة الطقس في منطقتك';
    if (idioma == 'zh') return '您必须在设备上开启位置信息才能接收所在地区的天气';
    if (idioma == 'ko') return '해당 지역의 날씨를 받으려면 기기에서 위치 서비스를 활성화해야 합니다';
    if (idioma == 'ja') return 'お住まいの地域の天気予報を受け取るには、デバイスの位置情報を有効にする必要があります';
    return "You must enable your device location in order to receive your zone's weather";
  }

  static String stringTituloPermisoDialogLocation(String idioma) {
    if (idioma == 'es') return 'Permiso de ubicación denegado';
    if (idioma == 'fr') return 'Autorisation de localisation refusée';
    if (idioma == 'it') return 'Autorizzazione alla posizione negata';
    if (idioma == 'de') return 'Standortberechtigung verweigert';
    if (idioma == 'ru') return 'Доступ к геолокации запрещён';
    if (idioma == 'pt') return 'Permissão de localização negada';
    if (idioma == 'ca') return 'Permís d\'ubicació denegat';
    if (idioma == 'he') return 'הרשאת מיקום נדחתה';
    if (idioma == 'uk') return 'Дозвіл на геолокацію відхилено';
    if (idioma == 'ar') return 'تم رفض إذن الموقع';
    if (idioma == 'zh') return '位置权限被拒绝';
    if (idioma == 'ko') return '위치 권한이 거부되었습니다';
    if (idioma == 'ja') return '位置情報の許可が拒否されました';
    return 'Location permission disabled';
  }

  static String stringCuerpoPermisoDialogLocation(String idioma) {
    if (idioma == 'es')
      return 'Debes activar el permiso de ubicación para la app en los ajustes del móvil';
    if (idioma == 'fr')
      return 'Vous devez activer l\'autorisation de localisation pour l\'application dans les paramètres du téléphone';
    if (idioma == 'it')
      return 'Devi attivare l\'autorizzazione alla posizione per l\'app nelle impostazioni del telefono';
    if (idioma == 'de')
      return 'Du musst die Standortberechtigung für die App in den Geräteeinstellungen aktivieren';
    if (idioma == 'ru')
      return 'Вам необходимо включить разрешение на доступ к геолокации для приложения в настройках телефона';
    if (idioma == 'pt')
      return 'Deve ativar a permissão de localização para o app nas configurações do dispositivo';
    if (idioma == 'ca')
      return 'Has d\'activar el permís d\'ubicació per a l\'app als ajustos del mòbil';
    if (idioma == 'he')
      return 'עליך להפעיל את הרשאת המיקום עבור האפליקציה בהגדרות המכשיר';
    if (idioma == 'uk')
      return 'Ви повинні ввімкнути дозвіл на геолокацію для додатка в налаштуваннях телефону';
    if (idioma == 'ar')
      return 'يجب عليك تفعيل إذن الموقع للتطبيق في إعدادات الهاتف';
    if (idioma == 'zh') return '您需要在手机设置中为该应用开启位置权限';
    if (idioma == 'ko') return '휴대폰 설정에서 앱의 위치 권한을 활성화해야 합니다';
    if (idioma == 'ja') return 'スマートフォンの設定でアプリの位置情報の許可を有効にする必要があります';
    return 'You need to enable the location permission for the app in your device settings';
  }

  static String stringLocationText(String idioma) {
    if (idioma == 'es') return 'Ubicación';
    if (idioma == 'fr') return 'Localisation';
    if (idioma == 'it') return 'Posizione';
    if (idioma == 'de') return 'Standort';
    if (idioma == 'ru') return 'Местоположение';
    if (idioma == 'pt') return 'Localização';
    if (idioma == 'ca') return 'Ubicació';
    if (idioma == 'he') return 'מיקום';
    if (idioma == 'uk') return 'Місцезнаходження';
    if (idioma == 'ar') return 'الموقع';
    if (idioma == 'zh') return '位置';
    if (idioma == 'ko') return '위치';
    if (idioma == 'ja') return '位置情報';
    return 'Location';
  }

  static String stringAdvisoryLocationNotEnabled(String idioma) {
    if (idioma == 'es')
      return 'Al no tener activado la ubicación debes buscar y elegir una ubicación por defecto';
    if (idioma == 'fr')
      return 'La localisation étant désactivée, vous devez rechercher et choisir un emplacement par défaut';
    if (idioma == 'it')
      return 'Avendo la posizione disattivata, devi cercare e scegliere una posizione predefinita';
    if (idioma == 'de')
      return 'Da der Standort deaktiviert ist, musst du einen Standardstandort suchen und auswählen';
    if (idioma == 'ru')
      return 'Поскольку геолокация отключена, вам необходимо найти и выбрать местоположение по умолчанию';
    if (idioma == 'pt')
      return 'Como a localização está desativada, deve procurar e escolher uma localização predefinida';
    if (idioma == 'ca')
      return 'En no tenir activada la ubicació, has de buscar i triar una ubicació per defecte';
    if (idioma == 'he')
      return 'מאחר שהמיקום מושבת, עליך לחפש ולבחור מיקום ברירת מחדל';
    if (idioma == 'uk')
      return 'Оскільки геолокацію вимкнено, вам потрібно знайти та вибрати місцезнаходження за замовчуванням';
    if (idioma == 'ar')
      return 'نظرًا لإيقاف تشغيل الموقع، يجب عليك البحث عن موقع افتراضي واختياره';
    if (idioma == 'zh') return '由于未开启位置信息，您需要搜索并选择一个默认位置';
    if (idioma == 'ko') return '위치 서비스가 비활성화되어 있으므로 기본 위치를 검색하여 선택해야 합니다';
    if (idioma == 'ja') return '位置情報が無効になっているため、デフォルトの場所を検索して選択する必要があります';
    return 'If you have disabled the location you need to search and choose a default location';
  }

  static String stringChoosen(String idioma) {
    if (idioma == 'es') return 'ELEGIDO';
    if (idioma == 'fr') return 'CHOISI';
    if (idioma == 'it') return 'SCELTO';
    if (idioma == 'de') return 'GEWÄHLT';
    if (idioma == 'ru') return 'ВЫБРАНО';
    if (idioma == 'pt') return 'ESCOLHIDO';
    if (idioma == 'ca') return 'TRIAT';
    if (idioma == 'he') return 'נבחר';
    if (idioma == 'uk') return 'ОБРАНО';
    if (idioma == 'ar') return 'مُختار';
    if (idioma == 'zh') return '已选择';
    if (idioma == 'ko') return '선택됨';
    if (idioma == 'ja') return '選択済み';
    return 'CHOSEN';
  }

  static String stringChoose(String idioma) {
    if (idioma == 'es') return 'ELEGIR';
    if (idioma == 'fr') return 'CHOISIR';
    if (idioma == 'it') return 'SCEGLI';
    if (idioma == 'de') return 'WÄHLEN';
    if (idioma == 'ru') return 'ВЫБРАТЬ';
    if (idioma == 'pt') return 'ESCOLHER';
    if (idioma == 'ca') return 'TRIAR';
    if (idioma == 'he') return 'בחר';
    if (idioma == 'uk') return 'ОБРАТИ';
    if (idioma == 'ar') return 'اختر';
    if (idioma == 'zh') return '选择';
    if (idioma == 'ko') return '선택';
    if (idioma == 'ja') return '選択';
    return 'CHOOSE';
  }

  static String stringSaveChanges(String idioma) {
    if (idioma == 'es') return 'Guardar cambios';
    if (idioma == 'fr') return 'Enregistrer les modifications';
    if (idioma == 'it') return 'Salva modifiche';
    if (idioma == 'de') return 'Änderungen speichern';
    if (idioma == 'ru') return 'Сохранить изменения';
    if (idioma == 'pt') return 'Guardar alterações';
    if (idioma == 'ca') return 'Desa els canvis';
    if (idioma == 'he') return 'שמור שינויים';
    if (idioma == 'uk') return 'Зберегти зміни';
    if (idioma == 'ar') return 'حفظ التغييرات';
    if (idioma == 'zh') return '保存更改';
    if (idioma == 'ko') return '변경 사항 저장';
    if (idioma == 'ja') return '変更を保存';
    return 'Save changes';
  }

  static String stringDefaultLocation(String idioma) {
    if (idioma == 'es') return 'Ubicación por defecto';
    if (idioma == 'fr') return 'Emplacement par défaut';
    if (idioma == 'it') return 'Posizione predefinita';
    if (idioma == 'de') return 'Standardstandort';
    if (idioma == 'ru') return 'Местоположение по умолчанию';
    if (idioma == 'pt') return 'Localização predefinida';
    if (idioma == 'ca') return 'Ubicació per defecte';
    if (idioma == 'he') return 'מיקום ברירת מחדל';
    if (idioma == 'uk') return 'Місцезнаходження за замовчуванням';
    if (idioma == 'ar') return 'الموقع الافتراضي';
    if (idioma == 'zh') return '默认位置';
    if (idioma == 'ko') return '기본 위치';
    if (idioma == 'ja') return 'デフォルトの場所';
    return 'Default location';
  }

  static String stringAIScreenAppBar(String idioma) {
    if (idioma == 'es' ||
        idioma == 'fr' ||
        idioma == 'it' ||
        idioma == 'pt' ||
        idioma == 'ca') {
      return "Sunny IA";
    }
    return "Sunny AI";
  }

  static String stringMiddleTittleAIScreen(String idioma) {
    if (idioma == 'es')
      return 'Pregunta por el tiempo en tu ubicación o en cualquier ciudad del mundo.';
    if (idioma == 'fr')
      return "Demandez la météo de votre position ou de n'importe quelle ville du monde.";
    if (idioma == 'it')
      return 'Chiedi il meteo nella tua posizione o in qualsiasi città del mondo.';
    if (idioma == 'de')
      return 'Frage nach dem Wetter an deinem Standort oder in einer beliebigen Stadt der Welt.';
    if (idioma == 'ru')
      return 'Спросите о погоде в вашем местоположении или в любом городе мира.';
    if (idioma == 'pt')
      return 'Pergunte sobre o tempo na sua localização ou em qualquer cidade do mundo.';
    if (idioma == 'ca')
      return 'Pregunta pel temps a la teva ubicació o a qualsevol ciutat del món.';
    if (idioma == 'he') return 'שאל על מזג האוויר במיקום שלך או בכל עיר בעולם.';
    if (idioma == 'uk')
      return 'Запитайте про погоду у вашому місці або в будь-якому місті світу.';
    if (idioma == 'ar')
      return 'اسأل عن الطقس في موقعك أو في أي مدينة في العالم.';
    if (idioma == 'zh') return '询问您所在位置或世界上任何城市的天气。';
    if (idioma == 'ko') return '현재 위치나 전 세계 어느 도시의 날씨든 물어보세요.';
    if (idioma == 'ja') return '現在地や世界中の都市の天気について質問してください。';
    return 'Ask about the weather in your location or in any city in the world.';
  }

  static String stringAISuggestion1(String idioma, String ciudadActual) {
    final ciudad = ciudadActual.split(RegExp(r'[,，、]')).first.trim();
    final hayCiudad = ciudad.isNotEmpty;

    if (idioma == 'es')
      return hayCiudad
          ? '¿Qué tiempo hará mañana en $ciudad?'
          : '¿Qué tiempo hará mañana en mi ubicación?';
    if (idioma == 'fr')
      return hayCiudad
          ? 'Quel temps fera-t-il demain à $ciudad ?'
          : 'Quel temps fera-t-il demain à ma position ?';
    if (idioma == 'it')
      return hayCiudad
          ? 'Che tempo farà domani a $ciudad?'
          : 'Che tempo farà domani nella mia posizione?';
    if (idioma == 'de')
      return hayCiudad
          ? 'Wie wird das Wetter morgen in $ciudad?'
          : 'Wie wird das Wetter morgen an meinem Standort?';
    if (idioma == 'ru')
      return hayCiudad
          ? 'Какая погода будет завтра в $ciudad?'
          : 'Какая погода будет завтра в моем местоположении?';
    if (idioma == 'pt')
      return hayCiudad
          ? 'Como estará o tempo amanhã em $ciudad?'
          : 'Como estará o tempo amanhã na minha localização?';
    if (idioma == 'ca')
      return hayCiudad
          ? 'Quin temps farà demà a $ciudad?'
          : 'Quin temps farà demà a la meva ubicació?';
    if (idioma == 'he')
      return hayCiudad
          ? 'מה יהיה מזג האוויר מחר ב$ciudad?'
          : 'מה יהיה מזג האוויר מחר במיקום שלי?';
    if (idioma == 'uk')
      return hayCiudad
          ? 'Яка погода буде завтра в $ciudad?'
          : 'Яка погода буде завтра у моєму місці?';
    if (idioma == 'ar')
      return hayCiudad
          ? 'كيف سيكون الطقس غدًا في $ciudad؟'
          : 'كيف سيكون الطقس غدًا في موقعي؟';
    if (idioma == 'zh') return hayCiudad ? '$ciudad明天天气怎么样？' : '我所在的位置明天天气怎么样？';
    if (idioma == 'ko')
      return hayCiudad ? '내일 $ciudad 날씨는 어떨까요?' : '내 위치의 내일 날씨는 어떨까요?';
    if (idioma == 'ja')
      return hayCiudad ? '$ciudadの明日の天気はどうなりますか？' : '現在地の明日の天気はどうなりますか？';
    return hayCiudad
        ? 'What will the weather be like tomorrow in $ciudad?'
        : 'What will the weather be like tomorrow in my location?';
  }

  static String stringAISuggestion2(String idioma) {
    if (idioma == 'es') return '¿Necesito paraguas hoy?';
    if (idioma == 'fr') return "Ai-je besoin d'un parapluie aujourd'hui ?";
    if (idioma == 'it') return "Ho bisogno dell'ombrello oggi?";
    if (idioma == 'de') return 'Brauche ich heute einen Regenschirm?';
    if (idioma == 'ru') return 'Мне понадобится зонт сегодня?';
    if (idioma == 'pt') return 'Preciso de guarda-chuva hoje?';
    if (idioma == 'ca') return 'Necessito paraigua avui?';
    if (idioma == 'he') return 'האם אני צריך מטרייה היום?';
    if (idioma == 'uk') return 'Чи потрібна мені парасолька сьогодні?';
    if (idioma == 'ar') return 'هل أحتاج إلى مظلة اليوم؟';
    if (idioma == 'zh') return '今天我需要带伞吗？';
    if (idioma == 'ko') return '오늘 우산이 필요할까요?';
    if (idioma == 'ja') return '今日は傘が必要ですか？';
    return 'Do I need an umbrella today?';
  }

  static String stringAISuggestion3(String idioma) {
    final city = AICities.getRandomCity(idioma);

    if (idioma == 'es') return 'Dime el tiempo para mañana en $city';
    if (idioma == 'fr') return 'Dis-moi la météo pour demain à $city';
    if (idioma == 'it') return 'Dimmi il meteo per domani a $city';
    if (idioma == 'de') return 'Sag mir das Wetter für morgen in $city';
    if (idioma == 'ru') return 'Скажи мне погоду на завтра в $city';
    if (idioma == 'pt') return 'Diz-me o tempo para amanhã em $city';
    if (idioma == 'ca') return 'Digues-me el temps per a demà a $city';
    if (idioma == 'he') return 'תגיד לי מה מזג האוויר למחר ב$city';
    if (idioma == 'uk') return 'Скажи мені погоду на завтра $city';
    if (idioma == 'ar') return 'أخبرني عن حالة الطقس غدًا في $city';
    if (idioma == 'zh') return '告诉我$city明天的天气';
    if (idioma == 'ko') return '내일 $city 날씨 알려줘';
    if (idioma == 'ja') return '明日の$cityの天気を教えて';
    return 'Tell me the weather for tomorrow in $city';
  }

  static String stringHintTextAIScreen(String idioma) {
    if (idioma == 'es') return 'Pregunta sobre el tiempo...';
    if (idioma == 'fr') return 'Posez une question sur la météo...';
    if (idioma == 'it') return 'Chiedi informazioni sul meteo...';
    if (idioma == 'de') return 'Frag nach dem Wetter...';
    if (idioma == 'ru') return 'Спросите о погоде...';
    if (idioma == 'pt') return 'Pergunte sobre o tempo...';
    if (idioma == 'ca') return 'Pregunta sobre el temps...';
    if (idioma == 'he') return 'שאל על מזג האוויר...';
    if (idioma == 'uk') return 'Запитайте про погоду...';
    if (idioma == 'ar') return 'اسأل عن الطقس...';
    if (idioma == 'zh') return '询问天气...';
    if (idioma == 'ko') return '날씨에 대해 물어보세요...';
    if (idioma == 'ja') return '天気について質問する...';
    return 'Ask about the weather...';
  }

  static String stringErrorAIServerDown(String idiomaActual) {
    if (idiomaActual == 'es')
      return 'El asistente de IA no está disponible en este momento. Inténtalo de nuevo más tarde.';
    if (idiomaActual == 'fr')
      return "L'assistant IA n'est pas disponible pour le moment. Réessayez plus tard.";
    if (idiomaActual == 'it')
      return "L'assistente IA non è disponibile al momento. Riprova più tardi.";
    if (idiomaActual == 'de')
      return 'Der KI-Assistent ist derzeit nicht verfügbar. Bitte versuche es später erneut.';
    if (idiomaActual == 'ru')
      return 'ИИ-помощник сейчас недоступен. Пожалуйста, попробуйте позже.';
    if (idiomaActual == 'pt')
      return 'O assistente de IA não está disponível no momento. Tente novamente mais tarde.';
    if (idiomaActual == 'ca')
      return "L'assistent d'IA no està disponible en aquest moment. Torna-ho a provar més tard.";
    if (idiomaActual == 'he')
      return 'עוזר ה-AI אינו זמין כרגע. נסה שוב מאוחר יותר.';
    if (idiomaActual == 'uk')
      return 'ШІ-помічник зараз недоступний. Спробуйте пізніше.';
    if (idiomaActual == 'ar')
      return 'مساعد الذكاء الاصطناعي غير متوفر حاليًا. يرجى المحاولة مرة أخرى لاحقًا.';
    if (idiomaActual == 'zh') return 'AI 助手当前不可用，请稍后再试。';
    if (idiomaActual == 'ko') return '현재 AI 어시스턴트를 사용할 수 없습니다. 나중에 다시 시도해 주세요.';
    if (idiomaActual == 'ja') return '現在AIアシスタントを利用できません。後でもう一度お試しください。';
    return 'The AI assistant is currently unavailable. Please try again later.';
  }

  static String stringAIThinking(String idioma) {
  if (idioma == 'es') return 'Sunny IA está pensando...';
  if (idioma == 'fr') return 'Sunny IA réfléchit...';
  if (idioma == 'it') return 'Sunny IA sta pensando...';
  if (idioma == 'de') return 'Sunny AI denkt nach...';
  if (idioma == 'ru') return 'Sunny AI думает...';
  if (idioma == 'pt') return 'Sunny IA está a pensar...';
  if (idioma == 'ca') return 'Sunny IA està pensant...';
  if (idioma == 'he') return 'Sunny AI חושב...';
  if (idioma == 'uk') return 'Sunny AI думає...';
  if (idioma == 'ar') return 'Sunny AI يفكر...';
  if (idioma == 'zh') return 'Sunny AI 正在思考...';
  if (idioma == 'ko') return 'Sunny AI가 생각 중입니다...';
  if (idioma == 'ja') return 'Sunny AIが考えています...';
  return 'Sunny AI is thinking...';
}

  static String stringAdvisoryAICanMakeErrors(String idioma) {
  if (idioma == 'es') return "Sunny IA es un agente de IA y puede cometer errores o fallar";
  if (idioma == 'fr') return "Sunny IA est un agent d'IA et peut commettre des erreurs ou rencontrer des pannes";
  if (idioma == 'it') return "Sunny IA è un agente di IA e può commettere errori o avere malfunzionamenti";
  if (idioma == 'de') return "Sunny AI ist ein KI-Agent und kann Fehler machen oder ausfallen";
  if (idioma == 'ru') return "Sunny AI — это ИИ-агент, он может совершать ошибки или давать сбои";
  if (idioma == 'pt') return "Sunny IA é um agente de IA e pode cometer erros ou falhar";
  if (idioma == 'ca') return "Sunny IA és un agent d'IA i pot cometre errors o fallar";
  if (idioma == 'he') return "Sunny AI הוא סוכן בינה מלאכותית ועלול לעשות טעויות או להיכשל";
  if (idioma == 'uk') return "Sunny AI — це ШІ-агент, який може припускатися помилок або давати збої";
  if (idioma == 'ar') return "Sunny AI هو وكيل ذكاء اصطناعي وقد يرتكب أخطاء أو يتعطل";
  if (idioma == 'zh') return "Sunny AI 是一个人工智能代理，可能会出错或发生故障";
  if (idioma == 'ko') return "Sunny AI는 AI 에이전트이므로 실수를 하거나 오류가 발생할 수 있습니다";
  if (idioma == 'ja') return "Sunny AIはAIエージェントであり、間違いを犯したり不具合が発生したりする可能性があります";
  return "Sunny AI is an AI agent and can make errors or fail";
}
}
