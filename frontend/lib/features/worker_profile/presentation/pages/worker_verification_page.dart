import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/presentation/providers/worker_profile_providers.dart';
import 'package:mobile/features/worker_profile/presentation/widgets/document_picker_tile.dart';
import 'package:mobile/features/worker_profile/presentation/widgets/verification_banner.dart';

class WorkerVerificationPage extends ConsumerStatefulWidget {
  const WorkerVerificationPage({super.key});

  @override
  ConsumerState<WorkerVerificationPage> createState() =>
      _WorkerVerificationPageState();
}

class _WorkerVerificationPageState
    extends ConsumerState<WorkerVerificationPage> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final _expController = TextEditingController();
  final _cnicController = TextEditingController();
  static const _cnicFormatter = CnicInputFormatter();

  bool _initialized = false;
  bool _isSaving = false;
  bool _isAvailable = true;
  Set<int> _selectedCategoryIds = {};
  Set<int> _selectedAreaIds = {};

  XFile? _profilePhoto;
  XFile? _cnicFront;
  XFile? _cnicBack;
  XFile? _businessPhoto;

  @override
  void dispose() {
    _bioController.dispose();
    _expController.dispose();
    _cnicController.dispose();
    super.dispose();
  }

  void _initFromProfile(WorkerProfileEntity profile) {
    if (_initialized) return;
    _initialized = true;
    _bioController.text = profile.bio;
    _expController.text = profile.experienceYears.toString();
    _cnicController.text = profile.cnicNumber;
    _isAvailable = profile.isAvailable;
    _selectedCategoryIds = profile.categories.map((e) => e.id).toSet();
    _selectedAreaIds = profile.areas.map((e) => e.id).toSet();
  }

  Future<void> _submit(WorkerProfileEntity profile) async {
    if (!_formKey.currentState!.validate()) return;

    final cnicChanged = _cnicController.text.trim() != profile.cnicNumber;
    final requiresNewCnicPhotos = profile.isRejected || cnicChanged;
    final hasCnicFront = _cnicFront != null ||
        (!requiresNewCnicPhotos && profile.cnicFrontUrl != null);
    final hasCnicBack =
        _cnicBack != null || (!requiresNewCnicPhotos && profile.cnicBackUrl != null);
    final hasBusinessPhoto = _businessPhoto != null ||
        (!profile.isRejected && profile.businessPhotoUrl != null);
    if (!hasCnicFront || !hasCnicBack || !hasBusinessPhoto) {
      context.showErrorSnackBar(
        context.l10n.workerVerificationDocumentsRequired,
      );
      return;
    }

    setState(() => _isSaving = true);

    final exp = int.tryParse(_expController.text.trim()) ?? 0;
    final result = await ref
        .read(myWorkerProfileControllerProvider.notifier)
        .updateProfile(
          bio: _bioController.text.trim(),
          experienceYears: exp,
          categoryIds: _selectedCategoryIds.toList(),
          areaIds: _selectedAreaIds.toList(),
          cnicNumber: _cnicController.text.trim(),
          isAvailable: _isAvailable,
          profilePhoto: _profilePhoto,
          cnicFront: _cnicFront,
          cnicBack: _cnicBack,
          businessPhoto: _businessPhoto,
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    switch (result) {
      case Success(:final data):
        if (data.isPending) {
          context.showSuccessSnackBar(
            context.l10n.workerVerificationSubmitted,
          );
          context.go(RouteNames.workerFeed);
        } else {
          context.showSuccessSnackBar(context.l10n.workerProfileSaved);
        }
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(myWorkerProfileControllerProvider);
    final categoriesAsync = ref.watch(categoriesListProvider);
    final areasAsync = ref.watch(areasListProvider());
    final langCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.verified_user_rounded,
              size: 34,
              iconSize: AppIconSizes.sm + 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(context.l10n.workerProfileTitle),
          ],
        ),
      ),
      body: AmbientBackdrop(
        child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
          child: profileAsync.when(
            loading: () => const LoadingView(),
            error: (err, _) => ErrorView(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () => ref
                  .read(myWorkerProfileControllerProvider.notifier)
                  .refresh(),
            ),
            data: (profile) {
              _initFromProfile(profile);
              if (profile.isPending && profile.hasVerificationDocuments) {
                return Padding(
                  padding: context.pagePadding,
                  child: VerificationBanner(profile: profile),
                );
              }
              return SingleChildScrollView(
                padding: context.pagePadding,
                child: FadeSlideIn(
                  index: 0,
                  child: Form(
                    key: _formKey,
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      AppCard(
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(context.l10n.workerAvailableToggle),
                          value: _isAvailable,
                          onChanged: _isSaving
                              ? null
                              : (val) => setState(() => _isAvailable = val),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DocumentPickerTile(
                        label: context.l10n.workerProfilePhoto,
                        pickedFile: _profilePhoto,
                        existingUrl: profile.profilePhotoUrl,
                        enabled: !_isSaving,
                        onPicked: (file) =>
                            setState(() => _profilePhoto = file),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: _bioController,
                        label: context.l10n.workerBio,
                        maxLines: 3,
                        minLines: 2,
                        enabled: !_isSaving,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _expController,
                        label: context.l10n.workerYearsExp,
                        keyboardType: TextInputType.number,
                        enabled: !_isSaving,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      categoriesAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (err, _) => Text(
                          err is Failure ? err.message : err.toString(),
                          style: AppTextStyles.bodySmall
                              .copyWith(color: context.colorScheme.error),
                        ),
                        data: (categories) => _buildMultiSelectDropdown(
                          label: context.l10n.workerCategoriesLabel,
                          hint: context.l10n.commonSelect,
                          options: categories
                              .map(
                                (cat) => DropdownMenuItem<int>(
                                  value: cat.id,
                                  child: Text(
                                    cat.localizedName(langCode),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          selectedItems: categories
                              .where((cat) => _selectedCategoryIds.contains(cat.id))
                              .map(
                                (cat) => InputChip(
                                  label: Text(cat.localizedName(langCode)),
                                  onDeleted: _isSaving
                                      ? null
                                      : () => setState(
                                            () => _selectedCategoryIds
                                                .remove(cat.id),
                                          ),
                                ),
                              )
                              .toList(),
                          onSelected: (id) =>
                              setState(() => _selectedCategoryIds.add(id)),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      areasAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (err, _) => Text(
                          err is Failure ? err.message : err.toString(),
                          style: AppTextStyles.bodySmall
                              .copyWith(color: context.colorScheme.error),
                        ),
                        data: (areas) => _buildMultiSelectDropdown(
                          label: context.l10n.workerAreasLabel,
                          hint: context.l10n.commonSelect,
                          options: areas
                              .map(
                                (area) => DropdownMenuItem<int>(
                                  value: area.id,
                                  child: Text(
                                    area.displayLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          selectedItems: areas
                              .where((area) => _selectedAreaIds.contains(area.id))
                              .map(
                                (area) => InputChip(
                                  label: Text(area.displayLabel),
                                  onDeleted: _isSaving
                                      ? null
                                      : () => setState(
                                            () => _selectedAreaIds.remove(area.id),
                                          ),
                                ),
                              )
                              .toList(),
                          onSelected: (id) =>
                              setState(() => _selectedAreaIds.add(id)),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // CNIC & Verification Docs
                      AppTextField(
                        controller: _cnicController,
                        label: context.l10n.workerCnicNumber,
                        hint: '37405-1234567-1',
                        keyboardType: TextInputType.number,
                        inputFormatters: const [_cnicFormatter],
                        enabled: !_isSaving,
                        validator: Validators.cnic,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DocumentPickerTile(
                        label: context.l10n.workerCnicFront,
                        pickedFile: _cnicFront,
                        existingUrl: profile.cnicFrontUrl,
                        enabled: !_isSaving,
                        onPicked: (file) =>
                            setState(() => _cnicFront = file),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DocumentPickerTile(
                        label: context.l10n.workerCnicBack,
                        pickedFile: _cnicBack,
                        existingUrl: profile.cnicBackUrl,
                        enabled: !_isSaving,
                        onPicked: (file) =>
                            setState(() => _cnicBack = file),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DocumentPickerTile(
                        label: context.l10n.workerBusinessPhoto,
                        pickedFile: _businessPhoto,
                        existingUrl: profile.businessPhotoUrl,
                        enabled: !_isSaving,
                        onPicked: (file) =>
                            setState(() => _businessPhoto = file),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppButton(
                        text: context.l10n.commonSave,
                        isLoading: _isSaving,
                        icon: const Icon(Icons.verified_user_rounded),
                        onPressed: () => _submit(profile),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
            },
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildMultiSelectDropdown({
    required String label,
    required String hint,
    required List<DropdownMenuItem<int>> options,
    required List<Widget> selectedItems,
    required ValueChanged<int> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: null,
              isExpanded: true,
              hint: Text(hint),
              items: options,
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value != null) onSelected(value);
                    },
            ),
          ),
        ),
        if (selectedItems.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: selectedItems,
          ),
        ],
      ],
    );
  }
}
