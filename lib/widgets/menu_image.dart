import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';

/// Gambar menu yang aman untuk tiga kondisi:
/// - URL http(s) -> CachedNetworkImage
/// - nama file lokal -> Image.asset (folder assets/images)
/// - kosong/gagal -> placeholder ikon kopi (tidak pernah crash)
class MenuImage extends StatelessWidget {
  final String image;
  final double? width;
  final double? height;
  final BoxFit fit;

  const MenuImage({
    super.key,
    required this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: beige,
      alignment: Alignment.center,
      child: Icon(
        Icons.coffee,
        color: primaryMedium,
        size: (height != null && height! < 80) ? 20 : 40,
      ),
    );

    final src = image.trim();
    if (src.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: src,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => placeholder,
        errorWidget: (_, __, ___) => placeholder,
      );
    }

    if (src.isEmpty) return placeholder;

    return Image.asset(
      'assets/images/$src',
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}
