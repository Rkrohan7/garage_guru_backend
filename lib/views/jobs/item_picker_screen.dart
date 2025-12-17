import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

class ItemPickerScreen extends StatefulWidget {
  final String jobId;
  final bool useApi;

  const ItemPickerScreen({super.key, required this.jobId, this.useApi = false});

  @override
  State<ItemPickerScreen> createState() => _ItemPickerScreenState();
}

class _ItemPickerScreenState extends State<ItemPickerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Uuid _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Items'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primary,
          tabs: const [
            Tab(
              icon: Icon(Icons.build, size: 20),
              text: 'Services',
            ),
            Tab(
              icon: Icon(Icons.settings, size: 20),
              text: 'Spares',
            ),
            Tab(
              icon: Icon(Icons.water_drop, size: 20),
              text: 'Lubes',
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          SearchField(
            controller: _searchController,
            hintText: 'Search items...',
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            onClear: () {
              setState(() {
                _searchQuery = '';
              });
            },
          ),
          Expanded(
            child: Consumer<AppState>(
              builder: (context, appState, child) {
                if (widget.useApi) {
                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildApiItemList(appState.serviceItems, 'labor', appState),
                      _buildApiItemList(appState.spareParts, 'spare', appState),
                      _buildApiItemList(appState.lubeItems, 'lube', appState),
                    ],
                  );
                }
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildItemList(appState.services, ItemType.labor, appState),
                    _buildItemList(appState.spares, ItemType.spare, appState),
                    _buildItemList(appState.lubes, ItemType.lube, appState),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemList(
    List<InventoryItem> items,
    ItemType type,
    AppState appState,
  ) {
    List<InventoryItem> filteredItems = items;
    if (_searchQuery.isNotEmpty) {
      filteredItems = items.where((item) {
        final q = _searchQuery.toLowerCase();
        return item.name.toLowerCase().contains(q) ||
            (item.partNumber?.toLowerCase().contains(q) ?? false) ||
            (item.manufacturer?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    if (filteredItems.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: _searchQuery.isEmpty
            ? 'No ${type.pluralName.toLowerCase()} found'
            : 'No matching items',
        subtitle: 'Add items from the Inventory section',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        return _ItemTile(
          item: item,
          onTap: () => _showAddItemDialog(item, appState),
        );
      },
    );
  }

  void _showAddItemDialog(InventoryItem item, AppState appState) {
    final qtyController = TextEditingController(text: '1');
    final priceController = TextEditingController(
      text: item.sellPrice.toStringAsFixed(2),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _getTypeColor(item.type).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getTypeIcon(item.type),
                    color: _getTypeColor(item.type),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.partNumber != null)
                        Text(
                          item.partNumber!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: qtyController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      suffixText: item.unit.displayName,
                    ),
                    autofocus: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Unit Price',
                      prefixText: '₹ ',
                    ),
                  ),
                ),
              ],
            ),
            if (!item.hasInfiniteStock) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: item.isLowStock
                      ? AppTheme.warningLight
                      : AppTheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.inventory,
                      size: 16,
                      color: item.isLowStock
                          ? AppTheme.warning
                          : AppTheme.textTertiary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Available Stock: ${Formatters.quantity(item.stock)} ${item.unit.displayName}',
                      style: TextStyle(
                        fontSize: 13,
                        color: item.isLowStock
                            ? AppTheme.warning
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final qty = double.tryParse(qtyController.text) ?? 1;
                  final price = double.tryParse(priceController.text) ?? 0;

                  final jobItem = JobItem(
                    id: _uuid.v4(),
                    inventoryItemId: item.id,
                    name: item.name,
                    type: item.type,
                    quantity: qty,
                    unitPrice: price,
                    unit: item.unit,
                  );

                  appState.addJobItem(widget.jobId, jobItem);
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${item.name} added')),
                  );
                },
                child: const Text('Add to Job'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(ItemType type) {
    switch (type) {
      case ItemType.spare:
        return AppTheme.primary;
      case ItemType.lube:
        return AppTheme.warning;
      case ItemType.labor:
        return AppTheme.success;
    }
  }

  IconData _getTypeIcon(ItemType type) {
    switch (type) {
      case ItemType.spare:
        return Icons.settings;
      case ItemType.lube:
        return Icons.water_drop;
      case ItemType.labor:
        return Icons.build;
    }
  }

  // ==================== API METHODS ====================

  Widget _buildApiItemList<T>(List<T> items, String itemType, AppState appState) {
    List<T> filteredItems = items;
    if (_searchQuery.isNotEmpty) {
      filteredItems = items.where((item) {
        final q = _searchQuery.toLowerCase();
        if (item is ApiServiceItem) {
          return item.name.toLowerCase().contains(q);
        } else if (item is ApiSparePart) {
          return item.name.toLowerCase().contains(q) ||
              (item.partNumber?.toLowerCase().contains(q) ?? false);
        } else if (item is ApiLube) {
          return item.name.toLowerCase().contains(q) ||
              (item.manufacturer?.toLowerCase().contains(q) ?? false);
        }
        return false;
      }).toList();
    }

    if (filteredItems.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: _searchQuery.isEmpty ? 'No items found' : 'No matching items',
        subtitle: 'Add items from the Inventory section',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        return _buildApiItemTile(item, itemType, appState);
      },
    );
  }

  Widget _buildApiItemTile<T>(T item, String itemType, AppState appState) {
    String name = '';
    String? subtitle;
    double price = 0;
    Color color = AppTheme.primary;
    IconData icon = Icons.settings;

    if (item is ApiServiceItem) {
      name = item.name;
      price = item.price ?? 0;
      color = AppTheme.success;
      icon = Icons.build;
    } else if (item is ApiSparePart) {
      name = item.name;
      subtitle = item.partNumber;
      price = item.sellPrice ?? 0;
      color = AppTheme.primary;
      icon = Icons.settings;
    } else if (item is ApiLube) {
      name = item.name;
      subtitle = item.manufacturer;
      price = item.sellPrice ?? 0;
      color = AppTheme.warning;
      icon = Icons.water_drop;
    }

    return AppCard(
      onTap: () => _showAddApiItemDialog(item, itemType, appState),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textTertiary,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            Formatters.currency(price),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddApiItemDialog<T>(T item, String itemType, AppState appState) {
    String name = '';
    String? itemCode;
    String? stockId;
    double price = 0;
    String unit = 'pcs';
    double? availableStock;
    bool isLowStock = false;
    Color color = AppTheme.primary;
    IconData icon = Icons.settings;

    // Map itemType to API item type
    String apiItemType;
    if (item is ApiServiceItem) {
      name = item.name;
      stockId = item.id;
      price = item.price ?? 0;
      unit = 'job';
      color = AppTheme.success;
      icon = Icons.build;
      apiItemType = 'SERVICE';
    } else if (item is ApiSparePart) {
      name = item.name;
      itemCode = item.partNumber;
      stockId = item.id;
      price = item.sellPrice ?? 0;
      unit = item.unit ?? 'pcs';
      availableStock = item.stock;
      isLowStock = item.isLowStock;
      color = AppTheme.primary;
      icon = Icons.settings;
      apiItemType = 'SPARE_PART';
    } else if (item is ApiLube) {
      name = item.name;
      stockId = item.id;
      price = item.sellPrice ?? 0;
      unit = item.unit ?? 'L';
      availableStock = item.stock;
      isLowStock = item.isLowStock;
      color = AppTheme.warning;
      icon = Icons.water_drop;
      apiItemType = 'LUBE';
    } else {
      apiItemType = 'OTHER';
    }

    final qtyController = TextEditingController(text: '1');
    final priceController = TextEditingController(text: price.toStringAsFixed(2));

    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                          if (itemCode != null)
                            Text(
                              itemCode,
                              style: const TextStyle(fontSize: 13, color: AppTheme.textTertiary),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: 'Quantity', suffixText: unit),
                        autofocus: true,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Unit Price', prefixText: '₹ '),
                      ),
                    ),
                  ],
                ),
                if (availableStock != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isLowStock ? AppTheme.warningLight : AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.inventory,
                          size: 16,
                          color: isLowStock ? AppTheme.warning : AppTheme.textTertiary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Available Stock: ${Formatters.quantity(availableStock)} $unit',
                          style: TextStyle(
                            fontSize: 13,
                            color: isLowStock ? AppTheme.warning : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () async {
                      setModalState(() => isLoading = true);

                      final qty = double.tryParse(qtyController.text) ?? 1;
                      final unitPrice = double.tryParse(priceController.text) ?? 0;

                      // Build item data for API
                      final itemData = <String, dynamic>{
                        'itemType': apiItemType,
                        'itemName': name,
                        if (itemCode != null) 'itemCode': itemCode,
                        'quantity': qty,
                        'unitPrice': unitPrice,
                      };

                      // Add stock ID based on item type
                      if (apiItemType == 'SPARE_PART' && stockId != null) {
                        itemData['sparePartStockId'] = int.tryParse(stockId) ?? stockId;
                      } else if (apiItemType == 'LUBE' && stockId != null) {
                        itemData['lubesStockId'] = int.tryParse(stockId) ?? stockId;
                      } else if (apiItemType == 'SERVICE' && stockId != null) {
                        itemData['serviceStockId'] = int.tryParse(stockId) ?? stockId;
                      }

                      // Call API to add item
                      final result = await appState.addJobCardItem(widget.jobId, itemData);

                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                        if (result != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$name added'),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to add $name: ${appState.error ?? "Unknown error"}'),
                              backgroundColor: AppTheme.danger,
                            ),
                          );
                        }
                      }
                    },
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Add to Job'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final InventoryItem item;
  final VoidCallback onTap;

  const _ItemTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getTypeColor(item.type).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getTypeIcon(item.type),
              color: _getTypeColor(item.type),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (item.partNumber != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.partNumber!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textTertiary,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      Formatters.currency(item.sellPrice),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                    if (!item.hasInfiniteStock) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: item.isLowStock
                              ? AppTheme.warningLight
                              : AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Stock: ${Formatters.quantity(item.stock)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: item.isLowStock
                                ? AppTheme.warning
                                : AppTheme.textTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.add_circle_outline,
            color: AppTheme.primary,
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(ItemType type) {
    switch (type) {
      case ItemType.spare:
        return AppTheme.primary;
      case ItemType.lube:
        return AppTheme.warning;
      case ItemType.labor:
        return AppTheme.success;
    }
  }

  IconData _getTypeIcon(ItemType type) {
    switch (type) {
      case ItemType.spare:
        return Icons.settings;
      case ItemType.lube:
        return Icons.water_drop;
      case ItemType.labor:
        return Icons.build;
    }
  }
}
