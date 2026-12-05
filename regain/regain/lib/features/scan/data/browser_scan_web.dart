// Loaded only by the browser branch of browser_scan.dart.
// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:html' as html;
import 'dart:js_util' as js;
import 'dart:typed_data';

Future<Object>? _model;

Future<void> _loadScript(String url) async {
  final script = html.ScriptElement()..src = url;
  final loaded = Completer<void>();
  final ready = script.onLoad.listen((_) => loaded.complete());
  final failed = script.onError.listen(
    (_) => loaded.completeError(StateError('Could not load the image model')),
  );
  html.document.head!.append(script);
  try {
    await loaded.future.timeout(const Duration(seconds: 20));
  } catch (_) {
    script.remove();
    rethrow;
  } finally {
    await ready.cancel();
    await failed.cancel();
  }
}

Future<Object> _loadModel() async {
  if (!js.hasProperty(html.window, 'tf')) {
    await _loadScript(
      'https://cdn.jsdelivr.net/npm/@tensorflow/tfjs@4.22.0/dist/tf.min.js',
    );
  }
  if (!js.hasProperty(html.window, 'mobilenet')) {
    await _loadScript(
      'https://cdn.jsdelivr.net/npm/@tensorflow-models/mobilenet@2.1.1/dist/mobilenet.min.js',
    );
  }
  final tf = js.getProperty<Object>(html.window, 'tf');
  await js.promiseToFuture<Object>(
    js.callMethod<Object>(tf, 'setBackend', ['cpu']),
  );
  final library = js.getProperty<Object>(html.window, 'mobilenet');
  return js.promiseToFuture<Object>(
    js.callMethod<Object>(library, 'load', [
      js.jsify({'version': 2, 'alpha': .5}),
    ]),
  );
}

Future<({String label, double confidence})?> classifyBrowserPhoto(
  Uint8List bytes,
) async {
  late Object model;
  try {
    model =
        await (_model ??= _loadModel()).timeout(const Duration(seconds: 45));
  } catch (_) {
    _model = null;
    rethrow;
  }

  final url = html.Url.createObjectUrlFromBlob(html.Blob([bytes]));
  final image = html.ImageElement();
  try {
    final loaded = image.onLoad.first.timeout(const Duration(seconds: 10));
    image.src = url;
    await loaded;
    final predictions = await js
        .promiseToFuture<Object>(
          js.callMethod<Object>(model, 'classify', [image, 5]),
        )
        .timeout(const Duration(seconds: 25));

    final scores = <String, double>{};
    for (final row
        in (js.dartify(predictions) as List<dynamic>).whereType<Map>()) {
      final label = row['className'];
      final score = row['probability'];
      if (label is! String || score is! num) continue;
      final group = _containerType(label.toLowerCase());
      if (group != null) {
        scores.update(group, (current) => current + score,
            ifAbsent: score.toDouble);
      }
    }
    if (scores.isEmpty) return null;
    final best = scores.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return best.value < .25 ? null : (label: best.key, confidence: best.value);
  } finally {
    html.Url.revokeObjectUrl(url);
  }
}

String? _containerType(String label) {
  if (label.contains('bottle')) return 'Bottle';
  if (label.contains('carton') || label.contains('cardboard')) return 'Carton';
  if (label.contains('tin can') ||
      label.contains('beer can') ||
      label.contains('soda can')) return 'Can';
  if (label.contains('jar')) return 'Jar';
  if (label.contains('wine glass')) return 'Glassware';
  return null;
}
