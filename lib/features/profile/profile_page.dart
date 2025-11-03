import 'package:flutter/material.dart';

import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/core/widgets/app_page_layout.dart';
import 'package:my_project/core/widgets/padded_card.dart';
import 'package:my_project/core/widgets/primary_button.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      title: 'Profile',
      showBack: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;

          return SingleChildScrollView(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: _ProfileHeader(isWide: isWide),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return PaddedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: isWide ? 44 : 36,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(Icons.person, size: 36, color: Colors.white),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alex Green',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Explorer since March 2024',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _DetailChip(
                icon: Icons.shield_outlined,
                label: 'Contributions: 28',
              ),
              _DetailChip(
                icon: Icons.thumb_up_outlined,
                label: 'Favourites: 9',
              ),
              _DetailChip(
                icon: Icons.star_outline,
                label: 'Average rating: 4.3',
              ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Log out',
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRouter.login,
              (route) => false,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}
