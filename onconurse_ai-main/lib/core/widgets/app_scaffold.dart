import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.floatingActionButton,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 0),
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(gradient: AppGradients.backdrop(context)),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: Text(title), actions: actions),
          floatingActionButton: floatingActionButton,
          body: SafeArea(
            top: false,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}
