import 'package:coinkeeper/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Centralized text styles for consistent typography across the app.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle appBarTitle(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.titleLarge ?? const TextStyle(fontSize: 20)).copyWith(
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    );
  }

  static TextStyle pageTitle(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.headlineMedium ?? const TextStyle(fontSize: 24)).copyWith(
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    );
  }

  static TextStyle sectionTitle(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.titleMedium ?? const TextStyle(fontSize: 18)).copyWith(
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    );
  }

  static TextStyle body(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.bodyMedium ?? const TextStyle(fontSize: 14)).copyWith(
      color: colors.onSurface,
    );
  }

  static TextStyle bodyMuted(BuildContext context) {
    final base = body(context);
    return base.copyWith(color: base.color?.withOpacity(0.65));
  }

  static TextStyle caption(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.bodySmall ?? const TextStyle(fontSize: 12)).copyWith(
      color: colors.onSurface.withOpacity(0.6),
    );
  }

  static TextStyle button(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.labelLarge ?? const TextStyle(fontSize: 14)).copyWith(
      fontWeight: FontWeight.w600,
      color: colors.onPrimary,
    );
  }

  static TextStyle amountIncome(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return (theme.titleMedium ?? const TextStyle(fontSize: 18)).copyWith(
      fontWeight: FontWeight.w700,
      color: AppPalette.success,
    );
  }

  static TextStyle amountExpense(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return (theme.titleMedium ?? const TextStyle(fontSize: 18)).copyWith(
      fontWeight: FontWeight.w700,
      color: AppPalette.danger,
    );
  }

  static TextStyle headlineLarge(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.headlineLarge ?? const TextStyle(fontSize: 32)).copyWith(
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    );
  }

  static TextStyle headlineSmall(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.headlineSmall ?? const TextStyle(fontSize: 20)).copyWith(
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    );
  }

  static TextStyle bodyLarge(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.bodyLarge ?? const TextStyle(fontSize: 16)).copyWith(
      color: colors.onSurface,
    );
  }

  static TextStyle bodyMedium(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return (theme.bodyMedium ?? const TextStyle(fontSize: 14)).copyWith(
      color: colors.onSurface,
    );
  }
}
