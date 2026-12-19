import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/widgets/widgets.dart';

class DiscoverSkeleton extends StatelessWidget {
  const DiscoverSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Bone(height: 540, radius: 0),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Bone(width: 160, height: 30),
                const SizedBox(height: 24),
                for (var i = 0; i < 2; i++)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 22),
                    child: Row(
                      children: [
                        Bone(width: 44, height: 44),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Bone(width: 150, height: 16),
                              SizedBox(height: 8),
                              Bone(height: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const Row(
                  children: [
                    Bone(width: 72, height: 72, radius: 36),
                    SizedBox(width: 18),
                    Bone(width: 72, height: 72, radius: 36),
                    SizedBox(width: 18),
                    Bone(width: 72, height: 72, radius: 36),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
