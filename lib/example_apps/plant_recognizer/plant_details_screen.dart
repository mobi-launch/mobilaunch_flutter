import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import 'plant.dart';

/// Shows a plant, with one button that saves or removes it.
class PlantDetailsScreen extends StatefulWidget {
  const PlantDetailsScreen({
    super.key,
    required this.info,
    required this.photo,
    required this.buttonLabel,
    required this.onPressed,
  });

  final PlantInfo info;
  final ImageProvider photo;
  final String buttonLabel;

  /// The screen closes when this is done.
  final Future<void> Function() onPressed;

  @override
  State<PlantDetailsScreen> createState() => _PlantDetailsScreenState();
}

class _PlantDetailsScreenState extends State<PlantDetailsScreen> {
  bool _isLoading = false;

  Future<void> _run() async {
    setState(() => _isLoading = true);
    try {
      await widget.onPressed();
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      debugPrint('$error');
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('That did not work. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final info = widget.info;
    return Scaffold(
      appBar: AppBar(title: Text(info.name)),
      body: ListView(
        padding: const EdgeInsets.all(AppConfig.spacingL),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConfig.borderRadius),
            child: AspectRatio(aspectRatio: 1, child: PlantPhoto(widget.photo)),
          ),
          const SizedBox(height: AppConfig.spacingL),
          Text(info.scientificName, style: text.titleLarge),
          Text('${info.family}, ${info.confidence}% sure'),
          const SizedBox(height: AppConfig.spacingM),
          Text(info.description, style: text.bodyLarge),
          const SizedBox(height: AppConfig.spacingM),
          ListTile(
            leading: const Icon(Icons.water_drop_outlined),
            title: Text(info.watering),
          ),
          ListTile(
            leading: const Icon(Icons.wb_sunny_outlined),
            title: Text(info.light),
          ),
          ListTile(
            leading: const Icon(Icons.thermostat_outlined),
            title: Text(info.temperature),
          ),
          const SizedBox(height: AppConfig.spacingL),
          FilledButton(
            onPressed: _isLoading ? null : _run,
            child: Text(widget.buttonLabel),
          ),
        ],
      ),
    );
  }
}

/// A photo that fills its space, with an icon if it can't be loaded.
class PlantPhoto extends StatelessWidget {
  const PlantPhoto(this.image, {super.key});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    return Image(
      image: image,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) =>
          const Center(child: Icon(Icons.image_not_supported_outlined)),
    );
  }
}
