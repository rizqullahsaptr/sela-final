import 'package:flutter/material.dart';

import '../data/place_photo_repository.dart';
import '../theme/app_theme.dart';
import 'place_links.dart';

class GooglePlacePhotoView extends StatelessWidget {
  const GooglePlacePhotoView({
    super.key,
    required this.photo,
    required this.height,
    required this.fallback,
  });

  final PlacePhoto photo;
  final double height;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      photo.imageUrl,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
      frameBuilder: (context, image, frame, loaded) {
        if (frame == null && !loaded) return fallback;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              image,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Google Maps',
                      style: TextStyle(fontSize: 12, color: Color(0xff5e5e5e)),
                    ),
                    TextButton(
                      onPressed: () => openPlaceLink(context, photo.sourceUrl),
                      child: const Text('Lihat foto sumber'),
                    ),
                  ],
                ),
              ),
              for (final author in photo.authors)
                ListTile(
                  dense: true,
                  leading: author.avatar.isEmpty
                      ? null
                      : ClipOval(
                          child: Image.network(
                            author.avatar,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.person_outline, size: 28),
                          ),
                        ),
                  title: Text(author.name, style: AppText.caption),
                  onTap: author.url.isEmpty
                      ? null
                      : () => openPlaceLink(context, author.url),
                ),
            ],
          ),
        );
      },
    );
  }
}

class SavedGooglePlacePhoto extends StatefulWidget {
  const SavedGooglePlacePhoto({
    super.key,
    required this.id,
    required this.repository,
    required this.height,
    required this.fallback,
  });

  final String id;
  final PlacePhotoRepository repository;
  final double height;
  final Widget fallback;

  @override
  State<SavedGooglePlacePhoto> createState() => _SavedGooglePlacePhotoState();
}

class _SavedGooglePlacePhotoState extends State<SavedGooglePlacePhoto> {
  late Future<PlacePhoto?> _photo = widget.repository.byId(widget.id);

  @override
  void didUpdateWidget(covariant SavedGooglePlacePhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id ||
        oldWidget.repository != widget.repository) {
      _photo = widget.repository.byId(widget.id);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _photo,
    builder: (_, snapshot) {
      final photo = snapshot.data;
      if (photo == null) return widget.fallback;
      return GooglePlacePhotoView(
        photo: photo,
        height: widget.height,
        fallback: widget.fallback,
      );
    },
  );
}
