import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/core/widgets/app_image.dart';
import 'package:nocturne/data/models/event.dart';

class DjAvatar extends StatelessWidget {
  const DjAvatar({super.key, required this.dj, this.size = 76});
  final DjProfile dj;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: dj.color.o(0.7), width: 1.5),
      boxShadow: [
        BoxShadow(color: dj.color.o(0.28), blurRadius: 18, spreadRadius: -2),
      ],
    ),
    child: ClipOval(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(
            url: dj.imageUrl,
            color: dj.color,
            seed: dj.name.length * 17,
            scrim: false,
            cacheWidth: 240,
          ),
          if (dj.imageUrl == null)
            Center(
              child: Text(
                dj.name[0].toUpperCase(),
                style: AppText.display(size * 0.42),
              ),
            ),
        ],
      ),
    ),
  );
}
