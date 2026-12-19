import 'package:material_ui/material_ui.dart';

/// Animated pulsing skeleton placeholder list shown while inventory loads.
class InventorySkeletonLoader extends StatefulWidget {
  const InventorySkeletonLoader({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  State<InventorySkeletonLoader> createState() =>
      _InventorySkeletonLoaderState();
}

class _InventorySkeletonLoaderState extends State<InventorySkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context).colorScheme.surfaceContainerHighest;

    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, _) {
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          itemCount: widget.itemCount,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, _) {
            return Opacity(
              opacity: _opacity.value,
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _Bar(width: 72, height: 14, color: baseColor),
                          const SizedBox(width: 8),
                          _Bar(width: 64, height: 18, color: baseColor),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _Bar(width: 210, height: 18, color: baseColor),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _Bar(width: 86, height: 22, color: baseColor),
                          const Spacer(),
                          _Bar(width: 108, height: 36, color: baseColor),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
