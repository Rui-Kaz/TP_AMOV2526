import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/data_provider.dart';
import 'district_picker_screen.dart';
import 'form_category_screen.dart';

class CategoriaScreen extends StatefulWidget {
  const CategoriaScreen({super.key});

  @override
  State<CategoriaScreen> createState() => _CategoriaScreenState();
}

class _CategoriaScreenState extends State<CategoriaScreen> {
  List<String> _generalCategories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadGeneralCategories());
  }

  Future<void> _loadGeneralCategories() async {
    final dataProvider = context.read<DataProvider>();
    final categories = await dataProvider.getGeneralCategories();
    if (mounted) {
      setState(() {
        _generalCategories = categories;
        _isLoading = false;
      });
    }
  }

  /// Get the display name for a general category, using i18n
  String _getDisplayName(String generalCategory, AppLocalizations l10n) {
    switch (generalCategory) {
      case 'Gastronomia':
        return l10n.gastronomy;
      case 'Monumentos':
        return l10n.monuments;
      case 'Museus':
        return l10n.museums;
      default:
        return generalCategory;
    }
  }

  /// Get the Material icon for a general category
  IconData _getIcon(String generalCategory) {
    switch (generalCategory) {
      case 'Gastronomia':
        return Icons.restaurant;
      case 'Monumentos':
        return Icons.castle;
      case 'Museus':
        return Icons.museum;
      default:
        return Icons.category;
    }
  }

  /// Get a color accent for each general category
  Color _getColor(String generalCategory) {
    switch (generalCategory) {
      case 'Gastronomia':
        return Colors.orange;
      case 'Monumentos':
        return Colors.blueGrey;
      case 'Museus':
        return Colors.deepPurple;
      default:
        return Colors.blueAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.touristCategories),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final dataProvider = context.read<DataProvider>();
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FormCategoryScreen(
                preselectedDistrict: dataProvider.selectedDistrict,
              ),
            ),
          );
          if (result == true) {
            _loadGeneralCategories();
          }
        },
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: Image.asset(
                'assets/imagens/category_background.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    Container(color: Colors.grey[100]),
              ),
            ),
          ),

          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_generalCategories.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.folder_open, size: 60, color: Colors.grey),
                  const SizedBox(height: 10),
                  Text(l10n.noCategories),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                int crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;

                return GridView.builder(
                  padding: const EdgeInsets.all(16.0),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: 1.0,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                  ),
                  itemCount: _generalCategories.length,
                  itemBuilder: (context, index) {
                    final generalCat = _generalCategories[index];
                    final displayName = _getDisplayName(generalCat, l10n);
                    final icon = _getIcon(generalCat);
                    final color = _getColor(generalCat);

                    return SizedBox.expand(
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DistrictPickerScreen(
                                  generalCategory: generalCat,
                                  categoryIcon: icon,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Center(
                                    child: Icon(
                                      icon,
                                      size: 56,
                                      color: color,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  flex: 2,
                                  child: Center(
                                    child: Text(
                                      displayName,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

