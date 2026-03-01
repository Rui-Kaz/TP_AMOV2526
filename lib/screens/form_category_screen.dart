import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/category.dart';
import '../models/district.dart';
import '../models/icon_mapper.dart';
import '../providers/data_provider.dart';
import '../services/image_service.dart';

class FormCategoryScreen extends StatefulWidget {
  final Categoria? category; // null = create mode
  final District? preselectedDistrict;

  const FormCategoryScreen({
    super.key,
    this.category,
    this.preselectedDistrict,
  });

  @override
  State<FormCategoryScreen> createState() => _FormCategoryScreenState();
}

class _FormCategoryScreenState extends State<FormCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  String _selectedIcon = 'travel_explore';
  String? _iconImagePath;
  int? _selectedDistrictId;
  String _selectedGeneralCategory = 'Gastronomia';
  bool _isSaving = false;
  bool _useCustomIcon = false;

  static const List<String> _generalCategoryOptions = [
    'Gastronomia',
    'Monumentos',
    'Museus',
  ];

  bool get _isEditMode => widget.category != null;

  @override
  void initState() {
    super.initState();
    final c = widget.category;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _selectedIcon = c?.icon ?? 'travel_explore';
    _iconImagePath = c?.iconImagePath;
    _selectedDistrictId = c?.districtId ?? widget.preselectedDistrict?.id;
    _selectedGeneralCategory = c?.generalCategory ?? 'Gastronomia';
    _useCustomIcon = c?.iconImagePath != null && c!.iconImagePath!.isNotEmpty;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickIconImage() async {
    final name = _nameCtrl.text.isNotEmpty
        ? ImageService.generateFileName(_nameCtrl.text)
        : 'cat_icon_${DateTime.now().millisecondsSinceEpoch}';
    final path = await ImageService.pickAndSaveImage(
      targetName: '$name.png',
      isIcon: true,
    );
    if (path != null) {
      setState(() {
        _iconImagePath = path;
        _useCustomIcon = true;
      });
    }
  }

  void _showIconPicker() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.selectIcon),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: IconMapper.allIconNames.length,
              itemBuilder: (context, index) {
                final iconName = IconMapper.allIconNames[index];
                final iconData = IconMapper.getIcon(iconName);
                final isSelected = _selectedIcon == iconName;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedIcon = iconName;
                      _useCustomIcon = false;
                      _iconImagePath = null;
                    });
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.blueAccent.withValues(alpha: 0.2)
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected
                          ? Border.all(color: Colors.blueAccent, width: 2)
                          : null,
                    ),
                    child: Icon(
                      iconData,
                      size: 28,
                      color: isSelected ? Colors.blueAccent : Colors.grey[700],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final dataProvider = context.read<DataProvider>();

    final category = Categoria(
      id: widget.category?.id,
      name: _nameCtrl.text.trim(),
      icon: _selectedIcon,
      iconImagePath: _useCustomIcon ? _iconImagePath : null,
      districtId: _selectedDistrictId,
      generalCategory: _selectedGeneralCategory,
    );

    try {
      if (_isEditMode) {
        await dataProvider.updateCategory(category);
      } else {
        await dataProvider.addCategory(category);
      }

      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.savedSuccessfully)),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dataProvider = context.watch<DataProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? l10n.editCategory : l10n.newCategory),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;

          final iconPreview = Container(
            width: double.infinity,
            height: isLandscape ? constraints.maxHeight - 32 : 180,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[400]!),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                if (_useCustomIcon && _iconImagePath != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ImageService.buildImage(
                      _iconImagePath!,
                      width: 80,
                      height: 80,
                    ),
                  )
                else
                  Icon(
                    IconMapper.getIcon(_selectedIcon),
                    size: 64,
                    color: Colors.blueAccent,
                  ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  children: [
                    Tooltip(
                      message: l10n.materialIcon,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _showIconPicker,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Icon(Icons.grid_view,
                                size: 24, color: Colors.blueAccent),
                          ),
                        ),
                      ),
                    ),
                    Tooltip(
                      message: l10n.customImage,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _pickIconImage,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Icon(Icons.add_photo_alternate,
                                size: 24, color: Colors.blueAccent),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              ),
            ),
           );

          final formFields = SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!isLandscape) iconPreview,

                  // General category dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _selectedGeneralCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.selectCategory,
                      border: const OutlineInputBorder(),
                    ),
                    items: _generalCategoryOptions.map((gc) {
                      return DropdownMenuItem<String>(
                        value: gc,
                        child: Text(gc),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedGeneralCategory = v);
                    },
                  ),
                  const SizedBox(height: 12),

                  // District dropdown
                  DropdownButtonFormField<int?>(
                    initialValue: _selectedDistrictId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.selectDistrict,
                      border: const OutlineInputBorder(),
                    ),
                    items: dataProvider.districts.map((d) {
                      return DropdownMenuItem<int?>(
                        value: d.id,
                        child: Text(d.name),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedDistrictId = v),
                    validator: (v) => v == null ? l10n.formFieldRequired : null,
                  ),
                  const SizedBox(height: 12),

                  // Name
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.name,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? l10n.formFieldRequired : null,
                  ),
                  const SizedBox(height: 24),

                  // Save
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(l10n.save),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );

          if (isLandscape) {
            return Row(
              children: [
                Expanded(flex: 1, child: iconPreview),
                Expanded(flex: 1, child: formFields),
              ],
            );
          }

          return formFields;
        },
      ),
    );
  }
}

