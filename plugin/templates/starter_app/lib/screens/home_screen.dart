import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

/// Home / feed: large heading, carousel, a section with cards. From the
/// Contrast skill's Home template.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onSeeOrders});

  final VoidCallback? onSeeOrders;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        ContrastSliverHeader(
          title: 'Explore',
          revealTitle: true, // the page opens with its own large heading
          actions: [
            ContrastIconButton(
              icon: ContrastIcons.search,
              semanticLabel: 'Search',
              variant: ContrastIconButtonVariant.surface,
              onPressed: () {},
            ),
          ],
        ),
        SliverSafeArea(
          top: false, // bottom inset = the island, so the last card clears it
          sliver: SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ContrastSpace.lg,
              ContrastSpace.sm,
              ContrastSpace.lg,
              ContrastSpace.xxl,
            ),
            sliver: SliverList.list(
              children: [
                Semantics(
                  header: true,
                  child: Text('Explore', style: context.type.headlineMedium),
                ),
                ContrastSpace.gapLg,
                ContrastCarousel(
                  count: 3,
                  itemBuilder: (context, i) => ColoredBox(
                    color: context.colors.surfaceMuted, // your image here
                    child: Center(child: Text('Slide ${i + 1}')),
                  ),
                ),
                ContrastSpace.gapXxl,
                ContrastSectionHeader(
                  title: 'Popular now',
                  actionLabel: 'See all',
                  onAction: () {},
                ),
                ContrastSpace.gapSm,
                for (final title in const ['Desk lamp', 'Oak shelf']) ...[
                  ContrastCard(
                    onTap: () {},
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.type.titleMedium),
                        ContrastSpace.gapXs,
                        const ContrastRating(value: 4.6, count: 128),
                        ContrastSpace.gapSm,
                        ContrastPrice(
                          amount: ContrastFormat.currency(49, 'USD'),
                        ),
                      ],
                    ),
                  ),
                  ContrastSpace.gapMd,
                ],
                ContrastSpace.gapLg,
                ContrastButton(
                  label: 'Track my orders',
                  variant: ContrastButtonVariant.secondary,
                  expand: true,
                  onPressed: onSeeOrders,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
