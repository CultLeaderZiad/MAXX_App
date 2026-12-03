import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:maxx/core/theme/maxx_theme.dart';

class MaxxButton extends StatelessWidget {
  const MaxxButton({
    required this.title,
    required this.onPressed,
    this.variant = MaxxButtonVariant.primary,
    this.loading = false,
    this.enabled = true,
    super.key,
  });

  final String title;
  final VoidCallback? onPressed;
  final MaxxButtonVariant variant;
  final bool loading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    final locked = !enabled || loading || onPressed == null;
    final child = loading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(
            title.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: variant == MaxxButtonVariant.primary
                  ? colors.onBrand
                  : colors.textPrimary,
            ),
          );
    final decoration = switch (variant) {
      MaxxButtonVariant.primary => BoxDecoration(
        gradient: LinearGradient(colors: colors.goldGradient),
        borderRadius: BorderRadius.circular(MaxxRadius.md),
      ),
      MaxxButtonVariant.secondary => BoxDecoration(
        color: colors.bgElevated,
        borderRadius: BorderRadius.circular(MaxxRadius.md),
        border: Border.all(color: colors.border),
      ),
      MaxxButtonVariant.danger => BoxDecoration(
        color: colors.red,
        borderRadius: BorderRadius.circular(MaxxRadius.md),
      ),
      MaxxButtonVariant.ghost => const BoxDecoration(),
    };
    return Semantics(
      button: true,
      enabled: !locked,
      label: title,
      child: Opacity(
        opacity: locked ? 0.55 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: locked ? null : onPressed,
            borderRadius: BorderRadius.circular(MaxxRadius.md),
            child: Ink(
              height: 48,
              decoration: decoration,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

enum MaxxButtonVariant { primary, secondary, danger, ghost }

/// Centers page content on a tablet width. Phones keep the full width.
class MaxxFrame extends StatelessWidget {
  const MaxxFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: child,
      ),
    );
  }
}

class MaxxField extends StatelessWidget {
  const MaxxField({
    required this.label,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.keyboard = TextInputType.text,
    this.onToggleObscure,
    this.maxLength,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final TextInputType keyboard;
  final VoidCallback? onToggleObscure;
  final int? maxLength;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: 12,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboard,
          maxLength: maxLength,
          maxLines: obscure ? 1 : maxLines,
          style: TextStyle(color: colors.textPrimary),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: TextStyle(color: colors.textMuted),
            filled: true,
            fillColor: colors.bgInput,
            suffixIcon: onToggleObscure == null
                ? null
                : IconButton(
                    onPressed: onToggleObscure,
                    icon: Icon(
                      obscure ? Icons.visibility_off : Icons.visibility,
                      color: colors.textSecondary,
                    ),
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(MaxxRadius.md),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(MaxxRadius.md),
              borderSide: BorderSide(color: colors.gold),
            ),
          ),
        ),
      ],
    );
  }
}

class MaxxPage extends StatelessWidget {
  const MaxxPage({
    required this.body,
    this.title,
    this.fallback = '/home',
    this.actions = const [],
    this.showBack = true,
    this.onBack,
    super.key,
  });

  final Widget body;
  final String? title;
  final String fallback;
  final List<Widget> actions;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Scaffold(
      backgroundColor: colors.bgPrimary,
      appBar: title == null && !showBack
          ? null
          : AppBar(
              backgroundColor: colors.bgPrimary,
              foregroundColor: colors.textPrimary,
              elevation: 0,
              automaticallyImplyLeading: false,
              leading: showBack
                  ? Semantics(
                      button: true,
                      label: 'Back',
                      child: IconButton(
                        onPressed:
                            onBack ??
                            () => safeBack(context, fallback: fallback),
                        icon: const Icon(Icons.arrow_back),
                      ),
                    )
                  : null,
              title: title == null
                  ? null
                  : Text(
                      title!,
                      style: const TextStyle(
                        fontFamily: 'Cinzel',
                        fontSize: 18,
                      ),
                    ),
              actions: actions,
            ),
      body: MaxxFrame(child: body),
    );
  }
}

void safeBack(BuildContext context, {String fallback = '/home'}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.action, super.key});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: colors.gold,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.maxx.textSecondary),
        ),
      ),
    );
  }
}

class ErrorMessage extends StatelessWidget {
  const ErrorMessage({required this.message, this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, style: TextStyle(color: context.maxx.red)),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('RETRY')),
      ],
    );
  }
}

class LoadingSpinner extends StatelessWidget {
  const LoadingSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(color: context.maxx.gold),
    );
  }
}

class CaptainCard extends StatelessWidget {
  const CaptainCard({
    required this.child,
    this.title = 'Your gym bro says:',
    super.key,
  });

  final Widget child;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: colors.gold),
        borderRadius: BorderRadius.circular(MaxxRadius.md),
        color: colors.bgSurface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🎯 $title', style: TextStyle(color: colors.gold)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class TrialBanner extends StatelessWidget {
  const TrialBanner({required this.daysLeft, required this.plan, super.key});

  final int daysLeft;
  final String plan;

  @override
  Widget build(BuildContext context) {
    if (daysLeft <= 0) return const SizedBox.shrink();
    final colors = context.maxx;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.bgElevated,
        borderRadius: BorderRadius.circular(MaxxRadius.md),
        border: Border.all(color: colors.gold.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$daysLeft days left in your ${plan.toUpperCase()} Trial',
        style: TextStyle(color: colors.gold, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class XpToast extends StatelessWidget {
  const XpToast({required this.amount, super.key});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Text(
          '+$amount XP',
          style: TextStyle(
            color: context.maxx.gold,
            fontSize: 28,
            fontFamily: 'Cinzel',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class GoldProgress extends StatelessWidget {
  const GoldProgress({required this.value, super.key});

  final double value;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 8,
        backgroundColor: colors.border,
        color: colors.gold,
      ),
    );
  }
}

class BadgeChip extends StatelessWidget {
  const BadgeChip({required this.label, this.active = false, super.key});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? colors.gold.withValues(alpha: 0.15) : colors.bgElevated,
        borderRadius: BorderRadius.circular(MaxxRadius.pill),
        border: Border.all(color: active ? colors.gold : colors.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? colors.gold : colors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({
    required this.dark,
    required this.onPressed,
    super.key,
  });

  final bool dark;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        HapticFeedback.selectionClick();
        onPressed();
      },
      icon: Icon(dark ? Icons.dark_mode : Icons.light_mode),
      color: context.maxx.gold,
    );
  }
}

Future<void> showMaxxAlert(
  BuildContext context, {
  required String title,
  required String message,
  String action = 'OK',
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.maxx.bgSurface,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(action),
        ),
      ],
    ),
  );
}
