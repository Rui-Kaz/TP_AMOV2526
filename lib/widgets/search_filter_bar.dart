import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/district.dart';

class SearchFilterBar extends StatefulWidget {
  final List<District> districts;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Map<String, dynamic>> onFiltersApplied;
  final List<String>? availableLocations;
  final List<String>? availablePrices;
  final bool showFoodTypeFilter;

  const SearchFilterBar({
    super.key,
    required this.districts,
    required this.onSearchChanged,
    required this.onFiltersApplied,
    this.availableLocations,
    this.availablePrices,
    this.showFoodTypeFilter = false,
  });

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  final TextEditingController _searchController = TextEditingController();
  int? _selectedDistrictId;
  String? _selectedLocation;
  String? _selectedPrice;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    widget.onSearchChanged('');
  }

  void _applyFilters() {
    widget.onFiltersApplied({
      'districtId': _selectedDistrictId,
      'location': _selectedLocation,
      'price': _selectedPrice,
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedDistrictId = null;
      _selectedLocation = null;
      _selectedPrice = null;
    });
    _applyFilters();
  }

  void _showFilterSheet() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.filter,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedDistrictId = null;
                              _selectedLocation = null;
                              _selectedPrice = null;
                            });
                          },
                          child: Text(l10n.cancel),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // District Filter
                    Text(l10n.district,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int?>(
                      initialValue: _selectedDistrictId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        hintText: l10n.allDistricts,
                      ),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(l10n.allDistricts),
                        ),
                        ...widget.districts.map((d) => DropdownMenuItem<int?>(
                              value: d.id,
                              child: Text(d.name),
                            )),
                      ],
                      onChanged: (value) {
                        setModalState(() => _selectedDistrictId = value);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Location filter
                    if (widget.availableLocations != null &&
                        widget.availableLocations!.isNotEmpty) ...[
                      Text(l10n.location,
                          style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String?>(
                        initialValue: _selectedLocation,
                        isExpanded: true,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          hintText: l10n.location,
                        ),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('-- ${l10n.location} --'),
                          ),
                          ...widget.availableLocations!
                              .map((loc) => DropdownMenuItem<String?>(
                                    value: loc,
                                    child: Text(loc),
                                  )),
                        ],
                        onChanged: (value) {
                          setModalState(() => _selectedLocation = value);
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Price filter
                    if (widget.availablePrices != null &&
                        widget.availablePrices!.isNotEmpty) ...[
                      Text(l10n.price,
                          style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: widget.availablePrices!.map((price) {
                          final selected = _selectedPrice == price;
                          return FilterChip(
                            label: Text(price),
                            selected: selected,
                            onSelected: (sel) {
                              setModalState(() {
                                _selectedPrice = sel ? price : null;
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Apply button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {}); // sync state back to parent
                          _applyFilters();
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(l10n.filter),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasActiveFilters = _selectedDistrictId != null ||
        _selectedLocation != null ||
        _selectedPrice != null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.search,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _clearSearch,
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 0),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  onChanged: widget.onSearchChanged,
                ),
              ),
              const SizedBox(width: 8),
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: _showFilterSheet,
                    tooltip: l10n.filter,
                  ),
                  if (hasActiveFilters)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              if (hasActiveFilters)
                IconButton(
                  icon: const Icon(Icons.clear_all),
                  onPressed: _clearFilters,
                  tooltip: 'Limpar filtros',
                ),
            ],
          ),
        ),
      ],
    );
  }
}

