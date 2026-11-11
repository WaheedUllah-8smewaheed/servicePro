import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/image_picker_grid.dart';
import 'package:mobile/core/widgets/loading_view.dart';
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
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _preferredTimeController.dispose();
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    super.dispose();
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
        title: Text(context.l10n.jobCreateTitle),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
          child: categoriesAsync.when(
            loading: () => const LoadingView(),
            error: (err, _) => ErrorView(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () => ref.invalidate(categoriesListProvider),
            ),
            data: (categories) => SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Category Dropdown
                    Text(
                      context.l10n.jobCategoryLabel,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedCategoryId,
                      hint: Text(context.l10n.jobCategorySelect),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem<int>(
                              value: c.id,
                              child: Text(c.localizedName(langCode)),
                            ),
                          )
                          .toList(),
                      onChanged: isSubmitting
                          ? null
                          : (val) => setState(() => _selectedCategoryId = val),
                      validator: (val) =>
                          val == null ? context.l10n.commonRequired : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // City Filter + Area Dropdown
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.jobCityLabel,
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: context.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              DropdownButtonFormField<String?>(
                                initialValue: _selectedCity,
                                items: [
                                  DropdownMenuItem<String?>(
                                    value: null,
                                    child: Text(context.l10n.jobCityAll),
                                  ),
                                  const DropdownMenuItem<String?>(
                                    value: 'Islamabad',
                                    child: Text('Islamabad'),
                                  ),
                                  const DropdownMenuItem<String?>(
                                    value: 'Rawalpindi',
                                    child: Text('Rawalpindi'),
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
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.jobAreaLabel,
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: context.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              areasAsync.when(
                                loading: () => const LinearProgressIndicator(),
                                error: (err, _) => Text(
                                  err is Failure ? err.message : err.toString(),
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: context.colorScheme.error,
                                  ),
                                ),
                                data: (areas) => DropdownButtonFormField<int>(
                                  key: ValueKey(_selectedCity),
                                  initialValue:
                                      areas.any((a) => a.id == _selectedAreaId)
                                          ? _selectedAreaId
                                          : null,
                                  hint: Text(context.l10n.jobAreaSelect),
                                  items: areas
                                      .map(
                                        (a) => DropdownMenuItem<int>(
                                          value: a.id,
                                          child: Text(a.name),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: isSubmitting
                                      ? null
                                      : (val) =>
                                          setState(() => _selectedAreaId = val),
                                  validator: (val) => val == null
                                      ? context.l10n.commonRequired
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Title
                    AppTextField(
                      controller: _titleController,
                      label: context.l10n.jobTitleLabel,
                      hint: context.l10n.jobTitleHint,
                      enabled: !isSubmitting,
                      validator: (v) =>
                          Validators.required(v, context.l10n.jobTitleLabel),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Description
                    AppTextField(
                      controller: _descriptionController,
                      label: context.l10n.jobDescriptionLabel,
                      hint: context.l10n.jobDescriptionHint,
                      maxLines: 4,
                      minLines: 3,
                      enabled: !isSubmitting,
                      validator: (v) => Validators.required(
                          v, context.l10n.jobDescriptionLabel),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Address
                    AppTextField(
                      controller: _addressController,
                      label: context.l10n.jobAddressLabel,
                      hint: context.l10n.jobAddressHint,
                      enabled: !isSubmitting,
                      validator: (v) =>
                          Validators.required(v, context.l10n.jobAddressLabel),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Preferred Time
                    AppTextField(
                      controller: _preferredTimeController,
                      label:
                          '${context.l10n.jobPreferredTimeLabel} (${context.l10n.commonOptional})',
                      hint: context.l10n.jobPreferredTimeHint,
                      enabled: !isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Optional Budget Min / Max
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _budgetMinController,
                            label: context.l10n.jobBudgetMinLabel,
                            hint: '1000',
                            keyboardType: TextInputType.number,
                            enabled: !isSubmitting,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppTextField(
                            controller: _budgetMaxController,
                            label: context.l10n.jobBudgetMaxLabel,
                            hint: '2500',
                            keyboardType: TextInputType.number,
                            enabled: !isSubmitting,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Photos (up to 5)
                    Text(
                      context.l10n.jobPhotosLabel,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      context.l10n.jobPhotosHint,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ImagePickerGrid(
                      images: _pickedImages,
                      onImagesChanged: isSubmitting
                          ? (_) {}
                          : (imgs) => setState(() => _pickedImages = imgs),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Upload Progress
                    if (isSubmitting && submissionState.progress > 0) ...[
                      LinearProgressIndicator(
                        value: submissionState.progress,
                        color: context.colorScheme.primary,
                        backgroundColor:
                            context.colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        context.l10n.jobUploadingProgress(
                          (submissionState.progress * 100).round(),
                        ),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    AppButton(
                      text: context.l10n.jobPostBtn,
                      isLoading: isSubmitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
