import 'package:flutter/material.dart';

class EnhancedBoxIcon extends StatefulWidget {
  const EnhancedBoxIcon({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color,
    this.tooltip,
    this.size = 40,
    this.borderRadius = 12,
    this.elevation = 0,
    this.gradient,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final String? tooltip;
  final double size;
  final double borderRadius;
  final double elevation;
  final Gradient? gradient;

  @override
  State<EnhancedBoxIcon> createState() => _EnhancedBoxIconState();
}

class _EnhancedBoxIconState extends State<EnhancedBoxIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _elevationAnimation = Tween<double>(
      begin: widget.elevation,
      end: widget.elevation + 2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  void _onTapCancel() {
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color baseColor = widget.color ?? theme.iconTheme.color ?? Colors.grey;
    final bool isDisabled = widget.onPressed == null;

    final Widget iconButton = AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              gradient: widget.gradient ??
                  LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      baseColor.withOpacity(isDisabled ? 0.05 : 0.1),
                      baseColor.withOpacity(isDisabled ? 0.02 : 0.05),
                    ],
                  ),
              border: Border.all(
                color: baseColor.withOpacity(isDisabled ? 0.1 : 0.2),
                width: 1,
              ),
              boxShadow: widget.elevation > 0
                  ? [
                      BoxShadow(
                        color: baseColor.withOpacity(0.15),
                        blurRadius: _elevationAnimation.value,
                        offset: Offset(0, _elevationAnimation.value / 2),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                onTap: isDisabled ? null : widget.onPressed,
                onTapDown: isDisabled ? null : _onTapDown,
                onTapUp: isDisabled ? null : _onTapUp,
                onTapCancel: isDisabled ? null : _onTapCancel,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      widget.icon,
                      color: baseColor.withOpacity(isDisabled ? 0.4 : 1.0),
                      size: widget.size * 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (widget.tooltip != null) {
      return Tooltip(
        message: widget.tooltip!,
        child: iconButton,
      );
    }

    return iconButton;
  }
}

// Specialized variants for common use cases
class PrimaryBoxIcon extends StatelessWidget {
  const PrimaryBoxIcon({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return EnhancedBoxIcon(
      icon: icon,
      onPressed: onPressed,
      tooltip: tooltip,
      size: size,
      color: Theme.of(context).colorScheme.primary,
      elevation: 2,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Theme.of(context).colorScheme.primary.withOpacity(0.15),
          Theme.of(context).colorScheme.primary.withOpacity(0.08),
        ],
      ),
    );
  }
}

class DangerBoxIcon extends StatelessWidget {
  const DangerBoxIcon({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return EnhancedBoxIcon(
      icon: icon,
      onPressed: onPressed,
      tooltip: tooltip,
      size: size,
      color: Colors.red,
      elevation: 2,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.red.withOpacity(0.15),
          Colors.red.withOpacity(0.08),
        ],
      ),
    );
  }
}

class SuccessBoxIcon extends StatelessWidget {
  const SuccessBoxIcon({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return EnhancedBoxIcon(
      icon: icon,
      onPressed: onPressed,
      tooltip: tooltip,
      size: size,
      color: Colors.green,
      elevation: 2,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.green.withOpacity(0.15),
          Colors.green.withOpacity(0.08),
        ],
      ),
    );
  }
}
