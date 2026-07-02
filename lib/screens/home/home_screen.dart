import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_routes.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/movie_provider.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/movie_card.dart';
import '../../widgets/movie_card_skeleton.dart';
import '../../widgets/movie_navigation_bar.dart';
import '../../widgets/responsive_movie_grid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadMoviesIfNeeded);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMoviesIfNeeded() async {
    final movieProvider = context.read<MovieProvider>();

    if (!movieProvider.hasMovies && !movieProvider.isLoading) {
      await movieProvider.fetchPopularMovies();
    }
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();

    if (!context.mounted) {
      return;
    }

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final movieProvider = context.watch<MovieProvider>();
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.t('home.searchHint'),
                  border: InputBorder.none,
                  filled: false,
                ),
                textInputAction: TextInputAction.search,
                onChanged: (value) {
                  setState(() => _searchQuery = value.trim());
                },
              )
            : Text(l10n.t('app.name')),
        actions: [
          IconButton(
            tooltip: _isSearching
                ? MaterialLocalizations.of(context).closeButtonTooltip
                : l10n.t('home.searchTooltip'),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
                _isSearching = !_isSearching;
              });
            },
            icon: Icon(_isSearching ? Icons.close : Icons.search),
          ),
          IconButton(
            tooltip: l10n.t('home.favoritesTooltip'),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.favorites);
            },
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            tooltip: l10n.t('home.settingsTooltip'),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.settings);
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: l10n.t('common.logout'),
            onPressed: authProvider.isLoading ? null : () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _HomeBody(movieProvider: movieProvider, searchQuery: _searchQuery),
      bottomNavigationBar: const MovieNavigationBar(selectedIndex: 0),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.movieProvider, required this.searchQuery});

  final MovieProvider movieProvider;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final l10n = context.l10n;
    final normalizedQuery = searchQuery.toLowerCase();
    final movies = searchQuery.isEmpty
        ? movieProvider.popularMovies
        : movieProvider.popularMovies.where((movie) {
            return movie.title.toLowerCase().contains(normalizedQuery);
          }).toList();

    if (movieProvider.isLoading && !movieProvider.hasMovies) {
      return const _MovieGridSkeleton();
    }

    if (movieProvider.errorKey != null && !movieProvider.hasMovies) {
      return _MovieErrorView(
        message: context.l10n.t(movieProvider.errorKey!),
        onRetry: movieProvider.fetchPopularMovies,
      );
    }

    if (!movieProvider.hasMovies) {
      return RefreshIndicator(
        onRefresh: movieProvider.fetchPopularMovies,
        child: const _NoMoviesView(),
      );
    }

    if (movies.isEmpty) {
      return RefreshIndicator(
        onRefresh: movieProvider.fetchPopularMovies,
        child: _ScrollableEmptyState(
          icon: Icons.search_off_outlined,
          title: l10n.t('home.searchNoResultsTitle'),
          message: l10n.t('home.searchNoResultsMessage'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: movieProvider.fetchPopularMovies,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                context.l10n.t('home.popularMovies'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          ResponsiveMovieGrid(
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];

              return MovieCard(
                movie: movie,
                isFavorite: favoritesProvider.isFavorite(movie),
                animationDelay: Duration(milliseconds: index * 35),
                onFavoritePressed: () {
                  final wasFavorite = favoritesProvider.isFavorite(movie);
                  favoritesProvider.toggleFavorite(movie);
                  AppSnackBar.show(
                    context,
                    icon: wasFavorite ? Icons.favorite_border : Icons.favorite,
                    message: wasFavorite
                        ? l10n.t('favorites.movieRemoved')
                        : l10n.t('favorites.movieAdded'),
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
      ),
    );
  }
}

class _MovieGridSkeleton extends StatelessWidget {
  const _MovieGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Container(
              width: 180,
              height: 26,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        ResponsiveMovieGrid(
          itemCount: 10,
          itemBuilder: (_, _) => const MovieCardSkeleton(),
        ),
      ],
    );
  }
}

class _MovieErrorView extends StatelessWidget {
  const _MovieErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_outlined, size: 56, color: colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              context.l10n.t('home.couldNotLoad'),
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.t('common.retry')),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoMoviesView extends StatelessWidget {
  const _NoMoviesView();

  @override
  Widget build(BuildContext context) {
    return _ScrollableEmptyState(
      icon: Icons.movie_filter_outlined,
      title: context.l10n.t('home.noMoviesTitle'),
      message: context.l10n.t('home.noMoviesMessage'),
    );
  }
}

class _ScrollableEmptyState extends StatelessWidget {
  const _ScrollableEmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        SizedBox(height: MediaQuery.sizeOf(context).height * 0.18),
        Center(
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
                    icon,
                    size: 44,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  title,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
