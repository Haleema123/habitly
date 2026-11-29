import 'package:habitly/core/widgets/shimmer.dart';
import 'package:material_ui/material_ui.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading your habits',
      child: ExcludeSemantics(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 88),
          child: Shimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting and title
                const SkeletonBox(width: 120, height: 12),
                const SizedBox(height: 10),
                const SkeletonBox(width: 180, height: 32),
                const SizedBox(height: 20),
                // Progress card
                const SkeletonBox(height: 140, radius: 20),
                const SizedBox(height: 16),
                // Week strip
                Row(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < 7; i++)
                      const Expanded(child: SkeletonBox(height: 68, radius: 22)),
                  ],
                ),
                const SizedBox(height: 24),
                // Section title
                const SkeletonBox(width: 150, height: 20),
                const SizedBox(height: 12),
                // Habit cards
                Column(
                  spacing: 10,
                  children: [
                    for (var i = 0; i < 3; i++)
                      const SkeletonBox(height: 64, radius: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}