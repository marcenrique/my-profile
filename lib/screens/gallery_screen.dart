import 'package:flutter/material.dart';

import '../models/photo.dart';
import 'photo_screen.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final List<Photo> _photos = const [
    Photo(
      asset: 'assets/images/gallery/photo1.jpg',
      caption: 'College of Information Communication & Technology',
    ),
    Photo(
      asset: 'assets/images/gallery/photo2.jpg',
      caption: 'College of Communication',
    ),
    Photo(
      asset: 'assets/images/gallery/photo3.jpg',
      caption: 'College of Dentistry',
    ),
    Photo(
      asset: 'assets/images/gallery/photo4.jpg',
      caption: 'College of Education',
    ),
    Photo(
      asset: 'assets/images/gallery/photo5.jpg',
      caption: 'College of Law',
    ),
    Photo(
      asset: 'assets/images/gallery/photo6.jpg',
      caption: 'College of Medicine',
    ),
  ];

  String? _favoriteAsset;

  Future<void> _open(Photo photo) async {
    final bool? makeFavorite = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => PhotoScreen(photo: photo),
      ),
    );

    if (!mounted) return;

    if (makeFavorite == true) {
      setState(() {
        _favoriteAsset = photo.asset;
      });
    }
  }

  Widget _buildPhotoTile(Photo photo) {
    final bool isFavorite = _favoriteAsset == photo.asset;

    return Material(
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(photo),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              photo.asset,
              fit: BoxFit.cover,
              semanticLabel: photo.caption,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 40),
                  ),
                );
              },
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                color: Colors.black54,
                child: Text(
                  photo.caption,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            if (isFavorite)
              const Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 16,
                  child: Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 21,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Gallery'),
        centerTitle: true,
      ),
      body: GridView.extent(
        maxCrossAxisExtent: 160,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        padding: const EdgeInsets.all(8),
        children: [
          for (final photo in _photos)
            _buildPhotoTile(photo),
        ],
      ),
    );
  }
}