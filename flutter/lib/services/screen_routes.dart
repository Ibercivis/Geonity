import 'package:flutter/material.dart';

/// Page routes only: closing a filter sheet must not reset its parent screen.
final screenRouteObserver = RouteObserver<PageRoute<dynamic>>();
