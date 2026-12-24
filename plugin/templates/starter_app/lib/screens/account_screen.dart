import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

/// Profile / account: identity, one secondary action, grouped rows and a
/// confirmed destructive action. From the Contrast skill's Profile template.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final ok = await ContrastDialog.destructive(
      context,
      title: 'Sign out?',
      message: 'You will need your password to sign in again.',
      confirmLabel: 'Sign out',
    );
    if (ok && context.mounted) {
      ContrastToast.show(context, 'Signed out');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'Account',
      actions: [
        ContrastIconButton(
          icon: ContrastIcons.settings,
          semanticLabel: 'Settings',
          variant: ContrastIconButtonVariant.surface,
          onPressed: () {},
        ),
      ],
    ),
    body: CustomScrollView(
      slivers: [
        SliverSafeArea(
          top: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.all(ContrastSpace.lg),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    const ContrastAvatar(
                      name: 'Sara Ahmed',
                      size: ContrastSize.avatarLg,
                    ),
                    ContrastSpace.gapLg,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sara Ahmed', style: context.type.titleLarge),
                          Text(
                            ContrastFormat.isolate('sara@example.com'),
                            style: context.type.bodyMedium.copyWith(
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ContrastSpace.gapLg,
                ContrastButton(
                  label: 'Edit profile',
                  variant: ContrastButtonVariant.secondary,
                  expand: true,
                  onPressed: () {},
                ),
                ContrastSpace.gapXxl,
                const ContrastSectionHeader(title: 'Activity'),
                ContrastSpace.gapSm,
                ContrastCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (icon, label) in const [
                        (ContrastIcons.location, 'Addresses'),
                        (ContrastIcons.card, 'Payment methods'),
                        (ContrastIcons.notifications, 'Notifications'),
                      ])
                        ContrastListTile(
                          title: label,
                          leadingIcon: icon,
                          showChevron: true,
                          onTap: () {},
                        ),
                    ],
                  ),
                ),
                ContrastSpace.gapXl,
                ContrastCard(
                  padding: EdgeInsets.zero,
                  child: ContrastListTile(
                    title: 'Sign out',
                    leadingIcon: ContrastIcons.logout,
                    destructive: true,
                    onTap: () => _signOut(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
