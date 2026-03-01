import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/point_interess.dart';
import '../models/category.dart';
import '../providers/data_provider.dart';
import '../services/image_service.dart';
import '../widgets/search_filter_bar.dart';
import 'detail_screen.dart';
import 'form_point_screen.dart';

class PointsListScreen extends StatefulWidget {
  final Categoria category;

  const PointsListScreen({super.key, required this.category});

  @override
  State<PointsListScreen> createState() => _PointsListScreenState();
}

class _PointsListScreenState extends State<PointsListScreen> {
  int? _longPressedIndex;
  String _searchQuery = '';
  Map<String, dynamic> _filters = {};
  List<PontoInteresse> _allPoints = [];
  List<PontoInteresse> _filteredPoints = [];

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    final dataProvider = context.read<DataProvider>();
    if (widget.category.id != null) {
      _allPoints = await dataProvider.getPointsByCategory(widget.category.id!);
    } else {
      _allPoints = widget.category.points;
    }
    _applyFilters();
  }

  void _applyFilters() {
    List<PontoInteresse> result = List.from(_allPoints);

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

    setState(() => _filteredPoints = result);
  }

  void _onLongPress(int index) {
    setState(() {
      _longPressedIndex = _longPressedIndex == index ? null : index;
    });
  }

  void _resetLongPress() {
    if (_longPressedIndex != null) {
      setState(() => _longPressedIndex = null);
    }
  }

  Future<void> _deletePoint(PontoInteresse point) async {
    final l10n = AppLocalizations.of(context)!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.confirmDelete(point.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(l10n.deleteConfirm,
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<DataProvider>().deletePoint(point.id!);
      setState(() => _longPressedIndex = null);
      await _loadPoints();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deletedSuccessfully)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dataProvider = context.watch<DataProvider>();

    // Collect unique locations and prices for filters
    final locations = _allPoints
        .map((p) => p.location)
        .where((l) => l.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    final prices = _allPoints
        .map((p) => p.averagePrice)
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FormPointScreen(
                preselectedCategory: widget.category,
                preselectedDistrict: dataProvider.selectedDistrict,
              ),
            ),
          );
          if (result == true) await _loadPoints();
        },
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
          children: [
            // Search and filter bar
            SearchFilterBar(
              districts: dataProvider.districts,
              onSearchChanged: (q) {
                _searchQuery = q;
                _applyFilters();
              },
              onFiltersApplied: (f) {
                _filters = f;
                _applyFilters();
              },
              availableLocations: locations,
              availablePrices: prices,
            ),

            // List
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: _filteredPoints.isEmpty
                    ? Center(
                        key: const ValueKey('empty'),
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
                    : LayoutBuilder(
                        key: const ValueKey('list'),
                        builder: (context, constraints) {
                          bool isWideScreen = constraints.maxWidth > 600;

                          return ListView.separated(
                            padding: EdgeInsets.all(isWideScreen ? 16.0 : 8.0),
                            itemCount: _filteredPoints.length,
                            separatorBuilder: (context, index) => const Divider(),
                            itemBuilder: (context, index) {
                              final point = _filteredPoints[index];
                              final isLongPressed =
                                  _longPressedIndex == index;

                              return GestureDetector(
                                onLongPress: () => _onLongPress(index),
                                child: Row(
                                  children: [
                                    // Action icons — animated width
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      width: isLongPressed ? 52.0 : 0.0,
                                      child: isLongPressed
                                          ? Container(
                                              width: 48,
                                              margin: const EdgeInsets.only(
                                                  right: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withValues(
                                                            alpha: 0.15),
                                                    blurRadius: 6,
                                                    offset: const Offset(
                                                        -2, 0),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                mainAxisSize:
                                                    MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(
                                                        Icons.edit,
                                                        color: Colors.blue,
                                                        size: 22),
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8),
                                                    constraints:
                                                        const BoxConstraints(),
                                                    onPressed: () async {
                                                      setState(() =>
                                                          _longPressedIndex =
                                                              null);
                                                      final result =
                                                          await Navigator
                                                              .push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              FormPointScreen(
                                                                  point:
                                                                      point),
                                                        ),
                                                      );
                                                      if (result == true) {
                                                        await _loadPoints();
                                                      }
                                                    },
                                                  ),
                                                  const SizedBox(height: 4),
                                                  IconButton(
                                                    icon: const Icon(
                                                        Icons.delete,
                                                        color: Colors.red,
                                                        size: 22),
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8),
                                                    constraints:
                                                        const BoxConstraints(),
                                                    onPressed: () =>
                                                        _deletePoint(point),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),

                                    // Card — takes remaining space
                                    Expanded(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: isWideScreen
                                              ? 800
                                              : double.infinity,
                                        ),
                                        child: Card(
                                          elevation: 1,
                                          child: ListTile(
                                            contentPadding: EdgeInsets.all(
                                                isWideScreen ? 16.0 : 8.0),
                                            leading: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                              child:
                                                  ImageService.buildImage(
                                                point.image,
                                                width: isWideScreen
                                                    ? 100
                                                    : 80,
                                                height: isWideScreen
                                                    ? 100
                                                    : 80,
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
                                              point.shortDescription,
                                              maxLines: 2,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontSize: isWideScreen
                                                      ? 15
                                                      : 14),
                                            ),
                                            trailing: const Icon(
                                                Icons.arrow_forward),
                                            onTap: () {
                                              if (isLongPressed) {
                                                _resetLongPress();
                                                return;
                                              }
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      DetailScreen(
                                                          point: point),
                                                ),
                                              ).then((_) => _loadPoints());
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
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

