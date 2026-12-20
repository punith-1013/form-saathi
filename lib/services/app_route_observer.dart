import 'package:material_ui/material_ui.dart';

/// Shared observer used by screens that need to refresh after returning from
/// another route, such as the customer slot list after staff publishes slots.
final RouteObserver<ModalRoute<dynamic>> appRouteObserver =
    RouteObserver<ModalRoute<dynamic>>();
