import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/constant/app_constant.dart';
import '../../core/router/app_routes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/custome_button.dart';
import 'onboarding_data.dart';
import 'onboarding_slide.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == onboardingItems.length - 1;
  bool get _isFirstPage => _currentPage == 0;

  void _goNext() {
    if (_isLastPage) {
      _finishOnboarding();
    } else {
      _controller.nextPage(
        duration: AppConstants.animDurationMedium,
        curve: Curves.easeInOut,
      );
    }
  }

  // Previous slide par le jata hai (back arrow aur hardware back dono is se call hote hain)
  void _goBack() {
    if (!_isFirstPage) {
      _controller.previousPage(
        duration: AppConstants.animDurationMedium,
        curve: Curves.easeInOut,
      );
    }
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Pehli slide par hardware back = app se bahar (normal behaviour).
      // Doosri/teesri slide par hardware back = pichli slide par le jao, app se bahar mat karo.
      canPop: _isFirstPage,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Top row: back arrow (jab first page na ho)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.w(AppConstants.paddingM)),
                child: SizedBox(
                  height: context.h(44),
                  child: Row(
                    children: [
                      if (!_isFirstPage)
                        IconButton(
                          onPressed: _goBack,
                          icon: Icon(Icons.arrow_back_ios_new, size: context.w(18)),
                        ),
                    ],
                  ),
                ),
              ),

              // Slides
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: onboardingItems.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) => OnboardingSlide(item: onboardingItems[index]),
                ),
              ),

              // Dots indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  onboardingItems.length,
                      (index) => AnimatedContainer(
                    duration: AppConstants.animDurationFast,
                    margin: EdgeInsets.symmetric(horizontal: context.w(4)),
                    width: _currentPage == index ? context.w(24) : context.w(8),
                    height: context.w(8),
                    decoration: BoxDecoration(
                      color: _currentPage == index ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(context.w(AppConstants.radiusPill)),
                    ),
                  ),
                ),
              ),

              SizedBox(height: context.h(AppConstants.paddingL)),

              // Next / Get Started button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.w(AppConstants.paddingL)),
                child: CustomButton(
                  label: _isLastPage ? 'Get Started' : 'Next',
                  onPressed: _goNext,
                ),
              ),

              // Skip — ab button ke NEECHE, UI kit jaisa
              if (!_isLastPage)
                Padding(
                  padding: EdgeInsets.only(top: context.h(AppConstants.paddingS)),
                  child: CustomButton(
                    label: 'Skip',
                    type: CustomButtonType.text,
                    onPressed: _finishOnboarding,
                  ),
                )
              else
                SizedBox(height: context.h(44)), // spacing consistent rahe

              SizedBox(height: context.h(AppConstants.paddingL)),
            ],
          ),
        ),
      ),
    );
  }
}