import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/point_interess.dart';
import '../models/category.dart';
import '../models/district.dart';
import '../providers/data_provider.dart';
import '../services/image_service.dart';

class FormPointScreen extends StatefulWidget {
  final PontoInteresse? point; // null = create mode
  final Categoria? preselectedCategory;
  final District? preselectedDistrict;

  const FormPointScreen({
    super.key,
    this.point,
    this.preselectedCategory,
    this.preselectedDistrict,
  });

  @override
  State<FormPointScreen> createState() => _FormPointScreenState();
}

class _FormPointScreenState extends State<FormPointScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _shortDescCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _scheduleCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _locationCtrl;

  String? _imagePath;
  int? _selectedCategoryId;
  int? _selectedDistrictId;
  bool _isSaving = false;

  bool get _isEditMode => widget.point != null;

  @override
  void initState() {
    super.initState();
    final p = widget.point;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _shortDescCtrl = TextEditingController(text: p?.shortDescription ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _scheduleCtrl = TextEditingController(text: p?.schedule ?? '');
    _priceCtrl = TextEditingController(text: p?.averagePrice ?? '');
    _locationCtrl = TextEditingController(text: p?.location ?? '');
    _imagePath = p?.image;
    _selectedCategoryId = p?.categoryId ?? widget.preselectedCategory?.id;
    _selectedDistrictId = p?.districtId ?? widget.preselectedDistrict?.id;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _shortDescCtrl.dispose();
    _descCtrl.dispose();
    _scheduleCtrl.dispose();
    _priceCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final name = _nameCtrl.text.isNotEmpty
        ? ImageService.generateFileName(_nameCtrl.text)
        : 'poi_${DateTime.now().millisecondsSinceEpoch}';
    final path = await ImageService.pickAndSaveImage(targetName: '$name.jpg');
    if (path != null) {
      setState(() => _imagePath = path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final dataProvider = context.read<DataProvider>();

    final point = PontoInteresse(
      id: widget.point?.id,
      name: _nameCtrl.text.trim(),
      shortDescription: _shortDescCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      image: _imagePath ?? '',
      schedule: _scheduleCtrl.text.trim(),
      averagePrice: _priceCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      categoryId: _selectedCategoryId,
      districtId: _selectedDistrictId,
    );

    try {
      if (_isEditMode) {
        await dataProvider.updatePoint(point);
      } else {
        await dataProvider.addPoint(point);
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
        title: Text(_isEditMode ? l10n.editPoint : l10n.newPoint),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;

          final imagePreview = GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: double.infinity,
              height: isLandscape ? constraints.maxHeight - 32 : 200,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[400]!),
              ),
              child: _imagePath != null && _imagePath!.isNotEmpty
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: ImageService.buildImage(
                            _imagePath!,
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Small overlay icon to indicate tap-to-change
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Material(
                            color: Colors.black54,
                            shape: const CircleBorder(),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(Icons.edit,
                                  size: 20, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_photo_alternate,
                            size: 48, color: Colors.grey[500]),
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
                  if (!isLandscape) imagePreview,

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

                  // Category dropdown
                  DropdownButtonFormField<int?>(
                    initialValue: _selectedCategoryId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.selectCategory,
                      border: const OutlineInputBorder(),
                    ),
                    items: dataProvider.categories.map((c) {
                      return DropdownMenuItem<int?>(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedCategoryId = v),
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
                  const SizedBox(height: 12),

                  // Short description
                  TextFormField(
                    controller: _shortDescCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.shortDescription,
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 2,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? l10n.formFieldRequired : null,
                  ),
                  const SizedBox(height: 12),

                  // Full description
                  TextFormField(
                    controller: _descCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.description,
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 4,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? l10n.formFieldRequired : null,
                  ),
                  const SizedBox(height: 12),

                  // Schedule
                  TextFormField(
                    controller: _scheduleCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.schedule,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Price
                  TextFormField(
                    controller: _priceCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.averagePrice,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Location
                  TextFormField(
                    controller: _locationCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.location,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save button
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
                Expanded(flex: 1, child: imagePreview),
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

