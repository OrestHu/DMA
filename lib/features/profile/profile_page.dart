import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/core/widgets/app_page_layout.dart';
import 'package:my_project/core/widgets/app_text_field.dart';
import 'package:my_project/core/widgets/padded_card.dart';
import 'package:my_project/core/widgets/primary_button.dart';
import 'package:my_project/domain/entities/restroom.dart';
import 'package:my_project/domain/entities/user_profile.dart';
import 'package:my_project/features/auth/state/auth_controller.dart';
import 'package:my_project/features/home/state/restroom_controller.dart';
import 'package:provider/provider.dart';

part 'widgets/profile_summary.dart';
part 'widgets/profile_editor_card.dart';
part 'widgets/profile_favorites.dart';
part 'widgets/profile_unauthenticated_card.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      title: 'Profile',
      showBack: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth >= 880 ? 820.0 : 640.0;
          return Consumer2<AuthController, RestroomController>(
            builder: (context, authController, restroomController, _) {
              final authState = authController.state;
              if (authState.status == AuthStatus.processing ||
                  authState.status == AuthStatus.unknown) {
                return const Center(child: CircularProgressIndicator());
              }

              if (authState.status != AuthStatus.authenticated ||
                  authState.profile == null) {
                return const _UnauthenticatedCard();
              }

              final profile = authState.profile!;
              final restroomState = restroomController.state;
              final favourites = restroomState.restrooms
                  .where((restroom) => restroom.isFavorite)
                  .toList(growable: false);

              return SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ProfileSummary(
                          profile: profile,
                          restroomState: restroomState,
                        ),
                        const SizedBox(height: 20),
                        _ProfileEditorCard(
                          controller: authController,
                          authState: authState,
                          profile: profile,
                        ),
                        const SizedBox(height: 20),
                        _FavoriteSection(
                          favorites: favourites,
                          onUnfavorite: (id) =>
                              unawaited(restroomController.toggleFavorite(id)),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Log out',
                          onPressed: () async {
                            final shouldLogout = await showDialog<bool>(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: const Text('Log out'),
                                      content: const Text(
                                        'Are you sure you want to end your '
                                        'session?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Cancel'),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Log out'),
                                        ),
                                      ],
                                    );
                                  },
                                ) ??
                                false;
                            if (!shouldLogout) {
                              return;
                            }

                            await authController.logOut();
                            if (context.mounted) {
                              await Navigator.pushNamedAndRemoveUntil(
                                context,
                                AppRouter.login,
                                (route) => false,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
