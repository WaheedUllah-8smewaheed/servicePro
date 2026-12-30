import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/validators.dart';

class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.label,
    this.hint = '03001234567',
    this.errorText,
    this.onChanged,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String? label;
  final String hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTextStyles.labelLarge.copyWith(
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onChanged: onChanged,
            validator: Validators.phone,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: context.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              hintText: hint,
              errorText: errorText,
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🇵🇰 +92',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: context.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      height: AppSpacing.xl,
                      width: 1,
                      color: context.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
