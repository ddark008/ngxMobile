import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../services/app_lock_service.dart';
import '../../shared/widgets/states.dart';
import 'settings_widgets.dart';

final _biometricAvailabilityProvider = FutureProvider.autoDispose<BiometricAvailability>(
  (ref) => ref.watch(appLockServiceProvider).biometricAvailability(),
);

class SecuritySettingsPage extends ConsumerWidget {
  const SecuritySettingsPage({super.key});

  Future<void> _toggleLock(BuildContext context, WidgetRef ref, bool enable) async {
    final service = ref.read(appLockServiceProvider);
    if (enable) {
      final pin = await showDialog<String>(context: context, builder: (_) => const PinSetupDialog());
      if (pin == null) return;
      await service.setPin(pin);
      updateSettings(ref, (s) => s.copyWith(lockEnabled: true));
      if (context.mounted) showSnack(context, context.l10n.appLockEnabled);
    } else {
      final ok = await confirm(
        context,
        title: context.l10n.disableAppLock,
        message: context.l10n.disableAppLockMessage,
        confirmLabel: context.l10n.disable,
      );
      if (!ok) return;
      await service.removePin();
      updateSettings(ref, (s) => s.copyWith(lockEnabled: false, biometricsEnabled: false));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final biometrics = ref.watch(_biometricAvailabilityProvider).value;
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;

    return SettingsScaffold(
      title: l.security,
      children: [
        SettingsGroup(
          title: l.appLock,
          tone: SettingsTone.red,
          children: [
            SwitchListTile(
              secondary: const SettingsIcon(Icons.pin_outlined),
              title: Text(l.appLock),
              subtitle: Text(l.appLockSubtitle),
              value: s.lockEnabled,
              onChanged: (v) => _toggleLock(context, ref, v),
            ),
            ListTile(
              enabled: s.lockEnabled,
              leading: const SettingsIcon(Icons.password),
              title: Text(l.changePin),
              onTap: () async {
                final pin = await showDialog<String>(context: context, builder: (_) => const PinSetupDialog());
                if (pin == null) return;
                await ref.read(appLockServiceProvider).setPin(pin);
                if (context.mounted) showSnack(context, l.pinChanged);
              },
            ),
            SwitchListTile(
              secondary: const SettingsIcon(Icons.fingerprint),
              title: Text(l.biometricUnlock),
              subtitle: Text(switch (biometrics) {
                BiometricAvailability.available => l.biometricUnlockSubtitle,
                BiometricAvailability.notEnrolled => l.biometricNotEnrolled,
                BiometricAvailability.unsupported => l.biometricUnsupported,
                null => l.loading,
              }),
              value: s.biometricsEnabled,
              onChanged: s.lockEnabled && biometrics == BiometricAvailability.available
                  ? (v) async {
                      if (v) {
                        final ok = await ref.read(appLockServiceProvider).authenticateBiometric(l.confirmBiometric);
                        if (!ok) return;
                      }
                      updateSettings(ref, (x) => x.copyWith(biometricsEnabled: v));
                    }
                  : null,
            ),
            ChoiceTile<int>(
              icon: Icons.timer_outlined,
              title: l.lockTimeout,
              enabled: s.lockEnabled,
              value: s.lockTimeoutSeconds,
              options: [
                (0, l.lockImmediately),
                (30, l.seconds(30)),
                (60, l.minutes(1)),
                (300, l.minutes(5)),
                (900, l.minutes(15)),
              ],
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(lockTimeoutSeconds: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l.privacy,
          tone: SettingsTone.violet,
          footer: l.securityExplanation,
          children: [
            SwitchListTile(
              secondary: const SettingsIcon(Icons.visibility_off_outlined),
              title: Text(l.hideInAppSwitcher),
              subtitle: Text(l.hideInAppSwitcherSubtitle),
              value: s.hideInAppSwitcher,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(hideInAppSwitcher: v)),
            ),
            if (isAndroid)
              SwitchListTile(
                secondary: const SettingsIcon(Icons.screenshot_monitor_outlined),
                title: Text(l.blockScreenshots),
                subtitle: Text(l.blockScreenshotsSubtitle),
                value: s.blockScreenshots,
                onChanged: (v) => updateSettings(ref, (x) => x.copyWith(blockScreenshots: v)),
              ),
          ],
        ),
      ],
    );
  }
}

/// Asks for a new PIN twice. Returns the PIN or null.
class PinSetupDialog extends StatefulWidget {
  const PinSetupDialog({super.key});

  @override
  State<PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends State<PinSetupDialog> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  void _submit() {
    final l = context.l10n;
    final pin = _first.text;
    if (pin.length < 4 || pin.length > 8) {
      setState(() => _error = l.pinLength);
    } else if (pin != _second.text) {
      setState(() => _error = l.pinMismatch);
    } else if (RegExp(r'^(\d)\1+$').hasMatch(pin) || '0123456789'.contains(pin) || '9876543210'.contains(pin)) {
      setState(() => _error = l.pinTooSimple);
    } else {
      Navigator.pop(context, pin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    InputDecoration deco(String label) => InputDecoration(labelText: label, counterText: '');
    return AlertDialog(
      title: Text(l.setPin),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _first,
            autofocus: true,
            obscureText: true,
            maxLength: 8,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: deco(l.newPin),
          ),
          const SizedBox(height: Insets.md),
          TextField(
            controller: _second,
            obscureText: true,
            maxLength: 8,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: deco(l.repeatPin),
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: _submit, child: Text(l.save)),
      ],
    );
  }
}
