import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/data_provider.dart';
import '../models/district.dart';
import '../models/point_interess.dart';
import '../services/image_service.dart';
import 'detail_screen.dart';
import 'form_point_screen.dart';

class PointListScreenGeneral extends StatefulWidget {
  final String generalCategory;
  final District district;

  const PointListScreenGeneral({
    super.key,
    required this.generalCategory,
    required this.district,
  });

  @override
  State<PointListScreenGeneral> createState() => _PointListScreenGeneralState();
}

class _PointListScreenGeneralState extends State<PointListScreenGeneral> {
  List<PontoInteresse> _points = [];
  List<PontoInteresse> _filteredPoints = [];
  bool _isLoading = true;
  int? _longPressedIndex;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPoints());
  }

  Future<void> _loadPoints() async {
    final dataProvider = context.read<DataProvider>();
    final points = await dataProvider.getPointsByGeneralCategoryAndDistrict(
      widget.generalCategory,
      widget.district.id!,
    );
    if (mounted) {
      setState(() {
        _points = points;
        _isLoading = false;
        _applySearch();
      });
    }
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredPoints = List.from(_points);
    } else {
      final q = _searchQuery.toLowerCase();
      _filteredPoints = _points.where((p) {
        return p.name.toLowerCase().contains(q) ||
            p.shortDescription.toLowerCase().contains(q) ||
            p.location.toLowerCase().contains(q);
      }).toList();
    }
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

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.generalCategory} — ${widget.district.name}'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FormPointScreen(
                preselectedDistrict: widget.district,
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
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _applySearch();
                });
              },
            ),
          ),

          // List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredPoints.isEmpty
                    ? Center(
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
                        builder: (context, constraints) {
                          bool isWideScreen = constraints.maxWidth > 600;

                          return ListView.separated(
                            padding:
                                EdgeInsets.all(isWideScreen ? 16.0 : 8.0),
                            itemCount: _filteredPoints.length,
                            separatorBuilder: (context, index) =>
                                const Divider(),
                            itemBuilder: (context, index) {
                              final point = _filteredPoints[index];
                              final isLongPressed =
                                  _longPressedIndex == index;

                              return GestureDetector(
                                onLongPress: () => _onLongPress(index),
                                onTap: () {
                                  if (_longPressedIndex != null) {
                                    _resetLongPress();
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  transform: Matrix4.translationValues(
                                    isLongPressed ? 56.0 : 0.0, 0, 0,
                                  ),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      if (isLongPressed)
                                        Positioned(
                                          left: -54,
                                          top: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 48,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.15),
                                                  blurRadius: 6,
                                                  offset:
                                                      const Offset(-2, 0),
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Material(
                                                  color: Colors.transparent,
                                                  child: InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                    onTap: () async {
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
                                                    child: const Padding(
                                                      padding:
                                                          EdgeInsets.all(8),
                                                      child: Icon(Icons.edit,
                                                          color: Colors.blue,
                                                          size: 24),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Material(
                                                  color: Colors.transparent,
                                                  child: InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                    onTap: () =>
                                                        _deletePoint(point),
                                                    child: const Padding(
                                                      padding:
                                                          EdgeInsets.all(8),
                                                      child: Icon(
                                                          Icons.delete,
                                                          color: Colors.red,
                                                          size: 24),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                      // Card
                                      Card(
                                        elevation: 1,
                                        child: ListTile(
                                          contentPadding: EdgeInsets.all(
                                              isWideScreen ? 16.0 : 8.0),
                                          leading: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                            child: ImageService.buildImage(
                                              point.image,
                                              width: isWideScreen ? 100 : 80,
                                              height:
                                                  isWideScreen ? 100 : 80,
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
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontSize:
                                                    isWideScreen ? 15 : 14),
                                          ),
                                          trailing:
                                              const Icon(Icons.arrow_forward),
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
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

