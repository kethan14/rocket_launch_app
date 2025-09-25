import 'package:flutter/material.dart';

void main() => runApp(const LaunchApp());

class LaunchApp extends StatelessWidget {
  const LaunchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rocket Launch Controller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LaunchControllerPage(),
    );
  }
}

class LaunchControllerPage extends StatefulWidget {
  const LaunchControllerPage({super.key});

  @override
  State<LaunchControllerPage> createState() => _LaunchControllerPageState();
}

class _LaunchControllerPageState extends State<LaunchControllerPage> {
  int _counter = 0;
  bool _launchDialogOpen = false;

  // Color logic: 0 -> red, 1..50 -> orange, >50 -> green
  Color get _statusColor {
    if (_counter == 0) return Colors.red;
    if (_counter > 50) return Colors.green;
    return Colors.orange;
  }

  // Clamp to [0, 100], detect transition to 100 to trigger dialog.
  void _updateCounter(int value) {
    final int clamped = value < 0 ? 0 : (value > 100 ? 100 : value);
    final bool reached100ThisTick = clamped == 100 && _counter != 100;

    setState(() {
      _counter = clamped;
    });

    if (reached100ThisTick && !_launchDialogOpen) {
      _showLaunchDialog();
    }
  }

  void _ignite() => _updateCounter(_counter + 1); // +1, capped at 100
  void _abort() => _updateCounter(_counter - 1); // -1, floored at 0
  void _reset() => _updateCounter(0); // instantly back to 0

  Future<void> _showLaunchDialog() async {
    _launchDialogOpen = true;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _LaunchDialog(),
    );
    _launchDialogOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rocket Launch Controller'),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Text(
                      _counter == 100 ? 'LIFTOFF!' : 'Fuel Level',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: _statusColor.withOpacity(0.1),
                        border: Border.all(color: _statusColor, width: 1.2),
                      ),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: TextStyle(
                          color: _statusColor,
                          fontSize: 64,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                        child: Text('$_counter'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Slider(
                      min: 0,
                      max: 100,
                      divisions: 100,
                      value: _counter.toDouble(),
                      label: '$_counter',
                      onChanged: (v) => _updateCounter(v.round()),
                      activeColor: _statusColor,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Abort = decrement (-1), not below 0
                        ElevatedButton.icon(
                          onPressed: _abort,
                          icon: const Icon(Icons.remove),
                          label: const Text('Abort (-1)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade600,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        // Reset = set to 0
                        ElevatedButton.icon(
                          onPressed: _reset,
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Reset'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cs.secondaryContainer,
                            foregroundColor: cs.onSecondaryContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        // Ignite = increment (+1), disabled at 100
                        ElevatedButton.icon(
                          onPressed: _counter >= 100 ? null : _ignite,
                          icon: const Icon(Icons.local_fire_department),
                          label: const Text('Ignite (+1)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade400,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _counter == 0
                          ? 'Status: Idle'
                          : _counter < 100
                          ? 'Status: Preparing for launch'
                          : 'Status: LIFTOFF!',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // A little on-screen rocket that nudges up when we hit 100.
            Expanded(
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _counter == 100 ? -160 : 0),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, dy, child) =>
                      Transform.translate(offset: Offset(0, dy), child: child),
                  child: Opacity(
                    opacity: _counter == 100 ? 1 : 0.25,
                    child: const Text('🚀', style: TextStyle(fontSize: 120)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bonus: celebratory popup with a simple rocket animation.
class _LaunchDialog extends StatelessWidget {
  const _LaunchDialog();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [cs.primaryContainer, cs.surface],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'LIFTOFF!',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text('Congratulations, Cadet — Launch successful!'),
            const SizedBox(height: 12),
            const SizedBox(width: 140, height: 180, child: _RocketAnimation()),
            const SizedBox(height: 4),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.check),
              label: const Text('Awesome!'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RocketAnimation extends StatelessWidget {
  const _RocketAnimation();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: -120),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (context, dy, child) {
        return Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              bottom: 0,
              child: Opacity(
                opacity: (1 - (-dy) / 120).clamp(0.0, 1.0),
                child: const Text('🔥', style: TextStyle(fontSize: 42)),
              ),
            ),
            Transform.translate(
              offset: Offset(0, dy),
              child: const Text('🚀', style: TextStyle(fontSize: 72)),
            ),
          ],
        );
      },
    );
  }
}
