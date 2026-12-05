import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

Widget? publicGoogleMapPreview() => null;

bool get googleMapsConfigured =>
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) &&
    const bool.fromEnvironment('GOOGLE_MAPS_NATIVE_ENABLED');

Future<bool> ensureGoogleMapsReady() async => googleMapsConfigured;
