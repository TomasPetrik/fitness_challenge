import 'package:flutter/material.dart';

/// Tells the pages below when a page, a dialog, or a sheet over them closes.
final RouteObserver<ModalRoute<Object?>> rootRouteObserver =
    RouteObserver<ModalRoute<Object?>>();

/// The page of [context] and the pages it is nested in, from the closest one.
/// A tab is a page inside the page with all tabs.
List<ModalRoute<Object?>> enclosingRoutes(BuildContext context) {
  final routes = <ModalRoute<Object?>>[];
  BuildContext? inner = context;
  while (inner != null) {
    final ModalRoute<Object?>? route = ModalRoute.of(inner);
    if (route == null) {
      break;
    }
    routes.add(route);
    inner = route.navigator?.context;
  }
  return routes;
}
