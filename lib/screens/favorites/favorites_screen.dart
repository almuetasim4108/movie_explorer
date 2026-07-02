import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_routes.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/movie_card.dart';
import '../../widgets/movie_navigation_bar.dart';
import '../../widgets/responsive_movie_grid.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('favorites.title'))),
      body: favoritesProvider.hasFavorites
          ? _FavoritesGrid(favoritesProvider: favoritesProvider)
          : const _EmptyFavoritesView(),
      bottomNavigationBar: const MovieNavigationBar(selectedIndex: 1),
    );
  }
}

class _FavoritesGrid extends StatelessWidget {
  const _FavoritesGrid({required this.favoritesProvider});

  final FavoritesProvider favoritesProvider;

  @override
  Widget build(BuildContext context) {
    final favoriteMovies = favoritesProvider.favorites;
    final l10n = context.l10n;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              l10n.savedMoviesCount(favoriteMovies.length),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        ResponsiveMovieGrid(
          itemCount: favoriteMovies.length,
          itemBuilder: (context, index) {
            final movie = favoriteMovies[index];

            return MovieCard(
              movie: movie,
              isFavorite: favoritesProvider.isFavorite(movie),
              animationDelay: Duration(milliseconds: index * 35),
              onFavoritePressed: () {
                favoritesProvider.toggleFavorite(movie);
                AppSnackBar.show(
                  context,
                  icon: Icons.favorite_border,
                  message: context.l10n.t('favorites.movieRemoved'),
                );
              },
              onTap: () {
                Navigator.of(
                  context,
                ).pushNamed(AppRoutes.details, arguments: movie);
              },
            );
          },
        ),
      ],
    );
  }
}

class _EmptyFavoritesView extends StatelessWidget {
  const _EmptyFavoritesView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_border,
                  size: 44,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                context.l10n.t('favorites.emptyTitle'),
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.t('favorites.emptyMessage'),
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                },
                icon: const Icon(Icons.movie_filter_outlined),
                label: Text(context.l10n.t('favorites.browse')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
