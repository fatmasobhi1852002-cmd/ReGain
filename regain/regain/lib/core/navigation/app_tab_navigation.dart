import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/nav_provider.dart';
import '../routes/app_routes.dart';

void selectAppTab(
    BuildContext context, int index) {
  Navigator.of(context).popUntil(
    (route) =>
        route.settings.name ==
            AppRoutes.shell ||
        route.isFirst,
  );
  context
      .read<NavProvider>()
      .setIndex(index);
}

void openAppScanner(
    BuildContext context) {
  Navigator.of(context).popUntil(
    (route) =>
        route.settings.name ==
            AppRoutes.shell ||
        route.isFirst,
  );
  Navigator.of(context)
      .pushNamed(AppRoutes.scan);
}
