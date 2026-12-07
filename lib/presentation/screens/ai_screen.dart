import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:manule_weather/models/chat_message.dart';
import 'package:manule_weather/providers/config_provider.dart';
import 'package:manule_weather/providers/weather_provider.dart';
import 'package:manule_weather/services/ai_chat_service.dart';
import 'package:manule_weather/utils/Utils.dart';
import 'package:provider/provider.dart';

class AIScreen extends StatefulWidget {
  const AIScreen({super.key});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatService _chatService = ChatService();
  bool _isLoading = false;

  String? _ultimoIdioma;
  String _sugerenciaAleatoria = '';

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _enviarMensaje([String? textoSugerido]) async {
    final texto = (textoSugerido ?? _controller.text).trim();
    if (texto.isEmpty || _isLoading) return;

    final configProvider = Provider.of<ConfigProvider>(context, listen: false);
    final weatherProvider = Provider.of<WeatherProvider>(
      context,
      listen: false,
    );

    // Historial previo antes de añadir el mensaje actual
    final historialPrevio = List<ChatMessage>.from(configProvider.historialIA);

    setState(() {
      configProvider.historialIA.add(ChatMessage(role: 'user', text: texto));
      _isLoading = true;
    });
    if (textoSugerido == null) {
      _controller.clear();
    }
    _scrollToBottom();

    // Coordenadas actuales del usuario si tiene la ubicación disponible
    final double? lat =
        weatherProvider.geolocalizacion?.latitude ??
        (configProvider.isUbiActive == true &&
                weatherProvider.latitudActual != 0
            ? weatherProvider.latitudActual
            : null);
    final double? lon =
        weatherProvider.geolocalizacion?.longitude ??
        (configProvider.isUbiActive == true &&
                weatherProvider.longitudActual != 0
            ? weatherProvider.longitudActual
            : null);

    try {
      final respuesta = await _chatService.enviarMensaje(
        message: texto,
        history: historialPrevio,
        lat: lat,
        lon: lon,
      );

      if (!mounted) return;
      setState(() {
        configProvider.historialIA.add(
          ChatMessage(role: 'model', text: respuesta),
        );
      });
      _scrollToBottom();
    } on RateLimitException {
      _mostrarError(
        'Límite de consultas alcanzado. Inténtalo de nuevo en unos momentos.',
      );
    } on TimeoutException {
      _mostrarError(Utils.stringErrorTimeout(configProvider.idiomaActual));
    } on HttpException {
      _mostrarError(Utils.stringErrorAIServerDown(configProvider.idiomaActual));
    } catch (_) {
      _mostrarError(Utils.stringErrorApp(configProvider.idiomaActual));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final configProvider = Provider.of<ConfigProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final isDark = configProvider.isDarkTheme;
    final mensajes = configProvider.historialIA;

    if (_ultimoIdioma != configProvider.idiomaActual) {
      _ultimoIdioma = configProvider.idiomaActual;
      _sugerenciaAleatoria = Utils.stringAISuggestion3(
        configProvider.idiomaActual,
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.sparkles,
              size: 20,
              color: isDark ? Colors.blue[300] : Colors.blue,
            ),
            const SizedBox(width: 8),
            Text(Utils.stringAIScreenAppBar(configProvider.idiomaActual)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red.shade700,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'BETA',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (mensajes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _isLoading
                  ? null
                  : () {
                      setState(() {
                        configProvider.historialIA.clear();
                      });
                    },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: mensajes.isEmpty
                ? _buildEmptyState(isDark, configProvider, weatherProvider)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    itemCount: mensajes.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isLoading && index == mensajes.length) {
                        return _buildTypingBubble(isDark, configProvider);
                      }
                      final msg = mensajes[index];
                      return _buildMessageBubble(msg, isDark);
                    },
                  ),
          ),
          Text(Utils.stringAdvisoryAICanMakeErrors(configProvider.idiomaActual)),
          const SizedBox(height: 10),
          _buildInputBar(isDark, configProvider),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    bool isDark,
    ConfigProvider configProvider,
    WeatherProvider weatherProvider,
  ) {
    final sugerencias = [
      Utils.stringAISuggestion1(
        configProvider.idiomaActual,
        weatherProvider.localizacion ?? '',
      ),
      Utils.stringAISuggestion2(configProvider.idiomaActual),
      _sugerenciaAleatoria,
    ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              Utils.stringMiddleTittleAIScreen(configProvider.idiomaActual),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: sugerencias.map((texto) {
                return ActionChip(
                  label: Text(texto),
                  onPressed: () => _enviarMensaje(texto),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isDark) {
    final isUser = msg.role == 'user';
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.78;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        decoration: BoxDecoration(
          color: isUser
              ? (isDark ? Colors.blue[700] : Colors.blue)
              : (isDark ? Colors.grey[800] : Colors.grey[200]),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
        ),
        child: isUser
            ? SelectableText(
                msg.text,
                style: const TextStyle(fontSize: 15, color: Colors.white),
              )
            : MarkdownBody(
                data: msg.text,
                selectable: true,
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                    .copyWith(
                      p: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      strong: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      listBullet: TextStyle(
                        fontSize: 15,
                        color: isDark ? Colors.blue[300] : Colors.blue,
                      ),
                    ),
              ),
      ),
    );
  }

  Widget _buildTypingBubble(bool isDark, ConfigProvider configProvider) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.grey[200],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                Utils.stringAIThinking(configProvider.idiomaActual),
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar(bool isDark, ConfigProvider configProvider) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.send,
                maxLines: 3,
                minLines: 1,
                onSubmitted: (_) => _enviarMensaje(),
                decoration: InputDecoration(
                  hintText: Utils.stringHintTextAIScreen(
                    configProvider.idiomaActual,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: _isLoading
                  ? Colors.grey
                  : (isDark ? Colors.blue[700] : Colors.blue),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: _isLoading ? null : () => _enviarMensaje(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}