import 'package:flutter/material.dart';

class AppPageLayout extends StatelessWidget {
  const AppPageLayout({
    required this.title,
    required this.child,
    this.showBack = false,
    this.trailingAction,
    this.floatingActionButton,
    super.key,
  });

  final String title;
  final Widget child;
  final bool showBack;
  final Widget? trailingAction;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
        final horizontal = isWide ? 64.0 : 20.0;
        final vertical = isWide ? 40.0 : 20.0;

        final content = Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontal,
                vertical: vertical,
              ),
              child: child,
            ),
          ),
        );

        return Scaffold(
          appBar: AppBar(
            leading: showBack ? const BackButton() : null,
            title: Text(title),
            actions: trailingAction == null ? null : [trailingAction!],
          ),
          floatingActionButton: floatingActionButton,
          body: content,
        );
      },
    );
  }
}
