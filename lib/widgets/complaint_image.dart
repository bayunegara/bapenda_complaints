import 'package:material_ui/material_ui.dart';

/// Gambar pengaduan dengan fallback saat [url] null atau gagal dimuat.
class ComplaintImage extends StatelessWidget {
  const ComplaintImage({
    super.key,
    required this.url,
    required this.width,
    required this.height,
  });

  final String? url;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url == null
          ? _placeholder(context, Icons.image_outlined)
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : _placeholder(context, Icons.image_outlined),
              errorBuilder: (context, error, stackTrace) =>
                  _placeholder(context, Icons.broken_image_outlined),
            ),
    );
  }

  Widget _placeholder(BuildContext context, IconData icon) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      color: colors.surfaceContainerHighest,
      child: Icon(icon, color: colors.onSurfaceVariant),
    );
  }
}
