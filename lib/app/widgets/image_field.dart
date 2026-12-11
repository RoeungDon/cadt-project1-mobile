import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

/// Pick a photo from the gallery or the camera; shows a small preview
class ImageField extends StatelessWidget {
  final XFile? file;
  final ValueChanged<XFile?> onChanged;
  final String chooseLabel;
  final String cameraLabel;
  final String emptyLabel;
  final bool enabled;

  const ImageField({
    super.key,
    required this.file,
    required this.onChanged,
    required this.chooseLabel,
    required this.cameraLabel,
    required this.emptyLabel,
    this.enabled = true,
  });

  Future<void> _pick(ImageSource source) async {
    // Smaller photos upload faster on Wi-Fi and stay under the 5 MB limit
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: enabled ? () => _pick(ImageSource.gallery) : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(chooseLabel),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: enabled ? () => _pick(ImageSource.camera) : null,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(cameraLabel),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (file == null)
          Text(emptyLabel, style: Theme.of(context).textTheme.bodySmall)
        else
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(file!.path),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: IconButton.filledTonal(
                  onPressed: enabled ? () => onChanged(null) : null,
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
