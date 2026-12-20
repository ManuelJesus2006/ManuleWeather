import 'dart:async';
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:manule_weather/presentation/screens/ai_screen.dart';
import 'package:manule_weather/presentation/widgets/fase_lunar_widget.dart';
import 'package:manule_weather/presentation/widgets/moonrise_moonset_widget.dart';
import 'package:manule_weather/presentation/widgets/sunrise_sunset_widget.dart';
import 'package:manule_weather/presentation/widgets/weather_hour_detail.dart';
import 'package:manule_weather/providers/config_provider.dart';
import 'package:manule_weather/providers/navigation_provider.dart';
import 'package:manule_weather/providers/weather_provider.dart';
import 'package:manule_weather/utils/Utils.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Usamos WidgetsBindingObserver para detectar cuando la app vuelve de segundo plano
class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // Keys para lanzar el pull-to-refresh programáticamente según la pestaña activa
  final GlobalKey<RefreshIndicatorState> _refreshKeyInicio =
      GlobalKey<RefreshIndicatorState>();
  final GlobalKey<RefreshIndicatorState> _refreshKeyDias =
      GlobalKey<RefreshIndicatorState>();
  final GlobalKey<RefreshIndicatorState> _refreshKeyHoras =
      GlobalKey<RefreshIndicatorState>();
  final PageController _pageController = PageController();
  int _lastAnimatedPage = 0;
  bool _isAutoRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _pageController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver a abrir la app desde segundo plano (widget, icono, recientes...) comprobamos si toca refrescar
    if (state == AppLifecycleState.resumed) {
      _comprobarYActualizarAlReanudar();
    }
  }

  Future<void> _comprobarYActualizarAlReanudar() async {
    if (!mounted || _isAutoRefreshing) return;
    final weatherProvider = Provider.of<WeatherProvider>(
      context,
      listen: false,
    );
    if (!weatherProvider.necesitaActualizarAlReanudar()) return;

    _isAutoRefreshing = true;
    final navigationProvider = Provider.of<NavigationProvider>(
      context,
      listen: false,
    );
    final configProvider = Provider.of<ConfigProvider>(context, listen: false);

    // Esperamos al siguiente frame para asegurar que el RefreshIndicator esté montado
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (!mounted) return;
        switch (navigationProvider.indiceActual) {
          case 0:
            await _refreshKeyInicio.currentState?.show();
            break;
          case 1:
            await _refreshKeyDias.currentState?.show();
            break;
          case 2:
            await _refreshKeyHoras.currentState?.show();
            break;
          default:
            // Si está en el chat de IA (sin RefreshIndicator), actualizamos en segundo plano
            await weatherProvider.actualizarDatos(
              configProvider.idiomaActual,
              configProvider.isUbiActive!,
              configProvider.defaultUbiLatitude,
              configProvider.defaultUbiLongitude,
            );
        }
      } catch (_) {
        // Si falla la red en el refresco silencioso de la pestaña de IA, evitamos crasheos
      } finally {
        _isAutoRefreshing = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    final navigationProvider = Provider.of<NavigationProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);

    // Sincronizamos el PageController si el índice cambió desde cualquier parte de la app
    if (_lastAnimatedPage != navigationProvider.indiceActual) {
      _lastAnimatedPage = navigationProvider.indiceActual;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController.hasClients) {
          _pageController.animateToPage(
            _lastAnimatedPage,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }

    return Scaffold(
      // extendBody hace que el fondo de la pantalla siga hasta abajo detrás de la píldora, sin franja plana
      extendBody: true,
      // PageView desliza izquierda/derecha según la pestaña destino sin duplicar las GlobalKey
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildInicio(context, weatherProvider, screenWidth, configProvider),
          _buildPantallaPorDias(
            context,
            weatherProvider,
            navigationProvider,
            screenWidth,
            configProvider,
          ),
          _buildTiempoPorHoras(
            context,
            weatherProvider,
            screenWidth,
            configProvider,
            navigationProvider,
          ),
          const AIScreen(),
        ],
      ),
      bottomNavigationBar: _buildFloatingBottomBar(
        navigationProvider,
        configProvider,
      ),
    );
  }

  Widget _buildFloatingBottomBar(
    NavigationProvider navigationProvider,
    ConfigProvider configProvider,
  ) {
    final isDark = configProvider.isDarkTheme;
    final currentIndex = navigationProvider.indiceActual;
    final idioma = configProvider.idiomaActual;

    final List<({IconData icon, String label, bool isBeta})> items = [
      (
        icon: Icons.home_rounded,
        label: Utils.stringHome(idioma),
        isBeta: false,
      ),
      (
        icon: Icons.date_range_rounded,
        label: Utils.stringDaily(idioma),
        isBeta: false,
      ),
      (
        icon: Icons.timer_rounded,
        label: Utils.stringHourly(idioma),
        isBeta: false,
      ),
      (
        icon: Icons.auto_awesome,
        label: Utils.stringAIScreenAppBar(idioma),
        isBeta: true,
      ),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E242B) : Colors.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / items.length;
              return Stack(
                children: [
                  // Indicador tipo píldora que se desliza hacia el lado de la pestaña seleccionada
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    left: currentIndex * tabWidth + 5,
                    top: 5,
                    bottom: 5,
                    width: tabWidth - 10,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.blue.withValues(alpha: 0.22)
                            : Colors.blue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(items.length, (index) {
                      final item = items[index];
                      final isSelected = index == currentIndex;
                      final activeColor = isDark
                          ? Colors.blue[300]!
                          : Colors.blue[700]!;
                      final inactiveColor = isDark
                          ? Colors.grey[400]!
                          : Colors.grey[700]!;
                      final color = isSelected ? activeColor : inactiveColor;

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => navigationProvider.cambiarIndice(index),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(item.icon, size: 23, color: color),
                                    if (item.isBeta)
                                      Positioned(
                                        top: -4,
                                        right: -24,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade700,
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                          ),
                                          child: const Text(
                                            'BETA',
                                            style: TextStyle(
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInicio(
    BuildContext context,
    WeatherProvider weatherProvider,
    double screenWidth,
    ConfigProvider configProvider,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final puntosUVA = weatherProvider.tiempoActual!.current.uvIndex != null
        ? Utils.getPuntosRayosUva(weatherProvider)
        : [];
    final int codigoActual = weatherProvider.tiempoActual!.current.weatherCode;
    final bool nevandoAhora = Utils.isNevando(codigoActual);
    final bool lloviendoAhora = Utils.isLloviendo(codigoActual);

    final proximas8Horas = weatherProvider.tiempoHoras!.weatherCode.take(8);
    final bool hayNieveProximas8h = proximas8Horas.any(
      (code) => Utils.isNevando(code),
    );
    final bool hayLluviaProximas8h = proximas8Horas.any(
      (code) => Utils.isLloviendo(code),
    );

    Widget _infoCard({required String titulo, required Widget valor}) {
      return Container(
        padding: EdgeInsets.all(screenWidth * 0.03),
        width: screenWidth * 0.9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          color: Colors.grey.withOpacity(0.5),
        ),
        child: Column(
          children: [
            Text(
              titulo,
              style: TextStyle(
                fontSize: screenWidth * 0.05,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            valor,
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: Utils.recibirFondoApp(
            weatherProvider.isDeDia,
            weatherProvider.tiempoActual!.current.weatherCode,
          ),
          fit: BoxFit.cover,
        ),
      ),
      // bottom: false permite que las tarjetas pasen por detrás de la píldora flotante al hacer scroll
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          key: _refreshKeyInicio,
          onRefresh: () async {
            try {
              await weatherProvider.actualizarDatos(
                configProvider.idiomaActual,
                configProvider.isUbiActive!,
                configProvider.defaultUbiLatitude,
                configProvider.defaultUbiLongitude,
              );
            } on TimeoutException {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    Utils.stringErrorTimeout(configProvider.idiomaActual),
                  ),
                ),
              );
            } catch (e) {
              if (context.mounted && e is HttpException) {
                context.go(
                  '/error',
                  extra: Utils.stringErrorServerDown(
                    configProvider.idiomaActual,
                  ),
                );
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      Utils.stringErrorApp(configProvider.idiomaActual),
                    ),
                  ),
                );
              }
            }
          },
          child: SingleChildScrollView(
            // Dejamos espacio al final del scroll para que la última tarjeta no quede tapada por la píldora
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            physics: AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => context.push('/settings'),
                      icon: Icon(Icons.settings, color: Colors.blueGrey),
                    ),
                    Image.asset(
                      'assets/images/LogoApp.png',
                      width: 80,
                      height: 80,
                    ),
                    IconButton(
                      onPressed: () => context.push('/search'),
                      icon: Icon(Icons.search, color: Colors.blueGrey),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.045,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: weatherProvider.isDeDia
                          ? Colors.blue
                          : Colors.blueGrey[900],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize
                          .min, //Para que el contenedor con el color y el borderRadius se modifiquen según el tamaño del Row
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (weatherProvider.isUbicacionUser!)
                          Icon(
                            LucideIcons.navigation,
                            color: Colors.white,
                            size: screenWidth * 0.04,
                          ),
                        Flexible(
                          child: Text(
                            weatherProvider.localizacion!,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: screenWidth * 0.045,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Utils.devolverCardAvisos(
                  screenWidth,
                  weatherProvider,
                  configProvider.idiomaActual,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  '${Utils.stringUpdatedAt(configProvider.idiomaActual)} ${Utils.formatearHora(weatherProvider.ahoraCiudad)}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.04,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${weatherProvider.tiempoActual!.current.temperature2M.round()}ºC',
                      style: TextStyle(
                        fontSize: screenWidth * 0.18,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.03),
                    Icon(
                      Utils.obtenerSimbolo(
                        weatherProvider.tiempoActual!.current.weatherCode,
                        false,
                        weatherProvider.isDeDia,
                      ),
                      size: screenWidth * 0.13,
                      color: Colors.white,
                    ),
                  ],
                ),
                Text(
                  Utils.obtenerTiempoText(
                    weatherProvider.tiempoActual!.current.weatherCode,
                    configProvider.idiomaActual,
                  ).toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: screenWidth * 0.065,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  Utils.stringFeelsLike(configProvider.idiomaActual),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.045,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  '${weatherProvider.tiempoActual!.current.apparentTemperature.round()}ºC',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.05,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                // Primero priorizamos lo que está pasando ahora mismo; si no, miramos las próximas 8 horas
                if (nevandoAhora)
                  Utils.devolverPrevisionGraficaNieve(
                    screenWidth,
                    weatherProvider,
                    configProvider.idiomaActual,
                  )
                else if (lloviendoAhora)
                  Utils.devolverPrevisionGraficaLluvia(
                    screenWidth,
                    weatherProvider,
                    configProvider.idiomaActual,
                  )
                else if (hayNieveProximas8h && hayLluviaProximas8h)
                  Utils.devolverPrevisionMezclaNieveYLluvia(
                    screenWidth,
                    configProvider.idiomaActual,
                  )
                else if (hayNieveProximas8h)
                  Utils.devolverPrevisionGraficaNieve(
                    screenWidth,
                    weatherProvider,
                    configProvider.idiomaActual,
                  )
                else if (hayLluviaProximas8h)
                  Utils.devolverPrevisionGraficaLluvia(
                    screenWidth,
                    weatherProvider,
                    configProvider.idiomaActual,
                  ),
                SizedBox(height: screenHeight * 0.03),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.07),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.03),
                        width: screenWidth * 0.4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          color: Colors.orange.withOpacity(0.6),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'MAX☀️',
                              style: TextStyle(
                                fontSize: screenWidth * 0.05,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            Text(
                              '${weatherProvider.tiempoDias!.temperature2MMax[0].round()}ºC',
                              style: TextStyle(
                                fontSize: screenWidth * 0.05,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.03),
                        width: screenWidth * 0.4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          color: Colors.blue.withOpacity(0.6),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'MIN❄️',
                              style: TextStyle(
                                fontSize: screenWidth * 0.05,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            Text(
                              '${weatherProvider.tiempoDias!.temperature2MMin[0].round()}ºC',
                              style: TextStyle(
                                fontSize: screenWidth * 0.05,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                SunriseSunsetWidget(
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                ),
                SizedBox(height: screenHeight * 0.02),

                puntosUVA.isNotEmpty
                    ? UV_home_widget(
                        screenWidth: screenWidth,
                        puntosUVA: puntosUVA as List<FlSpot>,
                      )
                    : const SizedBox.shrink(),

                SizedBox(height: screenHeight * 0.02),
                FaseLunarWidget(
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  faseLunarAPintar: weatherProvider.faseLunar,
                  faseOrbitaAPintar: weatherProvider.faseOrbitaLunar,
                ),
                SizedBox(height: screenHeight * 0.01),
                MoonRiseMoonSetWidget(
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  indexDay: 0,
                ),
                SizedBox(height: screenHeight * 0.02),
                _infoCard(
                  titulo: Utils.stringWind(configProvider.idiomaActual),
                  valor: Text(
                    '${weatherProvider.tiempoActual!.current.windSpeed10M.round()}km/h',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                _infoCard(
                  titulo: Utils.stringMaxGust(configProvider.idiomaActual),
                  valor: Text(
                    weatherProvider.tiempoActual!.current.windGusts10M != null
                        ? '${weatherProvider.tiempoActual!.current.windGusts10M.round()} km/h'
                        : 'Sin ráfagas',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                _infoCard(
                  titulo: Utils.stringWindOrientation(
                    configProvider.idiomaActual,
                  ),
                  valor: Text(
                    '${weatherProvider.tiempoActual!.current.windDirection10M}º',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                _infoCard(
                  titulo: Utils.stringNubosity(configProvider.idiomaActual),
                  valor: Text(
                    '${weatherProvider.tiempoActual!.current.cloudCover}%',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                _infoCard(
                  titulo: Utils.stringHumidity(configProvider.idiomaActual),
                  valor: Text(
                    '${weatherProvider.tiempoActual!.current.relativeHumidity2M}%',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                _infoCard(
                  titulo: Utils.stringVisibility(configProvider.idiomaActual),
                  valor: Text(
                    weatherProvider.tiempoActual!.current.visibility != null
                        ? '${(weatherProvider.tiempoActual!.current.visibility) / 1000}kms'
                        : 'No disponible',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                _infoCard(
                  titulo: Utils.stringPressure(configProvider.idiomaActual),
                  valor: Text(
                    '${weatherProvider.tiempoActual!.current.pressureMsl}hPa',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTiempoPorHoras(
    BuildContext context,
    WeatherProvider weatherProvider,
    double screenWidth,
    ConfigProvider configProvider,
    NavigationProvider navigationProvider,
  ) {
    final screenHeight = MediaQuery.of(context).size.height;
    // bottom: false permite que la lista horaria se deslice por detrás de la píldora flotante
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: configProvider.isDarkTheme
                  ? Colors.blueGrey[900]
                  : Colors.blue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => context.push('/settings'),
                      icon: Icon(Icons.settings, color: Colors.white),
                    ),
                    Image.asset(
                      'assets/images/LogoApp.png',
                      width: 80,
                      height: 80,
                    ),
                    IconButton(
                      onPressed: () => context.push('/search'),
                      icon: Icon(Icons.search, color: Colors.white),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (weatherProvider.isUbicacionUser!)
                        Icon(LucideIcons.navigation, color: Colors.white),
                      Flexible(
                        child: Text(
                          weatherProvider.localizacion!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenWidth * 0.045,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              key: _refreshKeyHoras,
              onRefresh: () async {
                try {
                  await weatherProvider.actualizarDatos(
                    configProvider.idiomaActual,
                    configProvider.isUbiActive!,
                    configProvider.defaultUbiLatitude,
                    configProvider.defaultUbiLongitude,
                  );
                } on TimeoutException {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        Utils.stringErrorTimeout(configProvider.idiomaActual),
                      ),
                    ),
                  );
                } catch (e) {
                  if (context.mounted && e is HttpException) {
                    context.go(
                      '/error',
                      extra: Utils.stringErrorServerDown(
                        configProvider.idiomaActual,
                      ),
                    );
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          Utils.stringErrorApp(configProvider.idiomaActual),
                        ),
                      ),
                    );
                  }
                }
              },
              child: ListView.builder(
                // Margen inferior dentro de la lista para poder hacer scroll hasta ver la última hora por encima de la píldora
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 16,
                ),
                itemCount: weatherProvider.tiempoHoras!.time.length,
                itemBuilder: (context, i) {
                  bool isAbierto = false;
                  final hora = weatherProvider.tiempoHoras!.time[i];
                  final fecha = DateTime.parse(hora);
                  final temperatura =
                      weatherProvider.tiempoHoras!.temperature2M[i];
                  final weatherCode =
                      weatherProvider.tiempoHoras!.weatherCode[i];
                  bool isHoraDeDia =
                      fecha.hour > weatherProvider.sunrise.hour &&
                      fecha.hour < weatherProvider.sunset.hour;
                  final probLluvia =
                      weatherProvider.tiempoHoras!.precipitationProbability[i];

                  return Column(
                    children: [
                      SizedBox(height: screenHeight * 0.01),
                      if (i == 0 && hora.substring(11, 16) != '00:00')
                        _fechaCompletaCard(fecha: fecha),
                      SizedBox(height: screenHeight * 0.01),
                      if (hora.substring(11, 16) == '00:00')
                        _fechaCompletaCard(fecha: fecha),
                      SizedBox(height: screenHeight * 0.015),

                      // Estado local por ítem
                      StatefulBuilder(
                        builder: (context, setStateItem) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 👇 TU TARJETA ORIGINAL (Al pulsarla, se despliega)
                              GestureDetector(
                                onTap: () {
                                  if (i != 0) {
                                    setStateItem(() {
                                      isAbierto = !isAbierto;
                                    });
                                  } else {
                                    navigationProvider.cambiarIndice(0);
                                  }
                                },
                                child: _cardTiempoHoras(
                                  hora: hora,
                                  weatherCode: weatherCode,
                                  isHoraDeDia: isHoraDeDia,
                                  temperatura: temperatura,
                                  probLluvia: probLluvia,
                                  i: i,
                                ),
                              ),

                              // 👇 EL DESPLEGABLE ANIMADO (Cero márgenes raros, 100% real)
                              AnimatedSize(
                                curve: Curves
                                    .fastOutSlowIn, // 👈 Arranca rápido para dar sensación de fluidez y frena suave
                                duration: const Duration(milliseconds: 450),

                                child: isAbierto
                                    ? WeatherHourDetail(indexTiempoHoras: i)
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPantallaPorDias(
    BuildContext context,
    WeatherProvider weatherProvider,
    NavigationProvider navigationProvider,
    double screenWidth,
    ConfigProvider configProvider,
  ) {
    // bottom: false permite que el contenido diario pase por detrás de la píldora flotante
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        key: _refreshKeyDias,
        onRefresh: () async {
          try {
            await weatherProvider.actualizarDatos(
              configProvider.idiomaActual,
              configProvider.isUbiActive!,
              configProvider.defaultUbiLatitude,
              configProvider.defaultUbiLongitude,
            );
          } on TimeoutException {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  Utils.stringErrorTimeout(configProvider.idiomaActual),
                ),
              ),
            );
          } catch (e) {
            if (context.mounted && e is HttpException) {
              context.go(
                '/error',
                extra: Utils.stringErrorServerDown(configProvider.idiomaActual),
              );
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    Utils.stringErrorApp(configProvider.idiomaActual),
                  ),
                ),
              );
            }
          }
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () => context.push('/settings'),
                        icon: Icon(Icons.settings, color: Colors.blueGrey),
                      ),
                      Image.asset(
                        'assets/images/LogoApp.png',
                        width: 80,
                        height: 80,
                      ),
                      IconButton(
                        onPressed: () => context.push('/search'),
                        icon: Icon(Icons.search, color: Colors.blueGrey),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (weatherProvider.isUbicacionUser!)
                          Icon(LucideIcons.navigation),
                        Flexible(
                          child: Text(
                            weatherProvider.localizacion!,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: screenWidth * 0.045),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  // Altura adaptable con límites para que no se desborde en pantallas pequeñas ni sea enorme en grandes
                  SizedBox(
                    height: (screenWidth * 0.35).clamp(136.0, 165.0),
                    child: ListView.separated(
                      // Margen lateral para que la primera y última tarjeta no toquen el borde
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 10),
                      scrollDirection: Axis.horizontal,
                      itemCount: weatherProvider.tiempoDias!.time.length,
                      itemBuilder: (context, index) {
                        DateTime fecha =
                            weatherProvider.tiempoDias!.time[index];
                        double tempMax =
                            weatherProvider.tiempoDias!.temperature2MMax[index];
                        double tempMin =
                            weatherProvider.tiempoDias!.temperature2MMin[index];
                        IconData icono =
                            weatherProvider.tiempoDias!.iconosGenerales[index];
                        // Ancho fijo proporcional al dispositivo (mínimo 120, máximo 155) para evitar tarjetas estrechas o desiguales
                        final cardWidth = (screenWidth * 0.32).clamp(
                          120.0,
                          155.0,
                        );
                        return GestureDetector(
                          onTap: () {
                            navigationProvider.cambiarIndiceTiempoDias(index);
                          },
                          child: Container(
                            width: cardWidth,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color:
                                  navigationProvider.indiceTiempoDiasActual ==
                                      index
                                  ? configProvider.isDarkTheme
                                        ? Colors.blue[400]
                                        : Colors.blue[100]
                                  : configProvider.isDarkTheme
                                  ? Colors.grey[800]
                                  : Colors.grey[100],
                            ),
                            child: Column(
                              // Reparte verticalmente día, fecha y bloque de temperaturas/icono
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // FittedBox escala el texto hacia abajo si la fuente del sistema es grande
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    Utils.obtenerDiaSemana(
                                      fecha.weekday,
                                      configProvider.idiomaActual,
                                    ).toUpperCase().substring(0, 3),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          (navigationProvider
                                                      .indiceTiempoDiasActual !=
                                                  index &&
                                              configProvider.isDarkTheme)
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${fecha.day} ${Utils.stringOf(configProvider.idiomaActual)} ${Utils.obtenerMes(fecha.month, configProvider.idiomaActual)}',
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color:
                                          (navigationProvider
                                                      .indiceTiempoDiasActual !=
                                                  index &&
                                              configProvider.isDarkTheme)
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                                // Con width definido en el Container, spaceBetween separa bien temperaturas e icono
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${tempMax.round()}ºC',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color:
                                                (navigationProvider
                                                            .indiceTiempoDiasActual !=
                                                        index &&
                                                    configProvider.isDarkTheme)
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                        Text(
                                          '${tempMin.round()}ºC',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color:
                                                (navigationProvider
                                                            .indiceTiempoDiasActual !=
                                                        index &&
                                                    configProvider.isDarkTheme)
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Icon(
                                      icono,
                                      size: 28,
                                      color:
                                          (navigationProvider
                                                      .indiceTiempoDiasActual !=
                                                  index &&
                                              configProvider.isDarkTheme)
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Divider(thickness: 2),
                  _tiempoDiaIndividualCards(),
                  // Espacio inferior para que las últimas tarjetas diarias se puedan ver por encima de la píldora
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _cardTiempoHoras extends StatelessWidget {
  const _cardTiempoHoras({
    super.key,
    required this.hora,
    required this.weatherCode,
    required this.isHoraDeDia,
    required this.temperatura,
    required this.probLluvia,
    required this.i,
  });

  final String hora;
  final int weatherCode;
  final bool isHoraDeDia;
  final double temperatura;
  final int probLluvia;
  final int i;

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    final configProvider = Provider.of<ConfigProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
      child: Container(
        padding: EdgeInsets.all(screenWidth * 0.04),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: configProvider.isDarkTheme
              ? Colors.grey[700]
              : Colors.grey[200],
        ),
        child: Row(
          children: [
            Text(
              i == 0
                  ? Utils.formatearHora(
                      DateTime.parse(
                        weatherProvider.tiempoActual!.current.time,
                      ),
                    )
                  : hora.substring(11, 16),
              style: TextStyle(fontSize: screenWidth * 0.04),
            ),
            SizedBox(width: screenWidth * 0.02),
            Expanded(
              child: Row(
                children: [
                  Utils.obtenerSimbolo(
                    i == 0
                        ? weatherProvider.tiempoActual!.current.weatherCode
                        : weatherCode,
                    true,
                    isHoraDeDia,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    '${i == 0 ? weatherProvider.tiempoActual!.current.temperature2M.round() : temperatura.round()}ºC',
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Expanded(
                    child: Text(
                      Utils.obtenerTiempoText(
                        i == 0
                            ? weatherProvider.tiempoActual!.current.weatherCode
                            : weatherCode,
                        configProvider.idiomaActual,
                      ),
                      style: TextStyle(
                        fontSize: screenWidth * 0.035,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    "💧${probLluvia}%",
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UV_home_widget extends StatelessWidget {
  const UV_home_widget({
    super.key,
    required this.screenWidth,
    required this.puntosUVA,
  });

  final double screenWidth;
  final List<FlSpot> puntosUVA;

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            //El bloque superior con el índice UV actual
            Container(
              padding: EdgeInsets.all(screenWidth * 0.04),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                color: Utils.obtenerColorUV(
                  weatherProvider.tiempoActual!.current.uvIndex!.round(),
                ).withOpacity(0.85),
              ),
              child: Column(
                children: [
                  Text(
                    Utils.stringUVRays(configProvider.idiomaActual),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: screenWidth * 0.045,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    weatherProvider.tiempoActual!.current.uvIndex!
                        .round()
                        .toString(),
                    style: TextStyle(
                      fontSize: screenWidth * 0.07,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Utils.stringUvLevel(
                      weatherProvider.tiempoActual!.current.uvIndex!.round(),
                      configProvider.idiomaActual,
                    ),
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            //Gráfica de barras UV
            Padding(
              padding: const EdgeInsets.only(
                top: 20.0,
                bottom: 10.0,
                left: 10.0,
                right: 20.0,
              ),
              child: SizedBox(
                height: 200,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: puntosUVA.length * 50.0,
                    child: BarChart(
                      BarChartData(
                        minY: 0,
                        maxY: 15,
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (group) => Colors.black87,
                            tooltipMargin: 10,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final index = group.x;
                              final uv = rod.toY;

                              if (index < 0 || index >= puntosUVA.length)
                                return null;

                              final horaReal = index == 0
                                  ? weatherProvider.tiempoActual!.current.time
                                        .substring(11, 13)
                                  : weatherProvider.tiempoHoras!.time[index]
                                        .substring(11, 13);

                              return BarTooltipItem(
                                '${Utils.stringHour(configProvider.idiomaActual)}: $horaReal:00\n',
                                const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        '${Utils.stringUVRaysScreen(configProvider.idiomaActual)}: $uv',
                                    style: TextStyle(
                                      color: Utils.obtenerColorUV(uv.toInt()),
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
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 3,
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 35,
                              interval: 2,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= puntosUVA.length)
                                  return const SizedBox.shrink();

                                final horaReal = index == 0
                                    ? Utils.formatearHora(
                                        DateTime.parse(
                                          weatherProvider
                                              .tiempoActual!
                                              .current
                                              .time,
                                        ),
                                      )
                                    : weatherProvider.tiempoHoras!.time[index]
                                              .substring(11, 13) +
                                          ":00";

                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    '$horaReal',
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
                        barGroups: puntosUVA.map((punto) {
                          return BarChartGroupData(
                            x: punto.x.toInt(),
                            barRods: [
                              BarChartRodData(
                                toY: punto.y,
                                color: Utils.obtenerColorUV(punto.y.toInt()),
                                width: 14,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(4),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _fechaCompletaCard extends StatelessWidget {
  const _fechaCompletaCard({super.key, required this.fecha});

  final DateTime fecha;

  @override
  Widget build(BuildContext context) {
    final configProvider = Provider.of<ConfigProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.025),
      decoration: BoxDecoration(
        color: configProvider.isDarkTheme ? Colors.grey[800] : Colors.black,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Text(
        '${Utils.obtenerDiaSemana(fecha.weekday, configProvider.idiomaActual)} - ${fecha.day} ${Utils.stringOf(configProvider.idiomaActual)} ${Utils.obtenerMes(fecha.month, configProvider.idiomaActual)} ${Utils.stringOf(configProvider.idiomaActual)} ${fecha.year}',
        style: TextStyle(color: Colors.white, fontSize: screenWidth * 0.038),
      ),
    );
  }
}

class _tiempoDiaIndividualCards extends StatelessWidget {
  const _tiempoDiaIndividualCards({super.key});

  @override
  Widget build(BuildContext context) {
    final navigationProvider = Provider.of<NavigationProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    int indiceActual = navigationProvider.indiceTiempoDiasActual;
    DateTime sunrise = DateTime.parse(
      weatherProvider.tiempoDias!.sunrise[indiceActual],
    );
    DateTime sunset = DateTime.parse(
      weatherProvider.tiempoDias!.sunset[indiceActual],
    );
    IconData iconoActual =
        weatherProvider.tiempoDias!.iconosGenerales[indiceActual];
    String tempMax = weatherProvider.tiempoDias!.temperature2MMax[indiceActual]
        .round()
        .toString();
    String tempMin = weatherProvider.tiempoDias!.temperature2MMin[indiceActual]
        .round()
        .toString();
    String vientoMax = weatherProvider.tiempoDias!.windSpeed10MMax[indiceActual]
        .round()
        .toString();
    String rachasMax = weatherProvider.tiempoDias!.windGusts10MMax[indiceActual]
        .round()
        .toString();
    int weatherCodeActual =
        weatherProvider.tiempoDias!.weatherCode[indiceActual];
    String desc = Utils.obtenerTiempoText(
      weatherCodeActual,
      configProvider.idiomaActual,
    );
    DateTime fecha = weatherProvider.tiempoDias!.time[indiceActual];
    double mmLluvia =
        weatherProvider.tiempoDias!.precipitationSum[indiceActual];
    double cmSnow = weatherProvider.tiempoDias!.snowfallSum[indiceActual];
    double faseLunarDelDia = Utils.calcularFaseLunarByFecha(
      fecha.add(Duration(hours: 12)),
    );
    double faseOrbitaLunarDelDia = Utils.obtenerPosicionOrbitaLunarByFecha(
      fecha.add(Duration(hours: 12)),
    );
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            '${Utils.obtenerDiaSemana(fecha.weekday, configProvider.idiomaActual)} - ${fecha.day} ${Utils.stringOf(configProvider.idiomaActual)} ${Utils.obtenerMes(fecha.month, configProvider.idiomaActual)} ${fecha.year}',
            style: TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconoActual, size: 70),
              Text(' $tempMaxºC/$tempMinºC', style: TextStyle(fontSize: 30)),
            ],
          ),
          SizedBox(height: 10),
          Text(desc, style: TextStyle(fontSize: 20)),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                    color: Colors.grey.withOpacity(0.8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        Utils.stringSunrise(configProvider.idiomaActual),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        Utils.formatearHora(sunrise),
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                    color: Colors.grey.withOpacity(0.8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        Utils.stringSunset(configProvider.idiomaActual),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        Utils.formatearHora(sunset),
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          _infoCard(
            color: Colors.blue[600]!.withOpacity(0.6),
            titulo: Utils.isNevando(weatherCodeActual)
                ? Utils.stringAmountOfSnow(configProvider.idiomaActual)
                : Utils.stringAmountOfRain(configProvider.idiomaActual),
            valor: Utils.isNevando(weatherCodeActual)
                ? "$cmSnow cm"
                : "$mmLluvia l/m²",
          ),
          SizedBox(height: 10),
          _infoCard(
            color: Colors.teal.shade300.withOpacity(0.8),
            titulo: Utils.stringMaxWindSpeed(configProvider.idiomaActual),
            valor: "$vientoMax km/h",
          ),
          SizedBox(height: 10),
          _infoCard(
            color: Colors.orange.shade300.withOpacity(0.8),
            titulo: Utils.stringMaxGust(configProvider.idiomaActual),
            valor: "$rachasMax km/h",
          ),
          SizedBox(height: 10),
          FaseLunarWidget(
            screenWidth: screenWidth,
            screenHeight: screenHeight,
            faseLunarAPintar: faseLunarDelDia,
            faseOrbitaAPintar: faseOrbitaLunarDelDia,
          ),
          SizedBox(height: 10),
          MoonRiseMoonSetWidget(
            screenWidth: screenWidth,
            screenHeight: screenHeight,
            indexDay: indiceActual,
          ),
        ],
      ),
    );
  }
}

Widget _infoCard({
  required Color color,
  required String titulo,
  required String valor,
}) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      color: color,
    ),
    child: Column(
      children: [
        Text(
          titulo,
          style: TextStyle(fontSize: 18),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 4),
        Text(
          valor,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}
