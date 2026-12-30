import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/theme/game_palette.dart';
import '../../core/widgets/shape_thumbnail.dart';
import '../../engine/puzzle_difficulty.dart';
import '../../engine/shapes/shape.dart';
import '../game/puzzle_factory.dart';
import '../settings/settings_controller.dart';
import 'custom_puzzle.dart';
import 'my_puzzles_controller.dart';
import 'my_puzzles_list.dart';
import 'picture_tools.dart';
import 'widgets/draw_pad.dart';

/// Make a puzzle from a typed word, a library picture, a drawing or a photo,
/// or open one a friend sent as a code.
class CreateScreen extends ConsumerStatefulWidget {
  const CreateScreen({super.key});

  @override
  ConsumerState<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends ConsumerState<CreateScreen> {
  final _text = TextEditingController();
  final _code = TextEditingController();

  /// The player's own name for a drawing or photo.
  final _title = TextEditingController();
  final _pad = GlobalKey<DrawPadState>();

  ShapeSource? _source;
  String _name = '';
  int _tab = 0;
  PuzzleDifficulty _difficulty = PuzzleDifficulty.medium;
  Future<Shape>? _preview;

  @override
  void dispose() {
    _text.dispose();
    _code.dispose();
    _title.dispose();
    super.dispose();
  }

  void _choose(ShapeSource? source, String name) => setState(() {
    _source = source;
    _name = name;
    _preview = source == null ? null : ref.read(puzzleFactoryProvider).shapeOf(_puzzle(source, 0));
  });

  CustomPuzzle _puzzle(ShapeSource source, int seed) {
    final title = _title.text.trim();
    final name = title.isEmpty ? _name : title;
    return CustomPuzzle(name: name.isEmpty ? '?' : name, source: source, difficulty: _difficulty, seed: seed);
  }

  void _switchTab(int tab) {
    if (tab == _tab) return;
    _tab = tab;
    _title.clear();
    _choose(null, '');
  }

  /// Letters the game font has look the same on every phone and travel as text.
  /// Others (Gujarati, emoji) use the phone's own font, so their picture travels.
  Future<void> _chooseText(String text) async {
    if (text.runes.every((r) => r < 0x250)) return _choose(TextShape(text), text);
    final (cells, _) = await textCells(text, size: PictureShape.side);
    if (mounted && _text.text.trim() == text) _choose(PictureShape(cells), text);
  }

  CustomPuzzle? _finished() {
    final source = _source;
    if (source == null) {
      _tell(AppLocalizations.of(context).pickFirst);
      return null;
    }
    return _puzzle(source, Random().nextInt(1 << 30));
  }

  void _tell(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  void _play(CustomPuzzle puzzle) => context.push('/play/custom?code=${puzzle.encode()}');

  Future<void> _pickPhoto(ImageSource from) async {
    final t = AppLocalizations.of(context);
    final List<bool>? cells;
    try {
      final file = await ImagePicker().pickImage(source: from, maxWidth: 800);
      if (file == null) return;
      cells = await photoCells(await file.readAsBytes());
    } on Exception {
      // No permission, no camera, or a file that is not a picture.
      if (mounted) _tell(t.photoFailed);
      return;
    }
    if (!mounted) return;
    if (cells == null) return _tell(t.photoNoObject);
    _choose(PictureShape(cells), t.sourcePhoto);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.createTitle, style: text.headlineSmall),
          backgroundColor: Colors.transparent,
          bottom: TabBar(
            onTap: _switchTab,
            labelStyle: text.titleMedium,
            tabs: [
              Tab(text: t.sourceType),
              Tab(text: t.sourceDraw),
              Tab(text: t.sourcePhoto),
              Tab(text: t.sourceCode),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(), // the draw pad needs every swipe
          children: [
            _page([_typeTab(t), _builder(t)]),
            _page([_drawTab(t), _builder(t, askName: true)]),
            _page([_photoTab(t), _builder(t, askName: true)]),
            _page([_codeTab(t)]),
          ],
        ),
      ),
    );
  }

  Widget _page(List<Widget> children) => ListView(
    padding: const EdgeInsets.all(20),
    children: [...children, const SizedBox(height: 28), const MyPuzzlesList()],
  );

  Widget _typeTab(AppLocalizations t) {
    final matches = ref.watch(shapeCatalogProvider).search(_text.text).take(12).toList();
    final gujarati = ref.watch(settingsProvider).languageCode == 'gu';
    final typed = _text.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _text,
          maxLength: 12,
          decoration: InputDecoration(hintText: t.typeHint),
          onChanged: (_) => _choose(null, ''),
        ),
        if (matches.isNotEmpty) ...[
          Text(t.fromLibrary, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final shape in matches)
                ChoiceChip(
                  avatar: ShapeThumbnail(shape: shape, color: context.palette.ink, size: 22),
                  label: Text(gujarati ? shape.nameGu : shape.nameEn),
                  selected: _source is LibraryShape && (_source! as LibraryShape).id == shape.id,
                  onSelected: (_) => _choose(LibraryShape(shape.id), shape.nameEn),
                ),
            ],
          ),
        ],
        if (typed.isNotEmpty) ...[
          const SizedBox(height: 8),
          ChoiceChip(
            label: Text('${t.useLetters}: $typed'),
            selected: _source is TextShape || _source is PictureShape,
            onSelected: (_) => _chooseText(typed),
          ),
        ],
      ],
    );
  }

  Widget _drawTab(AppLocalizations t) => Column(
    children: [
      Text(t.drawHint, style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 10),
      DrawPad(
        key: _pad,
        onChanged: (strokes, side) async {
          if (strokes.isEmpty) return _choose(null, '');
          final cells = await drawingCells(strokes, side);
          if (mounted) _choose(PictureShape(cells), t.sourceDraw);
        },
      ),
      TextButton.icon(
        onPressed: () => _pad.currentState?.clear(),
        icon: const Icon(Icons.delete_outline_rounded),
        label: Text(t.clear),
      ),
    ],
  );

  Widget _photoTab(AppLocalizations t) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(t.photoTip, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: () => _pickPhoto(ImageSource.gallery),
        icon: const Icon(Icons.photo_library_outlined),
        label: Text(t.choosePhoto),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _pickPhoto(ImageSource.camera),
        icon: const Icon(Icons.photo_camera_outlined),
        label: Text(t.takePhoto),
      ),
    ],
  );

  Widget _codeTab(AppLocalizations t) {
    CustomPuzzle? read() {
      final puzzle = CustomPuzzle.decode(_code.text);
      if (puzzle == null) _tell(t.codeInvalid);
      return puzzle;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _code,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(hintText: t.codeHint),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  if (read() case final puzzle?) {
                    ref.read(myPuzzlesProvider.notifier).save(puzzle);
                    _tell(t.saved);
                  }
                },
                child: Text(t.save),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  if (read() case final puzzle?) _play(puzzle);
                },
                child: Text(t.play),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Preview, name, difficulty and the play/save/share buttons.
  Widget _builder(AppLocalizations t, {bool askName = false}) {
    final text = Theme.of(context).textTheme;
    final difficultyNames = {
      PuzzleDifficulty.easy: t.difficultyEasy,
      PuzzleDifficulty.medium: t.difficultyMedium,
      PuzzleDifficulty.hard: t.difficultyHard,
      PuzzleDifficulty.expert: t.difficultyExpert,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Center(
          child: FutureBuilder<Shape>(
            future: _preview,
            builder: (context, shape) => SizedBox.square(
              dimension: 120,
              child: shape.data == null
                  ? null
                  : ShapeThumbnail(shape: shape.data!, color: context.palette.accent, size: 120),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (askName) ...[
          TextField(
            controller: _title,
            maxLength: 20,
            decoration: InputDecoration(labelText: t.puzzleName),
          ),
          const SizedBox(height: 8),
        ],
        Text(t.difficulty, style: text.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<PuzzleDifficulty>(
          showSelectedIcon: false,
          segments: [
            for (final d in PuzzleDifficulty.values)
              ButtonSegment(
                value: d,
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(difficultyNames[d]!, maxLines: 1)),
              ),
          ],
          selected: {_difficulty},
          onSelectionChanged: (choice) => setState(() => _difficulty = choice.single),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            IconButton.outlined(
              tooltip: t.share,
              icon: const Icon(Icons.share_rounded),
              onPressed: () {
                if (_finished() case final puzzle?) {
                  SharePlus.instance.share(ShareParams(text: t.shareMessageNoTime(puzzle.name, puzzle.encode())));
                }
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  if (_finished() case final puzzle?) {
                    ref.read(myPuzzlesProvider.notifier).save(puzzle);
                    _tell(t.saved);
                  }
                },
                child: Text(t.save),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  if (_finished() case final puzzle?) {
                    ref.read(myPuzzlesProvider.notifier).save(puzzle);
                    _play(puzzle);
                  }
                },
                child: Text(t.play),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
