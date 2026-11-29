import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';

/// Full-screen camera scanner for QR codes and barcodes. Returns the raw
/// value of the first code (via `Navigator.pop`). Uses the on-device ML Kit
/// model – works offline, nothing is uploaded.
class CodeScannerPage extends StatefulWidget {
  const CodeScannerPage({
    super.key,
    required this.title,
    required this.hint,
    this.formats = const [BarcodeFormat.all],
    this.manualLabel,
    this.manualKeyboard = TextInputType.text,
  });

  final String title;
  final String hint;
  final List<BarcodeFormat> formats;

  /// Offers typing the value instead (e.g. an ASN on a damaged sticker).
  final String? manualLabel;
  final TextInputType manualKeyboard;

  @override
  State<CodeScannerPage> createState() => _CodeScannerPageState();
}

class _CodeScannerPageState extends State<CodeScannerPage> {
  late final _controller = MobileScannerController(
    formats: widget.formats,
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    final value = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .where((v) => v.trim().isNotEmpty)
        .firstOrNull;
    if (value == null) return;
    _done = true;
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(value.trim());
  }

  Future<void> _manual() async {
    final l = context.l10n;
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.manualLabel!),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: widget.manualKeyboard,
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l.ok)),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value.trim().isNotEmpty && mounted) {
      _done = true;
      Navigator.of(context).pop(value.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: l.flashlight,
            icon: const Icon(Icons.flashlight_on_outlined),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Insets.xxl),
                child: Text(
                  error.errorCode == MobileScannerErrorCode.permissionDenied
                      ? l.cameraPermissionDenied
                      : l.cameraUnavailable,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.primary, width: 3),
                  borderRadius: Radii.all(Radii.lg),
                ),
              ),
            ),
          ),
          Positioned(
            left: Insets.xl,
            right: Insets.xl,
            bottom: Insets.xl + MediaQuery.paddingOf(context).bottom,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                if (widget.manualLabel != null) ...[
                  const SizedBox(height: Insets.md),
                  FilledButton.tonalIcon(
                    onPressed: _manual,
                    icon: const Icon(Icons.keyboard_outlined),
                    label: Text(widget.manualLabel!),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
