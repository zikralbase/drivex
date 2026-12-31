import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/widgets/app_button.dart';
import 'package:drivex/core/widgets/empty_state.dart';
import 'package:drivex/features/admin/data/admin_repository.dart';
import 'package:drivex/features/admin/providers/admin_providers.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';

class AdminVehiclesPage extends ConsumerWidget {
  const AdminVehiclesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(adminVehiclesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Vehicles 🚗'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showVehicleForm(context, ref, null),
          ),
        ],
      ),
      body: vehiclesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (vehicles) {
          if (vehicles.isEmpty) {
            return EmptyState(
              emoji: '🚗',
              title: 'No vehicles',
              message: 'Add your first vehicle using the + button.',
              actionLabel: 'Add vehicle',
              onAction: () => _showVehicleForm(context, ref, null),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: vehicles.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final v = vehicles[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: v.primaryImage != null
                        ? NetworkImage(v.primaryImage!)
                        : null,
                    child: v.primaryImage == null
                        ? const Icon(Icons.directions_car)
                        : null,
                  ),
                  title: Text(v.displayName),
                  subtitle: Text(
                    '\$${v.pricePerDay.toStringAsFixed(0)}/day • ${v.type} • ${v.isActive ? 'Active' : 'Hidden'}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _showVehicleForm(context, ref, v),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete vehicle?'),
                              content: const Text(
                                'This will permanently delete the vehicle and its bookings.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await AdminRepository.deleteVehicle(v.id);
                            ref.invalidate(adminVehiclesProvider);
                            ref.invalidate(adminStatsProvider);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showVehicleForm(BuildContext context, WidgetRef ref, Vehicle? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _VehicleForm(vehicle: existing),
    );
  }
}

class _VehicleForm extends ConsumerStatefulWidget {
  const _VehicleForm({this.vehicle});

  final Vehicle? vehicle;

  @override
  ConsumerState<_VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends ConsumerState<_VehicleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _seatsCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _locationsCtrl;

  String _type = 'sedan';
  String _fuel = 'petrol';
  String _transmission = 'automatic';
  bool _isActive = true;
  List<String> _images = [];
  bool _uploading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _nameCtrl = TextEditingController(text: v?.name ?? '');
    _brandCtrl = TextEditingController(text: v?.brand ?? '');
    _yearCtrl = TextEditingController(text: (v?.modelYear ?? 2024).toString());
    _seatsCtrl = TextEditingController(text: (v?.seats ?? 5).toString());
    _priceCtrl =
        TextEditingController(text: (v?.pricePerDay ?? 50).toStringAsFixed(0));
    _descCtrl = TextEditingController(text: v?.description ?? '');
    _locationsCtrl = TextEditingController(
      text: v?.pickupLocations.join(', ') ?? 'Downtown, Airport',
    );
    if (v != null) {
      _type = v.type;
      _fuel = v.fuel;
      _transmission = v.transmission;
      _isActive = v.isActive;
      _images = List<String>.from(v.images);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _yearCtrl.dispose();
    _seatsCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    _locationsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() => _uploading = true);
    try {
      final Uint8List bytes = await picked.readAsBytes();
      final url = await AdminRepository.uploadVehicleImage(
        bytes,
        picked.name,
      );
      setState(() {
        _images.add(url);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final locations = _locationsCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final data = {
      'name': _nameCtrl.text.trim(),
      'brand': _brandCtrl.text.trim(),
      'model_year': int.tryParse(_yearCtrl.text) ?? 2024,
      'type': _type,
      'seats': int.tryParse(_seatsCtrl.text) ?? 5,
      'fuel': _fuel,
      'transmission': _transmission,
      'price_per_day': double.tryParse(_priceCtrl.text) ?? 50,
      'description': _descCtrl.text.trim(),
      'pickup_locations': locations,
      'images': _images,
      'is_active': _isActive,
    };

    try {
      if (widget.vehicle == null) {
        await AdminRepository.addVehicle(data);
      } else {
        await AdminRepository.updateVehicle(widget.vehicle!.id, data);
      }
      ref.invalidate(adminVehiclesProvider);
      ref.invalidate(adminStatsProvider);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.vehicle == null ? 'Add vehicle' : 'Edit vehicle',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _brandCtrl,
                  decoration: const InputDecoration(labelText: 'Brand'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _yearCtrl,
                        decoration: const InputDecoration(labelText: 'Year'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _seatsCtrl,
                        decoration: const InputDecoration(labelText: 'Seats'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _priceCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Price/day'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'sedan', child: Text('sedan')),
                    DropdownMenuItem(value: 'suv', child: Text('suv')),
                    DropdownMenuItem(
                        value: 'hatchback', child: Text('hatchback')),
                    DropdownMenuItem(value: 'van', child: Text('van')),
                    DropdownMenuItem(value: 'pickup', child: Text('pickup')),
                    DropdownMenuItem(value: 'luxury', child: Text('luxury')),
                    DropdownMenuItem(
                        value: 'electric', child: Text('electric')),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? 'sedan'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _fuel,
                        decoration: const InputDecoration(labelText: 'Fuel'),
                        items: const [
                          DropdownMenuItem(
                              value: 'petrol', child: Text('petrol')),
                          DropdownMenuItem(
                              value: 'diesel', child: Text('diesel')),
                          DropdownMenuItem(
                              value: 'hybrid', child: Text('hybrid')),
                          DropdownMenuItem(
                              value: 'electric', child: Text('electric')),
                        ],
                        onChanged: (v) => setState(() => _fuel = v ?? 'petrol'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _transmission,
                        decoration:
                            const InputDecoration(labelText: 'Transmission'),
                        items: const [
                          DropdownMenuItem(
                              value: 'manual', child: Text('manual')),
                          DropdownMenuItem(
                              value: 'automatic', child: Text('automatic')),
                        ],
                        onChanged: (v) =>
                            setState(() => _transmission = v ?? 'automatic'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _locationsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Pickup locations (comma separated)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Text(
                      'Images (${_images.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      icon: _uploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload),
                      label: const Text('Upload image'),
                      onPressed: _uploading ? null : _pickImage,
                    ),
                  ],
                ),
                if (_images.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 80,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _images.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, i) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              _images[i],
                              width: 100,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                width: 100,
                                height: 80,
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.directions_car),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _images.removeAt(i);
                                });
                              },
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(4),
                                child: const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active (visible to customers)'),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: widget.vehicle == null
                      ? 'Add vehicle'
                      : 'Save changes',
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}