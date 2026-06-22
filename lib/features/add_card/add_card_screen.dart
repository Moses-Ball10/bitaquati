import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../models/period.dart';
import '../../models/category.dart' as cat_model;
import '../../providers/periods_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/cards_provider.dart';

class AddCardScreen extends ConsumerStatefulWidget {
  final String? initialPeriodId;
  final String? initialCategoryId;

  const AddCardScreen({
    super.key,
    this.initialPeriodId,
    this.initialCategoryId,
  });

  @override
  ConsumerState<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends ConsumerState<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _frontController = TextEditingController();
  final _backController = TextEditingController();
  final _categoryNameController = TextEditingController();
  final _customPeriodNameController = TextEditingController();
  final _customIntervalController = TextEditingController();

  int _currentStep = 0;
  String? _selectedPeriodId;
  String? _selectedCategoryId;
  bool _creatingNewCategory = false;
  bool _creatingCustomPeriod = false;
  int _selectedColorIndex = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedPeriodId = widget.initialPeriodId;
    _selectedCategoryId = widget.initialCategoryId;
    if (_selectedPeriodId != null && _selectedCategoryId != null) {
      _currentStep = 2; // Skip straight to card details
    }
  }

  @override
  void dispose() {
    _frontController.dispose();
    _backController.dispose();
    _categoryNameController.dispose();
    _customPeriodNameController.dispose();
    _customIntervalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(S.addCard),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.1, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                )),
                child: child,
              ),
            );
          },
          child: _buildCurrentStep(isDark),
        ),
      ),
    );
  }

  Widget _buildCurrentStep(bool isDark) {
    switch (_currentStep) {
      case 0:
        return _buildPeriodStep(isDark);
      case 1:
        return _buildCategoryStep(isDark);
      case 2:
        return _buildCardStep(isDark);
      default:
        return const SizedBox.shrink();
    }
  }

  // ── Step 1: Select Period ──
  Widget _buildPeriodStep(bool isDark) {
    final periodsAsync = ref.watch(periodsStreamProvider);

    return KeyedSubtree(
      key: const ValueKey('period_step'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepIndicator(0),
            const SizedBox(height: 24),
            Text(
              S.selectPeriod,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            periodsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('${S.error}: $e'),
              data: (periods) {
                return Expanded(
                  child: ListView(
                    children: [
                      ...periods.map((period) {
                        final isSelected = _selectedPeriodId == period.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildPeriodTile(
                              period, isSelected, isDark),
                        );
                      }),
                      // Add custom period option
                      if (!_creatingCustomPeriod)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _creatingCustomPeriod = true);
                            },
                            icon: const Icon(Icons.add),
                            label: const Text(S.addCustomPeriod),
                          ),
                        ),
                      if (_creatingCustomPeriod)
                        _buildCustomPeriodForm(isDark),
                    ],
                  ),
                );
              },
            ),
            Row(
              children: [
                if (_selectedPeriodId != null)
                  _buildNextButton(() {
                    setState(() => _currentStep = 1);
                  }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodTile(Period period, bool isSelected, bool isDark) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedPeriodId = period.id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primaryContainerDark : AppColors.primaryContainer)
              : (isDark ? AppColors.cardSurfaceDark : AppColors.surfaceLight),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.primaryLight : AppColors.primary)
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: (isDark ? AppColors.primaryLight : AppColors.primary)
                    .withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark ? AppColors.primaryLight : AppColors.primary)
                    : (isDark
                        ? AppColors.primaryLight.withValues(alpha: 0.1)
                        : AppColors.primary.withValues(alpha: 0.1)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getPeriodIcon(period.intervalDays),
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.primaryLight : AppColors.primary),
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    period.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Text(
                    period.displayInterval,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: isDark ? AppColors.primaryLight : AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomPeriodForm(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardSurfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (isDark ? AppColors.primaryLight : AppColors.primary)
                .withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            TextFormField(
              controller: _customPeriodNameController,
              decoration: const InputDecoration(
                labelText: S.customPeriodName,
                hintText: 'مثال: كل ٣ أيام',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _customIntervalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: S.intervalDays,
                hintText: 'مثال: 3',
                suffixText: S.day,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() => _creatingCustomPeriod = false);
                  },
                  child: const Text(S.cancel),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _saveCustomPeriod,
                  child: const Text(S.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCustomPeriod() async {
    final name = _customPeriodNameController.text.trim();
    final interval = int.tryParse(_customIntervalController.text.trim());
    if (name.isEmpty || interval == null || interval < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(S.errorInvalidInterval)),
      );
      return;
    }

    final periodsNotifier = ref.read(periodsProvider.notifier);
    final newId = await periodsNotifier.addPeriod(
      name: name,
      intervalDays: interval,
    );

    setState(() {
      _selectedPeriodId = newId;
      _creatingCustomPeriod = false;
      _customPeriodNameController.clear();
      _customIntervalController.clear();
    });
  }

  // ── Step 2: Select / Create Category ──
  Widget _buildCategoryStep(bool isDark) {
    final catsAsync =
        ref.watch(categoriesStreamProvider(_selectedPeriodId!));

    return KeyedSubtree(
      key: const ValueKey('category_step'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepIndicator(1),
            const SizedBox(height: 24),
            Text(
              S.selectCategory,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            catsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('${S.error}: $e'),
              data: (categories) {
                return Expanded(
                  child: ListView(
                    children: [
                      ...categories.map((cat) {
                        final isSelected = _selectedCategoryId == cat.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildCategoryTile(cat, isSelected, isDark),
                        );
                      }),
                      if (!_creatingNewCategory)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _creatingNewCategory = true);
                            },
                            icon: const Icon(Icons.add),
                            label: const Text(S.createCategory),
                          ),
                        ),
                      if (_creatingNewCategory)
                        _buildNewCategoryForm(isDark),
                    ],
                  ),
                );
              },
            ),
            Row(
              children: [
                if (_selectedCategoryId != null)
                  _buildNextButton(() {
                    setState(() => _currentStep = 2);
                  }),
                const Spacer(),
                _buildBackButton(() => setState(() => _currentStep = 0)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTile(
      cat_model.Category cat, bool isSelected, bool isDark) {
    return GestureDetector(
      onTap: () => setState(() => _selectedCategoryId = cat.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? cat.colorValue.withValues(alpha: 0.15)
              : (isDark ? AppColors.cardSurfaceDark : AppColors.surfaceLight),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? cat.colorValue : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: cat.colorValue,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                cat.name,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text(
              '${cat.totalCards} ${S.card}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle, color: cat.colorValue, size: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNewCategoryForm(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardSurfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (isDark ? AppColors.primaryLight : AppColors.primary)
                .withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _categoryNameController,
              decoration: const InputDecoration(
                labelText: S.categoryName,
                hintText: 'مثال: مفردات إنجليزية',
              ),
            ),
            const SizedBox(height: 12),
            Text(S.categoryColor,
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                AppColors.categoryColors.length,
                (i) => GestureDetector(
                  onTap: () => setState(() => _selectedColorIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.categoryColors[i],
                      shape: BoxShape.circle,
                      border: _selectedColorIndex == i
                          ? Border.all(
                              color: isDark ? Colors.white : Colors.black87,
                              width: 3)
                          : null,
                      boxShadow: _selectedColorIndex == i
                          ? [
                              BoxShadow(
                                color: AppColors.categoryColors[i]
                                    .withValues(alpha: 0.5),
                                blurRadius: 8,
                              )
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() => _creatingNewCategory = false);
                  },
                  child: const Text(S.cancel),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _saveNewCategory,
                  child: const Text(S.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveNewCategory() async {
    final name = _categoryNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(S.errorFieldRequired)),
      );
      return;
    }

    final catNotifier = ref.read(categoriesProvider);
    final color = cat_model.Category.colorToHex(
        AppColors.categoryColors[_selectedColorIndex]);

    final newId = await catNotifier.addCategory(
      periodId: _selectedPeriodId!,
      name: name,
      color: color,
    );

    setState(() {
      _selectedCategoryId = newId;
      _creatingNewCategory = false;
      _categoryNameController.clear();
    });
  }

  // ── Step 3: Enter Card Content ──
  Widget _buildCardStep(bool isDark) {
    return KeyedSubtree(
      key: const ValueKey('card_step'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepIndicator(2),
            const SizedBox(height: 24),
            Text(
              S.addCard,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  // Front side
                  Text(S.frontSide,
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.cardSurfaceDark
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: _frontController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: S.frontHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? S.errorFieldRequired : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Back side
                  Text(S.backSide,
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.cardSurfaceDark
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: _backController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: S.backHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? S.errorFieldRequired : null,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _saving ? null : _saveCard,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check),
                  label: Text(_saving ? S.loading : S.save),
                ),
                const Spacer(),
                _buildBackButton(() => setState(() => _currentStep = 1)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final cardsNotifier = ref.read(cardsProvider);
      await cardsNotifier.addCard(
        periodId: _selectedPeriodId!,
        categoryId: _selectedCategoryId!,
        front: _frontController.text.trim(),
        back: _backController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(S.cardAdded),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${S.error}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildStepIndicator(int step) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final isActive = i == step;
        final isCompleted = i < step;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 4,
            decoration: BoxDecoration(
              color: isActive || isCompleted
                  ? (isDark ? AppColors.primaryLight : AppColors.primary)
                  : (isDark
                      ? AppColors.primaryLight.withValues(alpha: 0.15)
                      : AppColors.primary.withValues(alpha: 0.15)),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildNextButton(VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_back),
      label: const Text(S.next),
    );
  }

  Widget _buildBackButton(VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_forward),
      label: const Text(S.back),
    );
  }

  IconData _getPeriodIcon(int intervalDays) {
    if (intervalDays <= 1) return Icons.today;
    if (intervalDays <= 7) return Icons.view_week;
    if (intervalDays <= 30) return Icons.calendar_month;
    return Icons.date_range;
  }
}
