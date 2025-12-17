import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';

class InventoryFormScreen extends StatefulWidget {
  final InventoryItem? editItem;
  final String? editItemId;  // API item ID for editing
  final ItemType? initialType;

  const InventoryFormScreen({
    super.key,
    this.editItem,
    this.editItemId,
    this.initialType,
  });

  @override
  State<InventoryFormScreen> createState() => _InventoryFormScreenState();
}

class _InventoryFormScreenState extends State<InventoryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _partNumberController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _stockController = TextEditingController();
  final _buyPriceController = TextEditingController();
  final _sellPriceController = TextEditingController();
  final _minStockController = TextEditingController();

  ItemType _selectedType = ItemType.spare;
  UnitOfMeasurement _selectedUnit = UnitOfMeasurement.piece;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.editItem != null) {
      final item = widget.editItem!;
      _nameController.text = item.name;
      _partNumberController.text = item.partNumber ?? '';
      _manufacturerController.text = item.manufacturer ?? '';
      _stockController.text = item.stock.toString();
      _buyPriceController.text = item.buyPrice.toString();
      _sellPriceController.text = item.sellPrice.toString();
      _minStockController.text = item.minStock.toString();
      _selectedType = item.type;
      _selectedUnit = item.unit;
    } else {
      _selectedType = widget.initialType ?? ItemType.spare;
      _stockController.text = '0';
      _minStockController.text = '5';
      _buyPriceController.text = '0';
      _sellPriceController.text = '0';

      // Set default unit based on type
      if (_selectedType == ItemType.lube) {
        _selectedUnit = UnitOfMeasurement.liter;
      } else if (_selectedType == ItemType.labor) {
        _selectedUnit = UnitOfMeasurement.service;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _partNumberController.dispose();
    _manufacturerController.dispose();
    _stockController.dispose();
    _buyPriceController.dispose();
    _sellPriceController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editItem != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Item' : 'Add Item'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Item Type Selection
              const Text(
                'Item Type',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _TypeButton(
                    label: 'Spare',
                    icon: Icons.settings,
                    color: AppTheme.primary,
                    isSelected: _selectedType == ItemType.spare,
                    onTap: () {
                      setState(() {
                        _selectedType = ItemType.spare;
                        _selectedUnit = UnitOfMeasurement.piece;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _TypeButton(
                    label: 'Lube',
                    icon: Icons.water_drop,
                    color: AppTheme.warning,
                    isSelected: _selectedType == ItemType.lube,
                    onTap: () {
                      setState(() {
                        _selectedType = ItemType.lube;
                        _selectedUnit = UnitOfMeasurement.liter;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _TypeButton(
                    label: 'Service',
                    icon: Icons.build,
                    color: AppTheme.success,
                    isSelected: _selectedType == ItemType.labor,
                    onTap: () {
                      setState(() {
                        _selectedType = ItemType.labor;
                        _selectedUnit = UnitOfMeasurement.service;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Basic Info
              _buildSectionHeader('Basic Information'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  hintText: 'e.g., Engine Oil 10W40',
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter item name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _partNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Part Number',
                        hintText: 'e.g., OIL-10W40-1L',
                      ),
                      textCapitalization: TextCapitalization.characters,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _manufacturerController,
                      decoration: const InputDecoration(
                        labelText: 'Manufacturer',
                        hintText: 'e.g., Castrol',
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Pricing
              _buildSectionHeader('Pricing'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _buyPriceController,
                      decoration: const InputDecoration(
                        labelText: 'Purchase Price *',
                        prefixText: '₹ ',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _sellPriceController,
                      decoration: const InputDecoration(
                        labelText: 'Selling Price *',
                        prefixText: '₹ ',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Stock (not for services)
              if (_selectedType != ItemType.labor) ...[
                _buildSectionHeader('Stock Management'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        decoration: const InputDecoration(
                          labelText: 'Current Stock *',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _minStockController,
                        decoration: const InputDecoration(
                          labelText: 'Min Stock Alert',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // Unit of Measurement
              _buildSectionHeader('Unit of Measurement'),
              const SizedBox(height: 12),
              DropdownButtonFormField<UnitOfMeasurement>(
                initialValue: _selectedUnit,
                decoration: const InputDecoration(
                  labelText: 'Unit',
                ),
                items: _getAvailableUnits().map((unit) {
                  return DropdownMenuItem(
                    value: unit,
                    child: Text(unit.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedUnit = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 32),

              // Margin Preview
              if (_buyPriceController.text.isNotEmpty &&
                  _sellPriceController.text.isNotEmpty) ...[
                _buildMarginPreview(),
                const SizedBox(height: 24),
              ],

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEditing ? 'Update Item' : 'Add Item',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
    );
  }

  List<UnitOfMeasurement> _getAvailableUnits() {
    switch (_selectedType) {
      case ItemType.spare:
        return [
          UnitOfMeasurement.piece,
          UnitOfMeasurement.set,
          UnitOfMeasurement.pair,
        ];
      case ItemType.lube:
        return [
          UnitOfMeasurement.liter,
          UnitOfMeasurement.ml,
          UnitOfMeasurement.kg,
          UnitOfMeasurement.gram,
        ];
      case ItemType.labor:
        return [
          UnitOfMeasurement.service,
        ];
    }
  }

  Widget _buildMarginPreview() {
    final buyPrice = double.tryParse(_buyPriceController.text) ?? 0;
    final sellPrice = double.tryParse(_sellPriceController.text) ?? 0;
    final margin = sellPrice - buyPrice;
    final marginPercent = buyPrice > 0 ? (margin / buyPrice) * 100 : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: margin >= 0 ? AppTheme.successLight : AppTheme.dangerLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: margin >= 0
              ? AppTheme.success.withValues(alpha: 0.3)
              : AppTheme.danger.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profit Margin',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '₹${margin.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: margin >= 0 ? AppTheme.success : AppTheme.danger,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: margin >= 0 ? AppTheme.success : AppTheme.danger,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${marginPercent.toStringAsFixed(1)}%',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final appState = context.read<AppState>();
      bool success = false;

      // Determine if editing (either editItem or editItemId provided)
      final isEditing = widget.editItem != null || widget.editItemId != null;
      final itemId = widget.editItemId ?? widget.editItem?.id;

      // Build data map based on item type
      switch (_selectedType) {
        case ItemType.spare:
          final data = {
            'itemName': _nameController.text,
            'manufacturer': _manufacturerController.text.isEmpty
                ? null
                : _manufacturerController.text,
            'partNo': _partNumberController.text.isEmpty
                ? null
                : _partNumberController.text,
            'stockQuantity': int.tryParse(_stockController.text) ?? 0,
            'minStockAlert': int.tryParse(_minStockController.text) ?? 5,
            'purchasePrice': double.tryParse(_buyPriceController.text) ?? 0,
            'sellingPrice': double.tryParse(_sellPriceController.text) ?? 0,
          };
          data.removeWhere((key, value) => value == null);

          if (isEditing && itemId != null) {
            success = await appState.updateSparePart(itemId, data);
          } else {
            success = await appState.createSparePart(data);
          }
          break;

        case ItemType.lube:
          final data = {
            'itemName': _nameController.text,
            'manufacturer': _manufacturerController.text.isEmpty
                ? null
                : _manufacturerController.text,
            'partNo': _partNumberController.text.isEmpty
                ? null
                : _partNumberController.text,
            'stockQuantity': int.tryParse(_stockController.text) ?? 0,
            'minStockAlert': int.tryParse(_minStockController.text) ?? 5,
            'purchasePrice': double.tryParse(_buyPriceController.text) ?? 0,
            'sellingPrice': double.tryParse(_sellPriceController.text) ?? 0,
          };
          data.removeWhere((key, value) => value == null);

          if (isEditing && itemId != null) {
            success = await appState.updateLube(itemId, data);
          } else {
            success = await appState.createLube(data);
          }
          break;

        case ItemType.labor:
          final data = {
            'name': _nameController.text,
            'price': double.tryParse(_sellPriceController.text) ?? 0,
          };

          if (isEditing && itemId != null) {
            success = await appState.updateService(itemId, data);
          } else {
            success = await appState.createService(data);
          }
          break;
      }

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEditing
                    ? 'Item updated successfully'
                    : 'Item added successfully',
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save item: ${appState.error ?? "Unknown error"}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.1) : AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : AppTheme.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? color : AppTheme.textSecondary,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? color : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
