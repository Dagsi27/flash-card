import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/txt_preview_parser.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/category_dialog.dart';

class AddTxtScreen extends ConsumerStatefulWidget {
  const AddTxtScreen({super.key});

  @override
  ConsumerState<AddTxtScreen> createState() => _AddTxtScreenState();
}

class _AddTxtScreenState extends ConsumerState<AddTxtScreen> {
  bool _isManualMode = true;
  int? _selectedCategoryId;
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  final _txtContentController = TextEditingController();
  String? _selectedFileName;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    _txtContentController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateCategory() async {
    final name = await showCreateCategoryDialog(context);
    if (name == null || name.isEmpty) {
      return;
    }
    try {
      final created = await ref
          .read(appControllerProvider)
          .createCategory(name);
      if (mounted) {
        setState(() {
          _selectedCategoryId = created.id;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Utworzono kategorię „${created.name}”')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nie udało się utworzyć kategorii.')),
        );
      }
    }
  }

  Future<void> _handleSaveManualCard(int categoryId) async {
    final question = _questionController.text.trim();
    final answer = _answerController.text.trim();
    if (question.isEmpty || answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uzupełnij pytanie oraz odpowiedź.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref.read(appControllerProvider).addFlashcard(
            categoryId: categoryId,
            question: question,
            answer: answer,
          );
      _questionController.clear();
      _answerController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Zapisano fiszkę.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Błąd zapisu fiszki.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _pickTxtFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) {
      return;
    }
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      return;
    }
    final decoded = utf8.decode(bytes, allowMalformed: true);
    setState(() {
      _selectedFileName = file.name;
      _txtContentController.text = decoded;
    });
  }

  Future<void> _handleImportTxt(CategoryItem? defaultCategory) async {
    final content = _txtContentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wybierz plik .txt lub wklej zawartość do zaimportowania.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final count = await ref.read(appControllerProvider).importTxtContent(
            content: content,
            defaultCategoryId: defaultCategory?.id,
            defaultCategoryName: defaultCategory?.name,
          );
      _txtContentController.clear();
      setState(() => _selectedFileName = null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Zaimportowano $count fiszek.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nie znaleziono poprawnych fiszek w pliku TXT.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(appControllerProvider);
    final categories = ctrl.categories;

    final effectiveCategoryId = _selectedCategoryId != null &&
            categories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : (categories.isNotEmpty ? categories.first.id : null);

    final selectedCategory = categories
        .where((c) => c.id == effectiveCategoryId)
        .firstOrNull;

    final previewCards = TxtPreviewParser.parse(
      _txtContentController.text,
      defaultCategory: selectedCategory?.name ?? 'Ogólne',
    );

    return Column(
      children: [
        AppHeader(
          title: 'Nowe Fiszki',
          subtitle: 'Wprowadź ręcznie lub wgraj plik',
          studyStatus: ctrl.studyStatus,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SegmentedModeSwitch(
                        isManualMode: _isManualMode,
                        onChanged: (manual) => setState(() => _isManualMode = manual),
                      ),
                      const SizedBox(height: 20),
                      _CategoryDropdownField(
                        label: _isManualMode
                            ? 'Temat / Kategoria'
                            : 'Domyślna kategoria (gdy brak # Temat w pliku)',
                        categories: categories,
                        selectedCategoryId: effectiveCategoryId,
                        onChanged: (value) => setState(() => _selectedCategoryId = value),
                        onCreateNew: _handleCreateCategory,
                      ),
                      const SizedBox(height: 16),
                      if (_isManualMode) ...[
                        _LabeledInput(
                          label: 'Pytanie (Przód fiszki)',
                          requiredLabel: 'Wymagane',
                          controller: _questionController,
                          hintText: 'Wpisz pytanie, słówko lub pojęcie...',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),
                        _LabeledInput(
                          label: 'Odpowiedź (Tył fiszki)',
                          requiredLabel: 'Wymagane',
                          controller: _answerController,
                          hintText: 'Wpisz definicję, tłumaczenie lub wyjaśnienie...',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isSubmitting || effectiveCategoryId == null
                              ? null
                              : () => _handleSaveManualCard(effectiveCategoryId),
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: const Text('Zapisz i dodaj kolejną'),
                        ),
                      ] else ...[
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: _pickTxtFile,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.outlineVariant,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.cloud_upload_outlined,
                                    size: 30,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _selectedFileName ?? 'Wybierz plik .txt',
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Aplikacja automatycznie rozpozna Temat, Pytania i Odpowiedzi.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppColors.surface,
                                    foregroundColor: AppColors.onSurface,
                                    side: const BorderSide(color: AppColors.outlineVariant),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _pickTxtFile,
                                  child: const Text('Przeglądaj pliki'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _LabeledInput(
                          label: 'Zawartość TXT (możesz też wkleić lub edytować)',
                          requiredLabel: 'Rozpoznano: ${previewCards.length}',
                          controller: _txtContentController,
                          hintText:
                              '# Temat: Niemiecki A1\nGuten Morgen ; Dzień dobry\nDanke schön ; Dziękuję bardzo',
                          maxLines: 5,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Prosty format pliku TXT',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: AppColors.primary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Możesz oddzielać pytania od odpowiedzi średnikiem lub myślnikiem:',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.onSurface,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.outlineVariant.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: const Text(
                                  '# Temat: Niemiecki A1\n'
                                  'Guten Morgen ; Dzień dobry\n'
                                  'Danke schön ; Dziękuję bardzo\n'
                                  'Auf Wiedersehen ; Do widzenia',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12.5,
                                    height: 1.45,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isSubmitting
                              ? null
                              : () => _handleImportTxt(selectedCategory),
                          icon: const Icon(Icons.upload_file_rounded, size: 20),
                          label: const Text('Zaimportuj fiszki z pliku'),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.only(top: 16),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: AppColors.outlineVariant.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Ostatnio dodane (${ctrl.recentlyAdded.length})',
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                if (selectedCategory != null)
                                  Text(
                                    'Zestaw: ${selectedCategory.name}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            for (final card in ctrl.recentlyAdded) ...[
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.outlineVariant.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            card.question,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.labelMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${card.categoryName} • ${card.answer}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: AppColors.success,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SegmentedModeSwitch extends StatelessWidget {
  final bool isManualMode;
  final ValueChanged<bool> onChanged;

  const _SegmentedModeSwitch({
    required this.isManualMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: 'Wpisz ręcznie',
              active: isManualMode,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: 'Wgraj plik .txt',
              active: !isManualMode,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: active ? AppColors.primary : AppColors.outline,
              ),
        ),
      ),
    );
  }
}

class _CategoryDropdownField extends StatelessWidget {
  final String label;
  final List<CategoryItem> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onChanged;
  final VoidCallback onCreateNew;

  const _CategoryDropdownField({
    required this.label,
    required this.categories,
    required this.selectedCategoryId,
    required this.onChanged,
    required this.onCreateNew,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onCreateNew,
              icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
              label: const Text('+ Nowa kategoria'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<int>(
          value: selectedCategoryId,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceContainerLow,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outlineVariant),
            ),
          ),
          items: [
            for (final category in categories)
              DropdownMenuItem<int>(
                value: category.id,
                child: Text('${category.name} (${category.flashcardCount})'),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _LabeledInput extends StatelessWidget {
  final String label;
  final String requiredLabel;
  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const _LabeledInput({
    required this.label,
    required this.requiredLabel,
    required this.controller,
    required this.hintText,
    required this.maxLines,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            Text(requiredLabel, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor: AppColors.surfaceContainerLow,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
