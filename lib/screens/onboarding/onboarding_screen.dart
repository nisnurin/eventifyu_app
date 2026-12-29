import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_button.dart';

class _Page {
  const _Page(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;
}

/// 2-step onboarding in the Evenro layout: illustration area on top, orange
/// rounded panel at the bottom holding the copy, dots and actions.
///
/// The primary button stays at the bottom (thumb zone); "Skip" is top-right on
/// purpose because it is rare. Swiping also changes pages.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  /// [toSignUp] true = create account, false = sign in.
  final Future<void> Function({required bool toSignUp}) onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _Page(
      Icons.interests_rounded,
      'Events picked\nfor you',
      'Tell us your interests and EventifyU ranks campus events that match you.',
    ),
    _Page(
      Icons.calendar_month_rounded,
      'A timetable without\nclashes',
      'We suggest events that fit your free time and add them to Google Calendar.',
    ),
  ];

  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  void _next() {
    if (_isLast) {
      widget.onFinished(toSignUp: true);
    } else {
      _controller.nextPage(
          duration: AppMotion.of(context, 250), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_index];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _Illustration(icon: _pages[i].icon),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadius.xl + 8)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Text(page.title,
                        textAlign: TextAlign.center,
                        style: AppText.headline
                            .copyWith(color: AppColors.onPrimary)),
                    const SizedBox(height: AppSpacing.md),
                    Text(page.body,
                        textAlign: TextAlign.center,
                        style:
                            AppText.body.copyWith(color: AppColors.onPrimary)),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _pages.length; i++)
                          AnimatedContainer(
                            duration: AppMotion.of(context),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 8,
                            width: i == _index ? 24 : 8,
                            decoration: BoxDecoration(
                              color: i == _index
                                  ? AppColors.onPrimary
                                  : AppColors.onPrimary.withValues(alpha: 0.35),
                              borderRadius: AppRadius.pill,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: _isLast ? 'Create my account' : 'Next',
                      icon: _isLast ? Icons.arrow_forward : null,
                      onPressed: _next,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account?',
                            style: AppText.caption
                                .copyWith(color: AppColors.onPrimary)),
                        TextButton(
                          onPressed: () => widget.onFinished(toSignUp: false),
                          child: Text('Sign In',
                              style: AppText.link
                                  .copyWith(color: AppColors.onPrimary)),
                        ),
                        const Spacer(),
                        // Skip is rare, so it sits low-priority beside the links.
                        TextButton(
                          onPressed: () => widget.onFinished(toSignUp: false),
                          child: Text('Skip',
                              style: AppText.subtitle
                                  .copyWith(color: AppColors.onPrimary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ExcludeSemantics(
        child: Container(
          width: 200,
          height: 200,
          decoration: const BoxDecoration(
              color: AppColors.primarySoft, shape: BoxShape.circle),
          child: Icon(icon, size: 96, color: AppColors.primary),
        ),
      ),
    );
  }
}
