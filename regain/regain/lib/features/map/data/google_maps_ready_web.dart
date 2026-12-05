// This file is loaded only by the browser branch.
// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:html' as html;
import 'dart:js_util' as js;
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';

// Public map shared by the venue at citystars-heliopolis.com.eg/en/maps.
const _publicMap =
    'https://www.google.com/maps/embed?pb=!1m14!1m8!1m3!1d13810.85826694223!2d31.3463004!3d30.0737152!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x0%3A0xc1744516bae86a18!2sCity+Stars!5e0!3m2!1str!2str!4v1479197483397';
const _previewType = 'regain-citystars-google-map';
bool _previewRegistered = false;

Widget? publicGoogleMapPreview() {
  if (!_previewRegistered) {
    ui_web.platformViewRegistry.registerViewFactory(
      _previewType,
      (_) => html.IFrameElement()
        ..src = _publicMap
        ..title = 'Citystars, Cairo — Google Maps'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = '0',
    );
    _previewRegistered = true;
  }
  return const HtmlElementView(viewType: _previewType);
}

const _key = String.fromEnvironment('GOOGLE_MAPS_WEB_API_KEY');
Future<bool>? _initialization;

bool get googleMapsConfigured => _key.isNotEmpty;

Future<bool> ensureGoogleMapsReady() async {
  if (!googleMapsConfigured) return false;
  final ready = await (_initialization ??= _load());
  if (!ready) _initialization = null;
  return ready;
}

Future<bool> _load() async {
  if (js.hasProperty(html.window, 'google')) {
    final google = js.getProperty<Object>(html.window, 'google');
    if (js.hasProperty(google, 'maps')) return true;
  }
  final result = Completer<bool>();
  js.setProperty(
    html.window,
    'regainGoogleMapsReady',
    js.allowInterop(() {
      if (!result.isCompleted) result.complete(true);
    }),
  );
  final script = html.ScriptElement()
    ..async = true
    ..src = Uri.https('maps.googleapis.com', '/maps/api/js', {
      'key': _key,
      'loading': 'async',
      'callback': 'regainGoogleMapsReady',
    }).toString();
  final errors = script.onError.listen((_) {
    if (!result.isCompleted) result.complete(false);
  });
  html.document.head!.append(script);
  try {
    final ready = await result.future.timeout(
      const Duration(seconds: 20),
      onTimeout: () => false,
    );
    if (!ready) script.remove();
    return ready;
  } finally {
    await errors.cancel();
  }
}
