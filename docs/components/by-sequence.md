# BySequence

Zero-boilerplate sequential scroll-driven animations supporting 1:1 scroll scrubbing (`scrub: true`) and timed viewport-triggered reveals.

![BySequence Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_sequence.gif)

## Usage

```dart
BySequence(
  scrub: true,
  trigger: 0.85,
  spacing: 16.0,
  animation: const BySequenceAnimation(
    opacity: BySequenceRange(0.0, 1.0),
    translateY: BySequenceRange(40.0, 0.0),
  ),
  children: const [
    Text('Step 1: Discover'),
    Text('Step 2: Configure'),
    Text('Step 3: Deploy'),
  ],
);
```
