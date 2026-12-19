import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/shimmer_box.dart';

/// Exact aspect-ratio shimmer skeleton matching [ProductCard] geometry
/// responsively across mobile (1-column) and tablet/desktop (2-column).
class InventorySkeletonLoader extends StatelessWidget {
  const InventorySkeletonLoader({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 620;

        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 96),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 176,
            ),
            itemCount: itemCount,
            itemBuilder: (_, _) => const _ProductSkeletonCard(),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 96),
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, _) => const _ProductSkeletonCard(),
        );
      },
    );
  }
}

class _ProductSkeletonCard extends StatelessWidget {
  const _ProductSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 56,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: ShimmerBox(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          ShimmerBox(width: 74, height: 13),
                          SizedBox(width: 8),
                          ShimmerBox(
                            width: 68,
                            height: 20,
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const ShimmerBox(width: double.infinity, height: 16),
                      const SizedBox(height: 6),
                      ShimmerBox(
                        width: 110,
                        height: 12,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                ShimmerBox(width: 78, height: 22),
                Spacer(),
                ShimmerBox(
                  width: 96,
                  height: 34,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
