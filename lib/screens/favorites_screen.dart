import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/point_interess.dart';
import '../providers/data_provider.dart';
import '../services/image_service.dart';
import '../widgets/search_filter_bar.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String _searchQuery = '';
  Map<String, dynamic> _filters = {};

  List<PontoInteresse> _getFilteredFavorites(List<PontoInteresse> favorites) {
    List<PontoInteresse> result = List.from(favorites);

    // Search
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((p) =>
          p.name.toLowerCase().contains(q) ||
          p.shortDescription.toLowerCase().contains(q) ||
          p.location.toLowerCase().contains(q)).toList();
    }

    // District filter
    final districtId = _filters['districtId'] as int?;
    if (districtId != null) {
      result = result.where((p) => p.districtId == districtId).toList();
    }

    // Location filter
    final location = _filters['location'] as String?;
    if (location != null && location.isNotEmpty) {
      result = result.where((p) =>
          p.location.toLowerCase().contains(location.toLowerCase())).toList();
    }

    // Price filter
    final price = _filters['price'] as String?;
    if (price != null && price.isNotEmpty) {
      result = result.where((p) =>
          p.averagePrice.toLowerCase().contains(price.toLowerCase())).toList();
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dataProvider = context.watch<DataProvider>();
    final allFavorites = dataProvider.favorites;
    final favorites = _getFilteredFavorites(allFavorites);

    // Collect unique locations and prices for filters
    final locations = allFavorites
        .map((p) => p.location)
        .where((l) => l.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    final prices = allFavorites
        .map((p) => p.averagePrice)
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myFavorites),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search and filter
          SearchFilterBar(
            districts: dataProvider.districts,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            onFiltersApplied: (f) => setState(() => _filters = f),
            availableLocations: locations,
            availablePrices: prices,
          ),

          // Content
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 800),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: LayoutBuilder(
                key: ValueKey(MediaQuery.of(context).orientation),
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Background
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.1,
                          child: Image.asset(
                            'assets/imagens/favorites_background.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) =>
                                Container(color: Colors.grey[100]),
                          ),
                        ),
                      ),

                      if (allFavorites.isEmpty)
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.heart_broken,
                                  size: 60, color: Colors.grey),
                              const SizedBox(height: 10),
                              Text(l10n.noFavorites,
                                  style: const TextStyle(
                                      fontSize: 18, color: Colors.grey)),
                            ],
                          ),
                        )
                      else if (favorites.isEmpty)
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off,
                                  size: 60, color: Colors.grey),
                              const SizedBox(height: 10),
                              Text(l10n.noResults),
                            ],
                          ),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            bool isWideScreen = constraints.maxWidth > 600;
                            bool isLandscape = MediaQuery.of(context)
                                    .orientation ==
                                Orientation.landscape;

                            if (isLandscape) {
                              double childAspectRatio = 1.5;
                              return GridView.builder(
                                padding: const EdgeInsets.all(16.0),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: isWideScreen ? 3 : 2,
                                  childAspectRatio: childAspectRatio,
                                  crossAxisSpacing: 16.0,
                                  mainAxisSpacing: 16.0,
                                ),
                                itemCount: favorites.length,
                                itemBuilder: (context, index) {
                                  final point = favorites[index];
                                  return Card(
                                    elevation: 4,
                                    child: InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                DetailScreen(point: point),
                                          ),
                                        );
                                      },
                                      borderRadius:
                                          BorderRadius.circular(16),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                            child:
                                                ImageService.buildImage(
                                              point.image,
                                              width: 60,
                                              height: 60,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Padding(
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 8.0),
                                            child: Text(
                                              point.name,
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            point.averagePrice,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            }

                            return ListView.separated(
                              padding:
                                  EdgeInsets.all(isWideScreen ? 16.0 : 8.0),
                              itemCount: favorites.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(),
                              itemBuilder: (context, index) {
                                final point = favorites[index];
                                return ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: isWideScreen
                                        ? 800
                                        : double.infinity,
                                  ),
                                  child: Card(
                                    elevation: 4,
                                    child: ListTile(
                                      contentPadding: EdgeInsets.all(
                                          isWideScreen ? 16.0 : 12.0),
                                      leading: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                        child: ImageService.buildImage(
                                          point.image,
                                          width: isWideScreen ? 80 : 60,
                                          height: isWideScreen ? 80 : 60,
                                        ),
                                      ),
                                      title: Text(
                                        point.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize:
                                              isWideScreen ? 18 : 16,
                                        ),
                                      ),
                                      subtitle: Text(
                                        point.averagePrice,
                                        style: TextStyle(
                                            fontSize:
                                                isWideScreen ? 15 : 14),
                                      ),
                                      trailing: const Icon(
                                        Icons.arrow_forward_ios,
                                        size: 16,
                                      ),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                DetailScreen(point: point),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}