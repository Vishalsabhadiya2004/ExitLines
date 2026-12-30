import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/theme/game_palette.dart';
import '../../core/widgets/shape_thumbnail.dart';
import '../settings/settings_controller.dart';
import 'album_controller.dart';

/// Every picture as a sticker: coloured once solved, a faint outline until then.
class AlbumScreen extends ConsumerWidget {
  const AlbumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final p = context.palette;
    final catalog = ref.watch(shapeCatalogProvider);
    final collected = ref.watch(albumProvider);
    final gujarati = ref.watch(settingsProvider).languageCode == 'gu';
    final total = catalog.shapes.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.navAlbum, style: text.headlineSmall),
        backgroundColor: Colors.transparent,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Text(
              t.albumCount(collected.where((id) => catalog.tryById(id) != null).length, total),
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
          for (final category in catalog.categories) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Text(gujarati ? category.nameGu : category.nameEn, style: text.titleMedium),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid.extent(
                maxCrossAxisExtent: 84,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.8,
                children: [
                  for (final shape in catalog.shapes.where((s) => s.category == category.id))
                    Column(
                      children: [
                        ShapeThumbnail(shape: shape, color: collected.contains(shape.id) ? p.accent : p.dot, size: 60),
                        Text(
                          collected.contains(shape.id) ? (gujarati ? shape.nameGu : shape.nameEn) : '?',
                          style: text.bodyMedium?.copyWith(fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
