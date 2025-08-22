import 'package:coinkeeper/core/theme/app_palette.dart';
import 'package:coinkeeper/core/theme/app_spacing.dart';
import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomAmountInput extends StatefulWidget {
  const CustomAmountInput({
    super.key,
    required this.onAmountChanged,
    this.initialAmount,
    this.isExpense = true,
  });

  final Function(double?) onAmountChanged;
  final double? initialAmount;
  final bool isExpense;

  @override
  State<CustomAmountInput> createState() => _CustomAmountInputState();
}

class _CustomAmountInputState extends State<CustomAmountInput>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _colorController;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;

  String _displayAmount = '0';
  String _rawAmount = '';
  bool _hasDecimal = false;
  int _decimalPlaces = 0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeAmount();
  }

  void _setupAnimations() {
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _colorController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    _colorAnimation = ColorTween(
      begin: widget.isExpense ? AppPalette.danger : AppPalette.success,
      end: widget.isExpense ? AppPalette.danger.withOpacity(0.8) : AppPalette.success.withOpacity(0.8),
    ).animate(CurvedAnimation(
      parent: _colorController,
      curve: Curves.easeInOut,
    ));
  }

  void _initializeAmount() {
    if (widget.initialAmount != null && widget.initialAmount! > 0) {
      _rawAmount = widget.initialAmount!.toStringAsFixed(0);
      _updateDisplayAmount(shouldSetState: false);
    }
  }

  void _updateDisplayAmount({bool shouldSetState = true}) {
    if (_rawAmount.isEmpty) {
      _displayAmount = '0';
      // Always defer callback to avoid setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onAmountChanged(null);
        }
      });
      return;
    }

    String formatted = _rawAmount;

    // Add thousands separators
    if (formatted.length > 3) {
      final buffer = StringBuffer();
      int count = 0;
      for (int i = formatted.length - 1; i >= 0; i--) {
        buffer.write(formatted[i]);
        count++;
        if (count % 3 == 0 && i != 0) {
          buffer.write('.');
        }
      }
      formatted = buffer.toString().split('').reversed.join();
    }

    _displayAmount = formatted;

    // Parse and notify - always defer callback
    final amount = double.tryParse(_rawAmount);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onAmountChanged(amount);
      }
    });
  }



  void _onKeypadTap(String value) {
    HapticFeedback.lightImpact();
    _scaleController.forward().then((_) => _scaleController.reverse());

    if (value == 'clear') {
      _rawAmount = '';
      _hasDecimal = false;
      _decimalPlaces = 0;
    } else if (value == 'backspace') {
      if (_rawAmount.isNotEmpty) {
        if (_rawAmount.endsWith('.')) {
          _hasDecimal = false;
          _decimalPlaces = 0;
        } else if (_hasDecimal && _decimalPlaces > 0) {
          _decimalPlaces--;
        }
        _rawAmount = _rawAmount.substring(0, _rawAmount.length - 1);
      }
    } else if (value == '.') {
      if (!_hasDecimal && _rawAmount.isNotEmpty) {
        _rawAmount += '.';
        _hasDecimal = true;
      }
    } else {
      // Number input
      if (_hasDecimal && _decimalPlaces >= 2) return; // Max 2 decimal places
      
      if (_rawAmount == '0' && value != '.') {
        _rawAmount = value;
      } else {
        _rawAmount += value;
        if (_hasDecimal) _decimalPlaces++;
      }
    }

    setState(() {
      _updateDisplayAmount(shouldSetState: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Amount Display
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.isExpense
                  ? [AppPalette.danger.withOpacity(0.1), AppPalette.danger.withOpacity(0.05)]
                  : [AppPalette.success.withOpacity(0.1), AppPalette.success.withOpacity(0.05)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isExpense ? AppPalette.danger : AppPalette.success,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (widget.isExpense ? AppPalette.danger : AppPalette.success).withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                widget.isExpense ? 'Chi tiêu' : 'Thu nhập',
                style: AppTextStyles.caption(context).copyWith(
                  color: widget.isExpense ? AppPalette.danger : AppPalette.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Text(
                      '$_displayAmount VNĐ',
                      style: AppTextStyles.headlineLarge(context).copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: widget.isExpense ? AppPalette.danger : AppPalette.success,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Custom Keypad
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppPalette.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppPalette.inputBorder,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppPalette.shadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Row 1: 1, 2, 3
              Row(
                children: [
                  _buildKeypadButton('1'),
                  _buildKeypadButton('2'),
                  _buildKeypadButton('3'),
                ],
              ),
              const SizedBox(height: 12),
              // Row 2: 4, 5, 6
              Row(
                children: [
                  _buildKeypadButton('4'),
                  _buildKeypadButton('5'),
                  _buildKeypadButton('6'),
                ],
              ),
              const SizedBox(height: 12),
              // Row 3: 7, 8, 9
              Row(
                children: [
                  _buildKeypadButton('7'),
                  _buildKeypadButton('8'),
                  _buildKeypadButton('9'),
                ],
              ),
              const SizedBox(height: 12),
              // Row 4: ., 0, backspace
              Row(
                children: [
                  _buildKeypadButton('.', icon: Icons.circle, iconSize: 8),
                  _buildKeypadButton('0'),
                  _buildKeypadButton('backspace', icon: Icons.backspace_outlined),
                ],
              ),
              const SizedBox(height: 12),
              // Row 5: Clear button
              _buildKeypadButton(
                'clear',
                text: 'Xóa tất cả',
                isWide: true,
                color: AppPalette.buttonDanger,
                textColor: AppPalette.textOnPrimary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKeypadButton(
    String value, {
    IconData? icon,
    double? iconSize,
    String? text,
    bool isWide = false,
    Color? color,
    Color? textColor,
  }) {
    return Flexible(
      flex: isWide ? 3 : 1,
      fit: FlexFit.loose,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: color ?? AppPalette.inputBackground,
          borderRadius: BorderRadius.circular(12),
          elevation: 2,
          shadowColor: AppPalette.shadow,
          child: InkWell(
            onTap: () => _onKeypadTap(value),
            borderRadius: BorderRadius.circular(12),
            splashColor: AppPalette.primary.withOpacity(0.1),
            highlightColor: AppPalette.primary.withOpacity(0.05),
            child: Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppPalette.inputBorder,
                  width: 1,
                ),
              ),
              child: icon != null
                  ? Icon(
                      icon,
                      size: iconSize ?? 24,
                      color: textColor ?? AppPalette.textPrimary,
                    )
                  : Text(
                      text ?? value,
                      style: AppTextStyles.bodyLarge(context).copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: textColor ?? AppPalette.textPrimary,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _colorController.dispose();
    super.dispose();
  }
}
