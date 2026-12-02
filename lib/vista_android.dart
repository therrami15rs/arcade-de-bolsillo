// Vista del juego para ANDROID con el navegador oficial de Flutter
// (webview_flutter). Se usa en lugar de flutter_inappwebview porque en
// Android ese paquete se quedaba en negro sin cargar el juego.
//
// Cómo funciona:
// 1. Se lee el HTML del juego desde los assets.
// 2. Se le inserta al inicio el script del puente (récords + vibración).
// 3. Se carga con loadHtmlString y una baseUrl dentro de los assets, para que
//    las fuentes (fonts/...) se encuentren.
// 4. El juego habla con Flutter por el canal JavaScript "ArcadePuente".

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import 'puente_progreso.dart';

const String _baseAssets = 'file:///android_asset/flutter_assets/assets/web/';

/// Inserta el script del puente justo después de <head>.
/// `</` se escapa como `<\/` para que ningún dato guardado pueda cerrar
/// la etiqueta <script> antes de tiempo.
String insertarPuente(String html, String script) {
  final seguro = script.replaceAll('</', r'<\/');
  final etiqueta = '<script>$seguro</script>';
  final i = html.indexOf('<head>');
  if (i < 0) return etiqueta + html;
  return html.substring(0, i + 6) + etiqueta + html.substring(i + 6);
}

class VistaAndroid extends StatefulWidget {
  const VistaAndroid({
    super.key,
    required this.script,
    required this.alGuardar,
    required this.alVibrar,
    required this.alCargar,
    required this.alError,
    required this.alCrear,
  });

  final String script;
  final void Function(Object? dato) alGuardar;
  final void Function(Object? ms) alVibrar;
  final VoidCallback alCargar;
  final void Function(String) alError;
  final void Function(WebViewController) alCrear;

  @override
  State<VistaAndroid> createState() => _VistaAndroidState();
}

class _VistaAndroidState extends State<VistaAndroid> {
  late final WebViewController _web;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF140C2A))
      ..addJavaScriptChannel('ArcadePuente', onMessageReceived: _mensaje)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => widget.alCargar(),
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? true) {
            widget.alError('Error al cargar: ${e.errorCode} ${e.description}');
          }
        },
        // Solo se permite la página local del juego.
        onNavigationRequest: (r) => r.url.startsWith('file:') || r.url.startsWith('about:') || r.url.startsWith('data:')
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
      ))
      ..setOnConsoleMessage((m) {
        if (m.level == JavaScriptLogLevel.error) widget.alError('JS: ${m.message}');
      });

    final plataforma = _web.platform;
    if (plataforma is AndroidWebViewController) {
      // Que la música y los efectos suenen sin tocar antes la pantalla.
      plataforma.setMediaPlaybackRequiresUserGesture(false);
    }
    widget.alCrear(_web);
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final html = await rootBundle.loadString('assets/web/index.html');
      await _web.loadHtmlString(insertarPuente(html, widget.script), baseUrl: _baseAssets);
    } catch (e) {
      widget.alError('No se pudo leer el juego: $e');
    }
  }

  // Mensajes del juego: {"h":"guardar"|"vibrar","d":...}
  void _mensaje(JavaScriptMessage m) {
    try {
      final datos = jsonDecode(m.message);
      if (datos is! Map) return;
      if (datos['h'] == PuenteProgreso.handlerGuardar) widget.alGuardar(datos['d']);
      if (datos['h'] == PuenteProgreso.handlerVibrar) widget.alVibrar(datos['d']);
    } catch (_) {
      // Mensaje mal formado: se ignora.
    }
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _web);
}
