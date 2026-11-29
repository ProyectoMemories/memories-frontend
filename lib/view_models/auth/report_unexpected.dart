import 'package:flutter/foundation.dart';

/// Reporta un fallo que no viene de la API (un error de programación), para
/// no esconderlo detrás del mensaje genérico de la pantalla.
void reportUnexpected(Object error, StackTrace stackTrace, String when) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'memories',
      context: ErrorDescription(when),
    ),
  );
}
