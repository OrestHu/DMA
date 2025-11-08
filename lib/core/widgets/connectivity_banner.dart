import 'package:flutter/material.dart';
import 'package:my_project/core/connectivity_controller.dart';
import 'package:provider/provider.dart';

class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityController>(
      builder: (context, controller, _) {
        final isOffline = controller.isDisconnected;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: !isOffline
              ? const SizedBox.shrink()
              : Container(
                  key: const ValueKey<String>('offline-banner'),
                  width: double.infinity,
                  color: Theme.of(context).colorScheme.errorContainer,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi_off,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No internet connection. '
                          'Some features may be limited.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
