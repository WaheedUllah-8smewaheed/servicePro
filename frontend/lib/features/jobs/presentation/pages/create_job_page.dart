import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile/core/widgets/service_hero.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/image_picker_grid.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/features/catalog/domain/entities/area_entity.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';

class CreateJobPage extends ConsumerStatefulWidget {
  const CreateJobPage({
    super.key,
    this.initialCategoryId,
  });

  final int? initialCategoryId;

  @override
  ConsumerState<CreateJobPage> createState() => _CreateJobPageState();
}

class _CreateJobPageState extends ConsumerState<CreateJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _preferredTimeController = TextEditingController();
  final _budgetMinController = TextEditingController();
  final _budgetMaxController = TextEditingController();

  int? _selectedCategoryId;
  int? _selectedAreaId;
  String? _selectedCity;
  List<XFile> _pickedImages = [];

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
    for (final c in [
      _titleController,
      _descriptionController,
      _addressController,
      _preferredTimeController,
      _budgetMinController,
      _budgetMaxController,
    ]) {
      c.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _descriptionController,
      _addressController,
      _preferredTimeController,
      _budgetMinController,
      _budgetMaxController,
    ]) {
      c.removeListener(_onFieldChanged);
      c.dispose();
    }
    super.dispose();
  }

  int get _completedSteps {
    var count = 0;
    if (_selectedCategoryId != null && _selectedAreaId != null) count++;
    if (_titleController.text.trim().isNotEmpty &&
        _descriptionController.text.trim().isNotEmpty &&
        _addressController.text.trim().isNotEmpty) {
      count++;
    }
    if (_preferredTimeController.text.trim().isNotEmpty ||
        _budgetMinController.text.trim().isNotEmpty ||
        _budgetMaxController.text.trim().isNotEmpty) {
      count++;
    }
    if (_pickedImages.isNotEmpty) count++;
    return count;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null || _selectedAreaId == null) {
      context.showErrorSnackBar(context.l10n.jobCategorySelect);
      return;
    }

    final budgetMin = _budgetMinController.text.trim().isNotEmpty
        ? double.tryParse(_budgetMinController.text.trim())
        : null;
    final budgetMax = _budgetMaxController.text.trim().isNotEmpty
        ? double.tryParse(_budgetMaxController.text.trim())
        : null;

    final result = await ref.read(createJobControllerProvider.notifier).submit(
          categoryId: _selectedCategoryId!,
          areaId: _selectedAreaId!,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          addressText: _addressController.text.trim(),
          preferredTime: _preferredTimeController.text.trim(),
          budgetMin: budgetMin,
          budgetMax: budgetMax,
          pickedImages: _pickedImages,
        );

    if (!mounted) return;

    switch (result) {
      case Success(:final data):
        context.showSuccessSnackBar(context.l10n.jobPostingSuccess);
        context.go('/customer/jobs/${data.id}');
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesListProvider);
    final areasAsync = ref.watch(areasListProvider(city: _selectedCity));
    final submissionState = ref.watch(createJobControllerProvider);
    final isSubmitting = submissionState.isSubmitting;
    final langCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.post_add_rounded,
              size: 36,
              iconSize: AppIconSizes.md,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                context.l10n.jobCreateTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: TweenAnimationBuilder<double>(
            duration: AppMotion.duration(context, AppMotion.normal),
            curve: AppMotion.standard,
            tween: Tween<double>(
              begin: 0,
              end: (_completedSteps / 4).clamp(0.08, 1.0),
            ),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 3,
              backgroundColor: context.appColors.border,
              valueColor:
                  AlwaysStoppedAnimation<Color>(context.colorScheme.primary),
            ),
          ),
        ),
      ),
      body: AmbientBackdrop(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.maxWebWidth),
            child: categoriesAsync.when(
              loading: () => const LoadingView(),
              error: (err, _) => ErrorView(
                message: err is Failure ? err.message : err.toString(),
                onRetry: () => ref.invalidate(categoriesListProvider),
              ),
              data: (categories) {
                final areas = areasAsync.valueOrNull ?? const <AreaEntity>[];
                final selectedCategory = categories
                    .where((c) => c.id == _selectedCategoryId)
                    .firstOrNull;
                final selectedArea =
                    areas.where((a) => a.id == _selectedAreaId).firstOrNull;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 920;

                    final formSections = Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Hero Header Banner
                          FadeSlideIn(
                            index: 0,
                            child: GradientHeroBanner(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        GlassPill(
                                          icon: Icons.bolt_rounded,
                                          label: context.l10n
                                              .jobProgress(_completedSteps),
                                        ),
                                        const SizedBox(height: AppSpacing.md),
                                        Text(
                                          context.l10n.jobFormTitle,
                                          style: AppTextStyles.headlineLarge
                                              .copyWith(
                                            color:
                                                context.colorScheme.onPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          context.l10n.jobFormHint,
                                          style:
                                              AppTextStyles.bodyMedium.copyWith(
                                            color: context.colorScheme.onPrimary
                                                .withValues(alpha: 0.88),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (constraints.maxWidth >= 560) ...[
                                    const SizedBox(width: AppSpacing.lg),
                                    Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: context.colorScheme.onPrimary
                                            .withValues(alpha: 0.16),
                                        borderRadius: AppRadius.roundedXl,
                                        border: Border.all(
                                          color: context.colorScheme.onPrimary
                                              .withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Icon(
                                        selectedCategory != null
                                            ? _iconForSlug(
                                                selectedCategory.slug)
                                            : Icons.handyman_rounded,
                                        size: 36,
                                        color: context.colorScheme.onPrimary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Step 1: Service Category & Location
                          FadeSlideIn(
                            index: 1,
                            child: _FormSectionCard(
                              stepNumber: '1',
                              title: context.l10n.jobCategoryLabel,
                              subtitle: context.l10n.jobCategorySelect,
                              icon: Icons.category_rounded,
                              isComplete: _selectedCategoryId != null &&
                                  _selectedAreaId != null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.sm,
                                    children: categories.map((cat) {
                                      final selected =
                                          _selectedCategoryId == cat.id;
                                      return _CategoryPillOption(
                                        category: cat,
                                        langCode: langCode,
                                        selected: selected,
                                        enabled: !isSubmitting,
                                        onTap: () => setState(
                                            () => _selectedCategoryId = cat.id),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  LayoutBuilder(
                                    builder: (context, fieldConstraints) {
                                      final stackLocation =
                                          context.isNarrowPhone ||
                                              fieldConstraints.maxWidth < 420;
                                      final cityCol = Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            context.l10n.jobCityLabel,
                                            style: AppTextStyles.labelLarge
                                                .copyWith(
                                              color:
                                                  context.colorScheme.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          DropdownButtonFormField<String?>(
                                            initialValue: _selectedCity,
                                            isExpanded: true,
                                            decoration: const InputDecoration(
                                              prefixIcon: Icon(
                                                Icons.location_city_rounded,
                                                size: AppIconSizes.md,
                                              ),
                                            ),
                                            items: [
                                              DropdownMenuItem<String?>(
                                                value: null,
                                                child: Text(
                                                  context.l10n.jobCityAll,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const DropdownMenuItem<String?>(
                                                value: 'Islamabad',
                                                child: Text(
                                                  'Islamabad',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const DropdownMenuItem<String?>(
                                                value: 'Rawalpindi',
                                                child: Text(
                                                  'Rawalpindi',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                            onChanged: isSubmitting
                                                ? null
                                                : (val) => setState(() {
                                                      _selectedCity = val;
                                                      _selectedAreaId = null;
                                                    }),
                                          ),
                                        ],
                                      );

                                      final areaCol = Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            context.l10n.jobAreaLabel,
                                            style: AppTextStyles.labelLarge
                                                .copyWith(
                                              color:
                                                  context.colorScheme.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          areasAsync.when(
                                            loading: () => const Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: AppSpacing.lg),
                                              child: LinearProgressIndicator(),
                                            ),
                                            error: (err, _) => Text(
                                              err is Failure
                                                  ? err.message
                                                  : err.toString(),
                                              style: AppTextStyles.bodySmall
                                                  .copyWith(
                                                color:
                                                    context.colorScheme.error,
                                              ),
                                            ),
                                            data: (list) =>
                                                DropdownButtonFormField<int>(
                                              key: ValueKey(_selectedCity),
                                              isExpanded: true,
                                              initialValue: list.any((a) =>
                                                      a.id == _selectedAreaId)
                                                  ? _selectedAreaId
                                                  : null,
                                              decoration: const InputDecoration(
                                                prefixIcon: Icon(
                                                  Icons.place_outlined,
                                                  size: AppIconSizes.md,
                                                ),
                                              ),
                                              hint: Text(
                                                context.l10n.jobAreaSelect,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              items: list
                                                  .map(
                                                    (a) =>
                                                        DropdownMenuItem<int>(
                                                      value: a.id,
                                                      child: Text(
                                                        a.name,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  )
                                                  .toList(),
                                              onChanged: isSubmitting
                                                  ? null
                                                  : (val) => setState(() =>
                                                      _selectedAreaId = val),
                                              validator: (val) => val == null
                                                  ? context.l10n.commonRequired
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      );

                                      if (stackLocation) {
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            cityCol,
                                            const SizedBox(
                                                height: AppSpacing.lg),
                                            areaCol,
                                          ],
                                        );
                                      }

                                      return Row(
                                        children: [
                                          Expanded(flex: 2, child: cityCol),
                                          const SizedBox(width: AppSpacing.md),
                                          Expanded(flex: 3, child: areaCol),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Step 2: Job Details
                          FadeSlideIn(
                            index: 2,
                            child: _FormSectionCard(
                              stepNumber: '2',
                              title: context.l10n.jobDescriptionLabel,
                              subtitle: context.l10n.jobTitleHint,
                              icon: Icons.edit_note_rounded,
                              isComplete:
                                  _titleController.text.trim().isNotEmpty &&
                                      _descriptionController.text
                                          .trim()
                                          .isNotEmpty &&
                                      _addressController.text.trim().isNotEmpty,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AppTextField(
                                    controller: _titleController,
                                    label: context.l10n.jobTitleLabel,
                                    hint: context.l10n.jobTitleHint,
                                    prefixIcon: const Icon(Icons.title_rounded),
                                    enabled: !isSubmitting,
                                    validator: (v) => Validators.required(
                                      v,
                                      context.l10n.jobTitleLabel,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppTextField(
                                    controller: _descriptionController,
                                    label: context.l10n.jobDescriptionLabel,
                                    hint: context.l10n.jobDescriptionHint,
                                    prefixIcon:
                                        const Icon(Icons.description_outlined),
                                    maxLines: 4,
                                    minLines: 3,
                                    enabled: !isSubmitting,
                                    validator: (v) => Validators.required(
                                      v,
                                      context.l10n.jobDescriptionLabel,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppTextField(
                                    controller: _addressController,
                                    label: context.l10n.jobAddressLabel,
                                    hint: context.l10n.jobAddressHint,
                                    prefixIcon: const Icon(Icons.home_outlined),
                                    enabled: !isSubmitting,
                                    validator: (v) => Validators.required(
                                      v,
                                      context.l10n.jobAddressLabel,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Step 3: Schedule & Budget
                          FadeSlideIn(
                            index: 3,
                            child: _FormSectionCard(
                              stepNumber: '3',
                              title: context.l10n.jobTimingBudget,
                              subtitle: context.l10n.commonOptional,
                              icon: Icons.payments_outlined,
                              isComplete: _preferredTimeController.text
                                      .trim()
                                      .isNotEmpty ||
                                  _budgetMinController.text.trim().isNotEmpty ||
                                  _budgetMaxController.text.trim().isNotEmpty,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AppTextField(
                                    controller: _preferredTimeController,
                                    label:
                                        '${context.l10n.jobPreferredTimeLabel} (${context.l10n.commonOptional})',
                                    hint: context.l10n.jobPreferredTimeHint,
                                    prefixIcon:
                                        const Icon(Icons.schedule_rounded),
                                    enabled: !isSubmitting,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  LayoutBuilder(
                                    builder: (context, budgetConstraints) {
                                      final minField = AppTextField(
                                        controller: _budgetMinController,
                                        label: context.l10n.jobBudgetMinLabel,
                                        hint: '1000',
                                        prefixIcon: const Icon(
                                            Icons.trending_down_rounded),
                                        keyboardType: TextInputType.number,
                                        enabled: !isSubmitting,
                                      );
                                      final maxField = AppTextField(
                                        controller: _budgetMaxController,
                                        label: context.l10n.jobBudgetMaxLabel,
                                        hint: '2500',
                                        prefixIcon: const Icon(
                                            Icons.trending_up_rounded),
                                        keyboardType: TextInputType.number,
                                        enabled: !isSubmitting,
                                      );
                                      if (context.isNarrowPhone ||
                                          budgetConstraints.maxWidth < 380) {
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            minField,
                                            const SizedBox(
                                                height: AppSpacing.lg),
                                            maxField,
                                          ],
                                        );
                                      }
                                      return Row(
                                        children: [
                                          Expanded(child: minField),
                                          const SizedBox(width: AppSpacing.md),
                                          Expanded(child: maxField),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Step 4: Photos
                          FadeSlideIn(
                            index: 4,
                            child: _FormSectionCard(
                              stepNumber: '4',
                              title: context.l10n.jobPhotosLabel,
                              subtitle: context.l10n.jobPhotosHint,
                              icon: Icons.photo_library_outlined,
                              isComplete: _pickedImages.isNotEmpty,
                              child: ImagePickerGrid(
                                images: _pickedImages,
                                onImagesChanged: isSubmitting
                                    ? (_) {}
                                    : (imgs) =>
                                        setState(() => _pickedImages = imgs),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          if (isSubmitting && submissionState.progress > 0) ...[
                            AppCard(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: AppRadius.roundedFull,
                                    child: LinearProgressIndicator(
                                      value: submissionState.progress,
                                      minHeight: 8,
                                      color: context.colorScheme.primary,
                                      backgroundColor: context
                                          .colorScheme.surfaceContainerHighest,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    context.l10n.jobUploadingProgress(
                                      (submissionState.progress * 100).round(),
                                    ),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: context.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],

                          if (!isWide)
                            FadeSlideIn(
                              index: 5,
                              child: AppButton(
                                text: context.l10n.jobPostBtn,
                                isLoading: isSubmitting,
                                icon: const Icon(Icons.rocket_launch_rounded),
                                onPressed: _submit,
                              ),
                            ),
                          const SizedBox(height: AppSpacing.xxl),
                        ],
                      ),
                    );

                    final previewSidebar = FadeSlideIn(
                      index: 2,
                      child: _LiveJobPreviewCard(
                        category: selectedCategory,
                        area: selectedArea,
                        city: _selectedCity,
                        langCode: langCode,
                        title: _titleController.text.trim(),
                        description: _descriptionController.text.trim(),
                        address: _addressController.text.trim(),
                        preferredTime: _preferredTimeController.text.trim(),
                        budgetMin: _budgetMinController.text.trim(),
                        budgetMax: _budgetMaxController.text.trim(),
                        images: _pickedImages,
                        completedSteps: _completedSteps,
                        isSubmitting: isSubmitting,
                        onSubmit: _submit,
                      ),
                    );

                    return SingleChildScrollView(
                      padding: context.pagePadding,
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 7, child: formSections),
                                const SizedBox(width: AppSpacing.xxl),
                                Expanded(flex: 4, child: previewSidebar),
                              ],
                            )
                          : formSections,
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isComplete,
    required this.child,
  });

  final String stepNumber;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isComplete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      borderColor:
          isComplete ? colorScheme.primary.withValues(alpha: 0.35) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: AppMotion.duration(context, AppMotion.fast),
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: isComplete
                      ? appColors.successGradient
                      : appColors.primaryGradient,
                  borderRadius: AppRadius.roundedMd,
                  boxShadow: isComplete
                      ? AppColors.successGlow
                      : appColors.primaryGlow,
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: AppMotion.duration(context, AppMotion.fast),
                    child: isComplete
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey('done'),
                            size: AppIconSizes.md,
                            color: colorScheme.onPrimary,
                          )
                        : Text(
                            stepNumber,
                            key: const ValueKey('num'),
                            style: AppTextStyles.titleMedium.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                icon,
                size: AppIconSizes.md,
                color: colorScheme.primary.withValues(alpha: 0.6),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(color: appColors.border),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}

class _CategoryPillOption extends StatelessWidget {
  const _CategoryPillOption({
    required this.category,
    required this.langCode,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final CategoryEntity category;
  final String langCode;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final catColor = AppColors.categoryColor(category.slug, isDark: isDark);
    final catTint = AppColors.categoryTint(category.slug, isDark: isDark);
    final duration = AppMotion.duration(context, AppMotion.fast);

    return InteractiveScale(
      onTap: enabled ? onTap : null,
      enabled: enabled,
      hoverScale: 1.03,
      pressScale: 0.96,
      hoverOffsetY: -1.5,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: AppRadius.roundedLg,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.standard,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 2,
          ),
          decoration: BoxDecoration(
            color: selected ? catColor : catTint,
            borderRadius: AppRadius.roundedLg,
            border: Border.all(
              color: selected ? catColor : catColor.withValues(alpha: 0.25),
              width: selected ? 1.5 : 1.0,
            ),
            boxShadow: selected ? AppColors.coloredShadow(catColor) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _iconForSlug(category.slug),
                size: AppIconSizes.md,
                color: selected ? context.colorScheme.onPrimary : catColor,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                category.localizedName(langCode),
                style: AppTextStyles.labelLarge.copyWith(
                  color: selected
                      ? context.colorScheme.onPrimary
                      : context.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveJobPreviewCard extends StatelessWidget {
  const _LiveJobPreviewCard({
    required this.category,
    required this.area,
    required this.city,
    required this.langCode,
    required this.title,
    required this.description,
    required this.address,
    required this.preferredTime,
    required this.budgetMin,
    required this.budgetMax,
    required this.images,
    required this.completedSteps,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final CategoryEntity? category;
  final AreaEntity? area;
  final String? city;
  final String langCode;
  final String title;
  final String description;
  final String address;
  final String preferredTime;
  final String budgetMin;
  final String budgetMax;
  final List<XFile> images;
  final int completedSteps;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final catColor = category != null
        ? AppColors.categoryColor(category!.slug, isDark: isDark)
        : colorScheme.primary;
    final catTint = category != null
        ? AppColors.categoryTint(category!.slug, isDark: isDark)
        : colorScheme.primaryContainer;

    final minVal = double.tryParse(budgetMin);
    final maxVal = double.tryParse(budgetMax);
    final budgetText = (minVal != null && maxVal != null)
        ? '${Formatters.pkr(minVal)} - ${Formatters.pkr(maxVal)}'
        : minVal != null
            ? Formatters.pkr(minVal)
            : maxVal != null
                ? Formatters.pkr(maxVal)
                : context.l10n.jobOpenBudget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: AppIconSizes.md,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        context.l10n.jobPreview,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: catTint,
                      borderRadius: AppRadius.roundedFull,
                    ),
                    child: Text(
                      category?.localizedName(langCode) ??
                          context.l10n.jobCategorySelect,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: catColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox.square(
                      dimension: 54,
                      child: ClipRRect(
                        borderRadius: AppRadius.roundedMd,
                        child: TradePhoto(
                            slug: category?.slug ?? '',
                            fallback: GradientIconBadge(
                              icon: category != null
                                  ? _iconForSlug(category!.slug)
                                  : Icons.handyman_rounded,
                              backgroundColor: catTint,
                              iconColor: catColor,
                              size: 54,
                              iconSize: AppIconSizes.lg,
                            )),
                      )),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.isEmpty ? context.l10n.jobPreviewTitle : title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge.copyWith(
                            color: title.isEmpty
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          area != null
                              ? area!.displayLabel
                              : (city ?? context.l10n.jobPreviewLocation),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Divider(color: appColors.border),
              const SizedBox(height: AppSpacing.md),
              _PreviewMetaRow(
                icon: Icons.payments_outlined,
                label: 'Budget',
                value: budgetText,
                accent: colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.sm),
              _PreviewMetaRow(
                icon: Icons.schedule_rounded,
                label: context.l10n.jobPreferredTimeLabel,
                value: preferredTime.isEmpty
                    ? context.l10n.jobFlexible
                    : preferredTime,
              ),
              const SizedBox(height: AppSpacing.sm),
              _PreviewMetaRow(
                icon: Icons.home_outlined,
                label: context.l10n.jobAddressLabel,
                value: address.isEmpty ? context.l10n.jobAddressHint : address,
              ),
              if (images.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: images.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (context, index) => ClipRRect(
                      borderRadius: AppRadius.roundedSm,
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: kIsWeb
                            ? Image.network(images[index].path,
                                fit: BoxFit.cover)
                            : Image.file(File(images[index].path),
                                fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                text: context.l10n.jobPostBtn,
                isLoading: isSubmitting,
                icon: const Icon(Icons.rocket_launch_rounded),
                onPressed: onSubmit,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.4),
          borderColor: colorScheme.primary.withValues(alpha: 0.2),
          elevated: false,
          child: Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: AppIconSizes.lg,
                color: colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.jobProgress(completedSteps),
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      context.l10n.jobAfterPost,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreviewMetaRow extends StatelessWidget {
  const _PreviewMetaRow({
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: AppIconSizes.sm,
          color: accent ?? context.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '$label:',
          style: AppTextStyles.labelSmall.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMedium.copyWith(
              color: accent ?? context.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

IconData _iconForSlug(String slug) {
  return switch (slug.toLowerCase()) {
    'plumber' => Icons.plumbing_rounded,
    'electrician' => Icons.electrical_services_rounded,
    'ac-technician' => Icons.ac_unit_rounded,
    'cleaner' => Icons.cleaning_services_rounded,
    'carpenter' => Icons.carpenter_rounded,
    'painter' => Icons.format_paint_rounded,
    _ => Icons.handyman_rounded,
  };
}
