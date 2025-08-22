import 'package:coinkeeper/core/theme/app_palette.dart';
import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class PaymentMethod {
  final String name;
  final IconData icon;
  final Color color;

  PaymentMethod({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class EnhancedPaymentMethodSelector extends StatefulWidget {
  const EnhancedPaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodChanged,
  });

  final String? selectedMethod;
  final Function(String?) onMethodChanged;

  @override
  State<EnhancedPaymentMethodSelector> createState() => _EnhancedPaymentMethodSelectorState();
}

class _EnhancedPaymentMethodSelectorState extends State<EnhancedPaymentMethodSelector>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static final List<PaymentMethod> _paymentMethods = [
    PaymentMethod(
      name: 'Tiền mặt',
      icon: Icons.payments,
      color: AppPalette.success,
    ),
    PaymentMethod(
      name: 'Thẻ tín dụng',
      icon: Icons.credit_card,
      color: AppPalette.primary,
    ),
    PaymentMethod(
      name: 'Thẻ ghi nợ',
      icon: Icons.payment,
      color: AppPalette.secondary,
    ),
    PaymentMethod(
      name: 'Chuyển khoản',
      icon: Icons.account_balance,
      color: const Color(0xFF1ABC9C),
    ),
    PaymentMethod(
      name: 'Ví điện tử',
      icon: Icons.wallet,
      color: AppPalette.warning,
    ),
    PaymentMethod(
      name: 'Khác',
      icon: Icons.more_horiz,
      color: const Color(0xFF95A5A6),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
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

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
  }

  void _showPaymentMethodBottomSheet(BuildContext context) {
    _animationController.reset();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildPaymentMethodBottomSheet(),
    ).then((_) => _animationController.reset());
    _animationController.forward();
  }

  Widget _buildPaymentMethodBottomSheet() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Phương thức thanh toán',
                  style: AppTextStyles.headlineSmall(context).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Payment Methods Grid
          Expanded(
            child: AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: GridView.builder(
                      padding: const EdgeInsets.all(20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.5,
                      ),
                      itemCount: _paymentMethods.length,
                      itemBuilder: (context, index) {
                        final method = _paymentMethods[index];
                        final isSelected = method.name == widget.selectedMethod;
                        
                        return _buildPaymentMethodCard(method, isSelected);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(PaymentMethod method, bool isSelected) {
    return Material(
      color: isSelected
          ? method.color
          : AppPalette.inputBackground,
      borderRadius: BorderRadius.circular(16),
      elevation: isSelected ? 4 : 2,
      shadowColor: AppPalette.shadow,
      child: InkWell(
        onTap: () {
          widget.onMethodChanged(method.name);
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(16),
        splashColor: method.color.withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? method.color : AppPalette.inputBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected ? AppPalette.textOnPrimary : method.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  method.icon,
                  color: isSelected ? method.color : Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  method.name,
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppPalette.textOnPrimary
                        : AppPalette.textPrimary,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: AppPalette.textOnPrimary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  PaymentMethod? _getSelectedPaymentMethod() {
    return _paymentMethods.where((m) => m.name == widget.selectedMethod).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final selectedMethod = _getSelectedPaymentMethod();
    
    return InkWell(
      onTap: () => _showPaymentMethodBottomSheet(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Phương thức thanh toán',
          prefixIcon: selectedMethod != null
              ? Container(
                  margin: const EdgeInsets.all(8),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: selectedMethod.color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    selectedMethod.icon,
                    color: Colors.white,
                    size: 16,
                  ),
                )
              : const Icon(Icons.payment),
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          selectedMethod?.name ?? 'Chọn phương thức',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: selectedMethod != null 
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}
