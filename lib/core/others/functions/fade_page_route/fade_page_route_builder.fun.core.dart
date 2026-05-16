import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noca/core/extensions/list.extension.core.dart';

/// Create Custom Page Animation `PageRoute` Builder
class FadePageRouteBuilder<T> extends PageRouteBuilder<T> {
  @override
  final RouteSettings settings;
  final WidgetBuilder builder;

  FadePageRouteBuilder({
    required this.builder,
    required this.settings,
    Bindings? binding,
    List<Bindings>? bindings,
  }) : super(
          settings: settings,
          pageBuilder: (BuildContext context, _, __) {
            /// Try to Initialize Single Binding
            if (binding != null) {
              binding.dependencies();
            }
            // Try to Initialize List of Bindings
            if (bindings.isNotEmpty) {
              for (Bindings element in bindings.validateNull) {
                element.dependencies();
              }
            }
            return builder(context);
          },
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (_, Animation<double> ani, __, Widget child) {
            return FadeTransition(
              opacity: ani.drive(Tween(begin: 0.0, end: 1.0).chain(
                CurveTween(curve: Curves.ease),
              )),
              child: child,
            );
          },
        );
}
