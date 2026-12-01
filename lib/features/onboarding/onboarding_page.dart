import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';

class _Slide {
  const _Slide(this.icon, this.title, this.text, this.colors);

  final IconData icon;
  final String title;
  final String text;

  /// Container and icon colour.
  final (Color, Color) colors;
}

/// Short introduction shown on the very first start, before the first
/// server is connected. Skippable; never shown again afterwards.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).update((s) => s.copyWith(onboardingDone: true));
    if (mounted) context.go(Routes.setup);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final slides = [
      _Slide(Icons.description_outlined, l.onboarding1Title, l.onboarding1Text, (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      )),
      _Slide(Icons.document_scanner_outlined, l.onboarding2Title, l.onboarding2Text, (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      )),
      _Slide(Icons.cloud_sync_outlined, l.onboarding3Title, l.onboarding3Text, (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      )),
      _Slide(Icons.shield_outlined, l.onboarding4Title, l.onboarding4Text, (scheme.primary, scheme.onPrimary)),
    ];
    final last = _page == slides.length - 1;
    final duration = Motion.of(context, Motion.medium);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(Insets.sm),
                child: AnimatedOpacity(
                  opacity: last ? 0 : 1,
                  duration: duration,
                  child: TextButton(onPressed: last ? null : _finish, child: Text(l.onboardingSkip)),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final slide in slides)
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: Insets.xxl, vertical: Insets.lg),
                      child: Column(
                        children: [
                          Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(color: slide.colors.$1, shape: BoxShape.circle),
                            child: Icon(slide.icon, size: 88, color: slide.colors.$2),
                          ),
                          const SizedBox(height: Insets.xxl + Insets.sm),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: Insets.lg),
                          Text(
                            slide.text,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.md, Insets.xl, Insets.xl),
              child: Row(
                children: [
                  Semantics(
                    label: '${_page + 1} / ${slides.length}',
                    child: Row(
                      children: [
                        for (var i = 0; i < slides.length; i++)
                          AnimatedContainer(
                            duration: duration,
                            margin: const EdgeInsets.only(right: Insets.xs + 2),
                            width: i == _page ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page ? scheme.primary : scheme.outlineVariant,
                              borderRadius: Radii.all(Radii.full),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(132, 52)),
                    onPressed: last
                        ? _finish
                        : () => duration == Duration.zero
                              ? _controller.jumpToPage(_page + 1)
                              : _controller.nextPage(duration: duration, curve: Curves.easeOutCubic),
                    child: Text(last ? l.onboardingStart : l.onboardingNext),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
