import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import 'app_lock_controller.dart';

/// Full-screen lock shown above the whole app.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String _pin = '';
  String? _error;
  bool _busy = false;
  bool _biometricAvailable = false;
  bool _faceId = false;
  Timer? _cooldownTimer;

  static const _maxLength = 8;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initBiometrics());
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _initBiometrics() async {
    final settings = ref.read(settingsProvider);
    if (!settings.biometricsEnabled) return;
    final service = ref.read(appLockServiceProvider);
    final types = await service.biometricTypes();
    if (!mounted || types.isEmpty) return;
    setState(() {
      _biometricAvailable = true;
      _faceId = types.contains(BiometricType.face);
    });
    await _biometric();
  }

  Future<void> _biometric() async {
    final l = context.l10n;
    final ok = await ref.read(appLockServiceProvider).authenticateBiometric(l.unlockReason);
    if (ok && mounted) ref.read(appLockProvider.notifier).unlock();
  }

  Future<void> _submit() async {
    if (_pin.length < 4 || _busy) return;
    final service = ref.read(appLockServiceProvider);
    setState(() => _busy = true);
    final ok = await service.verifyPin(_pin);
    if (!mounted) return;
    if (ok) {
      ref.read(appLockProvider.notifier).unlock();
      return;
    }
    unawaited(HapticFeedback.heavyImpact());
    final cooldown = service.cooldown;
    setState(() {
      _busy = false;
      _pin = '';
      _error = cooldown > Duration.zero ? context.l10n.pinCooldown(cooldown.inSeconds) : context.l10n.pinWrong;
    });
    if (cooldown > Duration.zero) {
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        final left = service.cooldown;
        if (!mounted) return t.cancel();
        setState(() => _error = left > Duration.zero ? context.l10n.pinCooldown(left.inSeconds) : null);
        if (left == Duration.zero) t.cancel();
      });
    }
  }

  void _press(String digit) {
    if (_pin.length >= _maxLength || ref.read(appLockServiceProvider).cooldown > Duration.zero) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin += digit;
      if (_error != null && ref.read(appLockServiceProvider).cooldown == Duration.zero) _error = null;
    });
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Insets.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, size: 40, color: scheme.primary),
                    const SizedBox(height: Insets.lg),
                    Text(l.appLocked, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: Insets.sm),
                    Text(l.enterPin, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: Insets.xl),
                    Semantics(
                      label: l.pinDigitsEntered(_pin.length),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < (_pin.length < 4 ? 4 : _pin.length); i++)
                            AnimatedContainer(
                              duration: Motion.of(context, Motion.short),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < _pin.length ? scheme.primary : Colors.transparent,
                                border: Border.all(color: i < _pin.length ? scheme.primary : scheme.outline, width: 2),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: Center(
                        child: Text(
                          _error ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    _Keypad(
                      onDigit: _press,
                      onBackspace: _backspace,
                      onSubmit: _pin.length >= 4 && !_busy ? _submit : null,
                      biometricIcon: _biometricAvailable ? (_faceId ? Icons.face : Icons.fingerprint) : null,
                      onBiometric: _biometricAvailable ? _biometric : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.onDigit,
    required this.onBackspace,
    required this.onSubmit,
    this.biometricIcon,
    this.onBiometric,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onSubmit;
  final IconData? biometricIcon;
  final VoidCallback? onBiometric;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget key(Widget child, VoidCallback? onTap, {String? semantics, bool filled = false}) => Padding(
      padding: const EdgeInsets.all(6),
      child: SizedBox.square(
        dimension: 72,
        child: Semantics(
          label: semantics,
          button: true,
          child: Material(
            color: filled ? scheme.primaryContainer : scheme.surfaceContainerHigh,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
    Widget digit(String d) => key(Text(d, style: Theme.of(context).textTheme.headlineSmall), () => onDigit(d));

    return Column(
      children: [
        for (final row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(mainAxisAlignment: MainAxisAlignment.center, children: row.map(digit).toList()),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (biometricIcon != null)
              key(Icon(biometricIcon), onBiometric, semantics: l.useBiometrics)
            else
              key(const Icon(Icons.backspace_outlined), onBackspace, semantics: l.delete),
            digit('0'),
            key(
              Icon(Icons.arrow_forward, color: onSubmit == null ? scheme.outline : scheme.onPrimaryContainer),
              onSubmit,
              semantics: l.unlock,
              filled: onSubmit != null,
            ),
          ],
        ),
        if (biometricIcon != null)
          TextButton.icon(onPressed: onBackspace, icon: const Icon(Icons.backspace_outlined), label: Text(l.delete)),
      ],
    );
  }
}
