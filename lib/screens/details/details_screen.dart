import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/movie.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/movie_poster.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is! Movie) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.t('common.details'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(context.l10n.t('details.unavailable')),
          ),
        ),
      );
    }

    final movie = args;
    final textTheme = Theme.of(context).textTheme;
    final favoritesProvider = context.watch<FavoritesProvider>();
    final isFavorite = favoritesProvider.isFavorite(movie);

    final movieTitle = movie.title.isEmpty
        ? context.l10n.t('common.unknown')
        : movie.title;

    return Scaffold(
      appBar: AppBar(
        title: Text(movieTitle),
        actions: [
          IconButton(
            tooltip: isFavorite
                ? context.l10n.t('details.removeFavorite')
                : context.l10n.t('details.addFavorite'),
            onPressed: () {
              final wasFavorite = favoritesProvider.isFavorite(movie);
              favoritesProvider.toggleFavorite(movie);
              AppSnackBar.show(
                context,
                icon: wasFavorite ? Icons.favorite_border : Icons.favorite,
                message: wasFavorite
                    ? context.l10n.t('favorites.movieRemoved')
                    : context.l10n.t('favorites.movieAdded'),
              );
            },
            icon: AnimatedScale(
              scale: isFavorite ? 1.18 : 1,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(isFavorite),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _DetailsBody(
        movie: movie,
        movieTitle: movieTitle,
        textTheme: textTheme,
      ),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({
    required this.movie,
    required this.movieTitle,
    required this.textTheme,
  });

  final Movie movie;
  final String movieTitle;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final poster = ClipRRect(
          borderRadius: BorderRadius.circular(isWide ? 16 : 0),
          child: AspectRatio(
            aspectRatio: 2 / 3,
            child: MoviePoster(
              posterPath: movie.posterPath,
              heroTag: movie.heroTag,
              iconSize: 80,
              imageSize: 'w780',
              semanticLabel: movieTitle,
            ),
          ),
        );
        final details = _DetailsTextContent(
          movie: movie,
          movieTitle: movieTitle,
          textTheme: textTheme,
        );

        if (isWide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 320, child: poster),
                    const SizedBox(width: 28),
                    Expanded(child: details),
                  ],
                ),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              poster,
              Padding(padding: const EdgeInsets.all(20), child: details),
            ],
          ),
        );
      },
    );
  }
}

class _DetailsTextContent extends StatelessWidget {
  const _DetailsTextContent({
    required this.movie,
    required this.movieTitle,
    required this.textTheme,
  });

  final Movie movie;
  final String movieTitle;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movieTitle,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _MovieMetaChip(
              icon: Icons.star,
              label: movie.rating.toStringAsFixed(1),
            ),
            _MovieMetaChip(
              icon: Icons.calendar_month_outlined,
              label: movie.releaseDate.isEmpty
                  ? context.l10n.t('common.unknown')
                  : movie.releaseDate,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.t('details.overview'),
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          movie.overview.isEmpty
              ? context.l10n.t('details.noOverview')
              : movie.overview,
          style: textTheme.bodyLarge?.copyWith(height: 1.45),
        ),
      ],
    );
  }
}

class _MovieMetaChip extends StatelessWidget {
  const _MovieMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      side: BorderSide.none,
    );
  }
}
