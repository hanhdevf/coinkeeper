import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:coinkeeper/features/onboarding/presentation/widgets/onboarding_slide.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<OnboardingSlideData> _slides = [
    const OnboardingSlideData(
      icon: Icons.account_balance_wallet_outlined,
      title: 'Quản lý tài chính thông minh',
      description:
          'Theo dõi thu chi một cách dễ dàng và hiệu quả. Kiểm soát hoàn toàn tài chính cá nhân của bạn.',
      color: Color(0xFF6C63FF),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF6C63FF), Color(0xFF4CAF50)],
      ),
    ),
    const OnboardingSlideData(
      icon: Icons.analytics_outlined,
      title: 'Báo cáo chi tiết',
      description:
          'Xem báo cáo chi tiết về thu chi theo danh mục, thời gian. Phân tích xu hướng chi tiêu của bạn.',
      color: Color(0xFF2196F3),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2196F3), Color(0xFF00BCD4)],
      ),
    ),
    const OnboardingSlideData(
      icon: Icons.category_outlined,
      title: 'Phân loại thông minh',
      description:
          'Tạo và quản lý danh mục thu chi linh hoạt. Tùy chỉnh theo nhu cầu sử dụng của bạn.',
      color: Color(0xFFFF9800),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFF9800), Color(0xFFFF5722)],
      ),
    ),
    const OnboardingSlideData(
      icon: Icons.security_outlined,
      title: 'An toàn & Bảo mật',
      description:
          'Dữ liệu được lưu trữ an toàn trên thiết bị của bạn. Không lo lắng về việc thông tin bị rò rỉ.',
      color: Color(0xFF4CAF50),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)],
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_completed', true);
    } catch (e) {
      // If SharedPreferences fails, continue anyway
      print('Failed to save onboarding status: $e');
    }

    if (mounted) {
      context.go('/transactions');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: _slides[_currentPage].gradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 60),
                    Text(
                      'CoinKeeper',
                      style: AppTextStyles.appBarTitle(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: _skipOnboarding,
                      child: Text(
                        'Bỏ qua',
                        style: AppTextStyles.body(context).copyWith(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Page view
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                      _animationController.reset();
                      _animationController.forward();
                    },
                    itemCount: _slides.length,
                    itemBuilder: (context, index) {
                      return OnboardingSlide(data: _slides[index]);
                    },
                  ),
                ),
              ),
              
              // Page indicators and navigation
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Page indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _slides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? Colors.white
                                : Colors.white38,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Next/Get Started button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _slides[_currentPage].color,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          _currentPage == _slides.length - 1
                              ? 'Bắt đầu sử dụng'
                              : 'Tiếp tục',
                          style: AppTextStyles.button(context).copyWith(
                            color: _slides[_currentPage].color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingSlideData {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final LinearGradient gradient;

  const OnboardingSlideData({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.gradient,
  });
}
