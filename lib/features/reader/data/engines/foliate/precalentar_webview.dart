import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Arranca el motor de WebView de Android en segundo plano.
///
/// La primera vez que una app crea un WebView, Android carga el motor entero
/// (más de un segundo en un móvil normal). Si eso ocurre al abrir el primer
/// libro, la espera se nota; haciéndolo poco después de arrancar la app,
/// mientras el usuario mira la biblioteca, el primer libro abre tan rápido
/// como los siguientes.
Future<void> precalentarWebView() async {
  // Se deja pasar el arranque para no competir con el dibujo de la biblioteca.
  await Future<void>.delayed(const Duration(seconds: 2));
  final cargada = Completer<void>();
  final web = HeadlessInAppWebView(
    initialData: InAppWebViewInitialData(data: '<html></html>'),
    initialSettings: InAppWebViewSettings(blockNetworkLoads: true),
    onLoadStop: (_, _) {
      if (!cargada.isCompleted) cargada.complete();
    },
  );
  try {
    await web.run();
    await cargada.future.timeout(const Duration(seconds: 10));
  } catch (e) {
    // Solo es una optimización: si falla, el lector arrancará el motor.
    debugPrint('Lector: no se pudo precalentar el WebView ($e)');
  } finally {
    // El motor queda cargado en el proceso; la página vacía no hace falta.
    await web.dispose();
  }
}
