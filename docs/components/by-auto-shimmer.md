# ByAutoShimmer

Automated skeleton placeholder generator that recursively inspects your widget tree to match exact card, text, avatar, and button dimensions.

![ByAutoShimmer Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_auto_shimmer.gif)

## Usage

```dart
ByAutoShimmer(
  isLoading: isLoading,
  style: const BySkeletonStyle(
    shimmerGradient: LinearGradient(
      colors: [Color(0xFF1E293B), Color(0xFF38BDF8), Color(0xFF1E293B)],
    ),
  ),
  child: UserProfileCard(user: user),
);
```
