import 'package:flutter/material.dart';
import 'package:my_project/core/connectivity_controller.dart';
import 'package:my_project/core/widgets/connectivity_banner.dart';
import 'package:provider/provider.dart';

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
          body: Column(
            children: [
              const ConnectivityBanner(),
              Expanded(
                child: _ConnectivityAwareContent(child: content),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ConnectivityAwareContent extends StatefulWidget {
  const _ConnectivityAwareContent({required this.child});

  final Widget child;

  @override
  State<_ConnectivityAwareContent> createState() =>
      _ConnectivityAwareContentState();
}

class _ConnectivityAwareContentState extends State<_ConnectivityAwareContent> {
  ConnectionStatus? _previousStatus;

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityController>(
      builder: (context, controller, _) {
        final status = controller.status;
        if (_previousStatus != status &&
            status == ConnectionStatus.disconnected) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }
            final messenger = ScaffoldMessenger.of(context);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Internet connection lost.'),
                  duration: Duration(seconds: 3),
                ),
              );
          });
        }
        _previousStatus = status;
        return widget.child;
      },
    );
  }
}
