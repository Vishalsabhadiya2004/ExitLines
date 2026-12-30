import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/game_palette.dart';
import '../../core/widgets/paper_card.dart';
import '../wallet/wallet_bar.dart';
import 'village_controller.dart';

/// The Gaam village: spend bricks on buildings whose powers help in later puzzles.
class VillageScreen extends ConsumerWidget {
  const VillageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final village = ref.watch(villageProvider);
    final built = Building.values.where((b) => village.levelOf(b) > 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.navVillage, style: text.headlineSmall),
        backgroundColor: Colors.transparent,
        actions: const [WalletBar(showBricks: true)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Container(
            height: 110,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [context.palette.paper, context.palette.dot],
              ),
            ),
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              built.isEmpty ? '🌾' : built.map((b) => b.emoji).join(' '),
              style: const TextStyle(fontSize: 44),
            ),
          ),
          const SizedBox(height: 12),
          Text(t.villageIntro, style: text.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          for (final building in Building.values) ...[_BuildingCard(building), const SizedBox(height: 12)],
        ],
      ),
    );
  }
}

class _BuildingCard extends ConsumerWidget {
  const _BuildingCard(this.building);

  final Building building;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final level = ref.watch(villageProvider).levelOf(building);
    final controller = ref.read(villageProvider.notifier);
    final cost = controller.nextCost(building);
    final unlocked = controller.isUnlocked(building);
    final (name, info) = switch (building) {
      Building.well => (t.wellName, t.wellInfo),
      Building.temple => (t.templeName, t.templeInfo),
      Building.workshop => (t.workshopName, t.workshopInfo),
      Building.lighthouse => (t.lighthouseName, t.lighthouseInfo),
      Building.clockTower => (t.clockTowerName, t.clockTowerInfo),
      Building.banyan => (t.banyanName, t.banyanInfo),
    };

    void upgrade() {
      if (!controller.upgrade(building)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.notEnoughBricks)));
      }
    }

    return Opacity(
      opacity: unlocked ? 1 : 0.55,
      child: PaperCard(
        child: Row(
          children: [
            Text(building.emoji, style: const TextStyle(fontSize: 38)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: text.titleMedium),
                  Text(info, style: text.bodyMedium),
                  if (level > 0) Text(t.buildingLevel(level, building.maxLevel), style: text.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (!unlocked)
              SizedBox(
                width: 84,
                child: Text(t.unlocksAt(building.unlockLevel), style: text.bodyMedium, textAlign: TextAlign.end),
              )
            else if (cost == null)
              Text(t.topLevel, style: text.bodyMedium)
            else
              FilledButton(
                onPressed: upgrade,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16)),
                child: Text('${level == 0 ? t.build : t.upgrade}\n🧱 $cost', textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }
}
