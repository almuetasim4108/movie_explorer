import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../services/tmdb_config.dart';

class MoviePoster extends StatelessWidget {
  const MoviePoster({
    super.key,
    required this.posterPath,
    required this.heroTag,
    this.fit = BoxFit.cover,
    this.iconSize = 48,
    this.imageSize = 'w500',
    this.semanticLabel,
  });

  final String? posterPath;
  final String heroTag;
  final BoxFit fit;
  final double iconSize;
  final String imageSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      flightShuttleBuilder:
          (
            flightContext,
            animation,
            direction,
            fromHeroContext,
            toHeroContext,
          ) {
            return FadeTransition(
              opacity: animation,
              child: toHeroContext.widget,
            );
          },
      child: _PosterImage(
        posterPath: posterPath,
        fit: fit,
        iconSize: iconSize,
        imageSize: imageSize,
        semanticLabel: semanticLabel,
      ),
    );
  }
}

class _PosterImage extends StatelessWidget {
  const _PosterImage({
    required this.posterPath,
    required this.fit,
    required this.iconSize,
    required this.imageSize,
    required this.semanticLabel,
  });

  final String? posterPath;
  final BoxFit fit;
  final double iconSize;
  final String imageSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final posterUrl = TmdbConfig.posterUrl(posterPath, size: imageSize);
    final colorScheme = Theme.of(context).colorScheme;

    if (posterUrl.isEmpty) {
      return Semantics(
        image: true,
        label: semanticLabel,
        child: _PosterPlaceholder(colorScheme: colorScheme, iconSize: iconSize),
      );
    }

    return CachedNetworkImage(
      imageUrl: posterUrl,
      width: double.infinity,
      fit: fit,
      imageBuilder: (context, imageProvider) {
        return Semantics(
          image: true,
          label: semanticLabel,
          child: Image(
            image: imageProvider,
            width: double.infinity,
            fit: fit,
            excludeFromSemantics: true,
          ),
        );
      },
      placeholder: (_, _) => _PosterShimmer(colorScheme: colorScheme),
      errorWidget: (_, _, _) {
        return Semantics(
          image: true,
          label: semanticLabel,
          child: _PosterPlaceholder(
            colorScheme: colorScheme,
            iconSize: iconSize,
          ),
        );
      },
    );
  }
}

class _PosterShimmer extends StatelessWidget {
  const _PosterShimmer({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: colorScheme.surfaceContainerHighest,
      highlightColor: colorScheme.surfaceContainerHigh,
      child: ColoredBox(color: colorScheme.surfaceContainerHighest),
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder({required this.colorScheme, required this.iconSize});

  final ColorScheme colorScheme;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          size: iconSize,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
