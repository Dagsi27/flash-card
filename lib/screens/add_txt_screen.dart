import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/txt_preview_parser.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/add_txt/category_selector_field.dart';
import '../widgets/add_txt/labeled_text_field.dart';
import '../widgets/add_txt/mode_segmented_switch.dart';
import '../widgets/add_txt/recently_added_list.dart';
import '../widgets/add_txt/txt_dropzone_card.dart';
import '../widgets/add_txt/txt_format_helper_card.dart';
import '../widgets/common/app_header.dart';
import '../widgets/common/category_dialog.dart';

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
      final created =
          await ref.read(appControllerProvider).createCategory(name);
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
          content: Text(
            'Wybierz plik .txt lub wklej zawartość do zaimportowania.',
          ),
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

    final selectedCategory =
        categories.where((c) => c.id == effectiveCategoryId).firstOrNull;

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
                      ModeSegmentedSwitch(
                        isManualMode: _isManualMode,
                        onChanged: (manual) =>
                            setState(() => _isManualMode = manual),
                      ),
                      const SizedBox(height: 20),
                      CategorySelectorField(
                        label: _isManualMode
                            ? 'Temat / Kategoria'
                            : 'Domyślna kategoria (gdy brak # Temat w pliku)',
                        categories: categories,
                        selectedCategoryId: effectiveCategoryId,
                        onChanged: (value) =>
                            setState(() => _selectedCategoryId = value),
                        onCreateNew: _handleCreateCategory,
                      ),
                      const SizedBox(height: 16),
                      if (_isManualMode) ...[
                        LabeledTextField(
                          label: 'Pytanie (Przód fiszki)',
                          requiredLabel: 'Wymagane',
                          controller: _questionController,
                          hintText: 'Wpisz pytanie, słówko lub pojęcie...',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),
                        LabeledTextField(
                          label: 'Odpowiedź (Tył fiszki)',
                          requiredLabel: 'Wymagane',
                          controller: _answerController,
                          hintText:
                              'Wpisz definicję, tłumaczenie lub wyjaśnienie...',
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
                        TxtDropzoneCard(
                          selectedFileName: _selectedFileName,
                          onPickFile: _pickTxtFile,
                        ),
                        const SizedBox(height: 14),
                        LabeledTextField(
                          label: 'Zawartość TXT (możesz też wkleić lub edytować)',
                          requiredLabel: 'Rozpoznano: ${previewCards.length}',
                          controller: _txtContentController,
                          hintText:
                              '# Temat: Niemiecki A1\nGuten Morgen ; Dzień dobry\nDanke schön ; Dziękuję bardzo',
                          maxLines: 5,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 14),
                        const TxtFormatHelperCard(),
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
                      RecentlyAddedList(
                        cards: ctrl.recentlyAdded,
                        selectedCategoryName: selectedCategory?.name,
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
