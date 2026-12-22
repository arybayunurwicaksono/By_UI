# ByCard

Standard, gradient-bordered, and sensor-driven cards with hardware gyroscope/accelerometer motion on mobile and cursor parallax on desktop/web.

![ByCard Preview](https://raw.githubusercontent.com/arybayunurwicaksono/By_UI/main/doc/preview/by_card.gif)

## Dynamic Motion Card (`ByCard.dynamicSensor`)

```dart
ByCard.dynamicSensor(
  colors: const [Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFFC084FC)],
  borderWidth: 2.0,
  borderRadius: BorderRadius.circular(20),
  padding: const EdgeInsets.all(20),
  child: const Text('Dynamic Motion Card'),
);
```

## Gradient & Standard Cards

```dart
ByCard.gradient(
  colors: const [Color(0xFFF43F5E), Color(0xFFFB923C)],
  borderWidth: 1.5,
  borderRadius: BorderRadius.circular(16),
  padding: const EdgeInsets.all(16),
  child: const Text('Gradient border card'),
);

ByCard(
  backgroundColor: const Color(0xFF1E293B),
  borderColor: const Color(0xFF334155),
  borderWidth: 1.0,
  borderRadius: BorderRadius.circular(16),
  padding: const EdgeInsets.all(16),
  child: const Text('Standard solid card'),
);
```
