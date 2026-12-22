import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import 'plant.dart';
import 'plant_details_screen.dart';
import 'plant_service.dart';

/// The plants somebody has saved, as a grid or a list.
class GardenScreen extends ConsumerStatefulWidget {
  const GardenScreen({super.key});

  @override
  ConsumerState<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends ConsumerState<GardenScreen> {
  bool _isGrid = true;

  void _open(Plant plant) {
    final plants = ref.read(plantServiceProvider);
    final uid = ref.read(authProvider).value!.uid;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlantDetailsScreen(
          info: plant.info,
          photo: NetworkImage(plant.imageUrl),
          buttonLabel: 'Remove from my garden',
          onPressed: () => plants.delete(uid, plant),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My garden'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _isGrid = !_isGrid),
            tooltip: _isGrid ? 'Show a list' : 'Show a grid',
            icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
          ),
        ],
      ),
      body: switch (ref.watch(plantsProvider)) {
        AsyncValue(value: []) => const Center(
          child: Text('Scan a plant to add it here.'),
        ),
        AsyncValue(:final value?) => _garden(value),
        AsyncValue(hasError: true) => const Center(
          child: Text('Your plants could not be loaded.'),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _garden(List<Plant> plants) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _RecentCaptures(plants.take(5).toList(), onTap: _open),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppConfig.spacingM),
          sliver: _isGrid
              ? SliverGrid.extent(
                  maxCrossAxisExtent: 240,
                  crossAxisSpacing: AppConfig.spacingM,
                  mainAxisSpacing: AppConfig.spacingM,
                  childAspectRatio: 0.8,
                  children: [
                    for (final plant in plants)
                      _PlantCard(plant, onTap: () => _open(plant)),
                  ],
                )
              : SliverList.list(
                  children: [
                    for (final plant in plants)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: _Thumbnail(plant),
                        title: Text(plant.info.name),
                        subtitle: Text(plant.info.family),
                        onTap: () => _open(plant),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// The newest photos, in a row that scrolls sideways.
class _RecentCaptures extends StatelessWidget {
  const _RecentCaptures(this.plants, {required this.onTap});

  final List<Plant> plants;
  final ValueChanged<Plant> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppConfig.spacingM),
          child: Text(
            'Recent captures',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppConfig.spacingM),
          child: Row(
            spacing: AppConfig.spacingS,
            children: [
              for (final plant in plants)
                Semantics(
                  label: plant.info.name,
                  button: true,
                  child: GestureDetector(
                    onTap: () => onTap(plant),
                    child: _Thumbnail(plant),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail(this.plant);

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConfig.borderRadius),
      child: SizedBox.square(
        dimension: 56,
        child: PlantPhoto(NetworkImage(plant.imageUrl)),
      ),
    );
  }
}

class _PlantCard extends StatelessWidget {
  const _PlantCard(this.plant, {required this.onTap});

  final Plant plant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: PlantPhoto(NetworkImage(plant.imageUrl))),
            ListTile(
              title: Text(
                plant.info.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                plant.info.family,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
