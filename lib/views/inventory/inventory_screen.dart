import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';
import 'inventory_form_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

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

  Future<void> _refreshInventory() async {
    final appState = Provider.of<AppState>(context, listen: false);
    await appState.refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primary,
          tabs: const [
            Tab(
              icon: Icon(Icons.settings, size: 20),
              text: 'Spares',
            ),
            Tab(
              icon: Icon(Icons.water_drop, size: 20),
              text: 'Lubes',
            ),
            Tab(
              icon: Icon(Icons.build, size: 20),
              text: 'Services',
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          SearchField(
            controller: _searchController,
            hintText: 'Search inventory...',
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
                final useApi = appState.useApi && appState.isAuthenticated;
                if (useApi) {
                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildApiSparesList(appState.spareParts, appState),
                      _buildApiLubesList(appState.lubeItems, appState),
                      _buildApiServicesList(appState.serviceItems, appState),
                    ],
                  );
                }
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildItemList(appState.spares, ItemType.spare, appState),
                    _buildItemList(appState.lubes, ItemType.lube, appState),
                    _buildItemList(
                        appState.services, ItemType.labor, appState),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventoryFormScreen(
                initialType: _getCurrentType(),
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }

  ItemType _getCurrentType() {
    switch (_tabController.index) {
      case 0:
        return ItemType.spare;
      case 1:
        return ItemType.lube;
      case 2:
        return ItemType.labor;
      default:
        return ItemType.spare;
    }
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
      return RefreshIndicator(
        onRefresh: _refreshInventory,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: _searchQuery.isEmpty
                  ? 'No ${type.pluralName.toLowerCase()} found'
                  : 'No matching items',
              subtitle: 'Tap the + button to add items',
              action: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InventoryFormScreen(initialType: type),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: Text('Add ${type.displayName}'),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshInventory,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          final item = filteredItems[index];
          return _InventoryItemCard(
            item: item,
            onTap: () => _showItemDetails(item, appState),
          );
        },
      ),
    );
  }

  void _showItemDetails(InventoryItem item, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ItemDetailsSheet(
        item: item,
        onEdit: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventoryFormScreen(editItem: item),
            ),
          );
        },
        onDelete: () {
          Navigator.pop(context);
          _confirmDelete(item, appState);
        },
        onUpdateStock: (newStock) {
          appState.updateStock(item.id, newStock);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Stock updated')),
          );
        },
      ),
    );
  }

  void _confirmDelete(InventoryItem item, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              appState.deleteInventoryItem(item.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Item deleted')),
              );
            },
            child:
                const Text('Delete', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }

  // ==================== API METHODS ====================

  Widget _buildApiSparesList(List<ApiSparePart> items, AppState appState) {
    List<ApiSparePart> filteredItems = items;
    if (_searchQuery.isNotEmpty) {
      filteredItems = items.where((item) {
        final q = _searchQuery.toLowerCase();
        return item.name.toLowerCase().contains(q) ||
            (item.partNumber?.toLowerCase().contains(q) ?? false) ||
            (item.manufacturer?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    if (filteredItems.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshInventory,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: _searchQuery.isEmpty ? 'No spares found' : 'No matching items',
              subtitle: 'Tap the + button to add items',
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshInventory,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          final item = filteredItems[index];
          return _ApiSpareCard(
            item: item,
            onTap: () => _showApiSpareDetails(item, appState),
          );
        },
      ),
    );
  }

  Widget _buildApiLubesList(List<ApiLube> items, AppState appState) {
    List<ApiLube> filteredItems = items;
    if (_searchQuery.isNotEmpty) {
      filteredItems = items.where((item) {
        final q = _searchQuery.toLowerCase();
        return item.name.toLowerCase().contains(q) ||
            (item.partNumber?.toLowerCase().contains(q) ?? false) ||
            (item.manufacturer?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    if (filteredItems.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshInventory,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: _searchQuery.isEmpty ? 'No lubes found' : 'No matching items',
              subtitle: 'Tap the + button to add items',
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshInventory,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          final item = filteredItems[index];
          return _ApiLubeCard(
            item: item,
            onTap: () => _showApiLubeDetails(item, appState),
          );
        },
      ),
    );
  }

  Widget _buildApiServicesList(List<ApiServiceItem> items, AppState appState) {
    List<ApiServiceItem> filteredItems = items;
    if (_searchQuery.isNotEmpty) {
      filteredItems = items.where((item) {
        final q = _searchQuery.toLowerCase();
        return item.name.toLowerCase().contains(q);
      }).toList();
    }

    if (filteredItems.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshInventory,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: _searchQuery.isEmpty ? 'No services found' : 'No matching items',
              subtitle: 'Tap the + button to add items',
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshInventory,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          final item = filteredItems[index];
          return _ApiServiceCard(
            item: item,
            onTap: () => _showApiServiceDetails(item, appState),
          );
        },
      ),
    );
  }

  void _showApiSpareDetails(ApiSparePart item, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ApiItemDetailsSheet(
        name: item.name,
        partNumber: item.partNumber,
        manufacturer: item.manufacturer,
        sellPrice: item.sellPrice,
        buyPrice: item.buyPrice,
        stock: item.stock,
        minStock: item.minStock,
        unit: item.unit ?? 'pcs',
        itemType: 'spare',
        onEdit: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventoryFormScreen(
                editItemId: item.id,
                initialType: ItemType.spare,
                editItem: InventoryItem(
                  id: item.id,
                  type: ItemType.spare,
                  name: item.name,
                  partNumber: item.partNumber,
                  manufacturer: item.manufacturer,
                  stock: item.stock,
                  buyPrice: item.buyPrice ?? 0,
                  sellPrice: item.sellPrice ?? 0,
                  minStock: item.minStock ?? 0,
                  unit: UnitOfMeasurement.piece,
                ),
              ),
            ),
          );
        },
        onDelete: () async {
          Navigator.pop(context);
          final success = await appState.deleteSparePart(item.id);
          if (success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Item deleted')),
            );
          }
        },
        onUpdateStock: (newStock) async {
          // Include all required fields for API
          await appState.updateSparePart(item.id, {
            'itemName': item.name,
            'stockQuantity': newStock.toInt(),
            'manufacturer': item.manufacturer,
            'partNo': item.partNumber,
            'minStockAlert': item.minStock ?? 0,
            'purchasePrice': item.buyPrice ?? 0,
            'sellingPrice': item.sellPrice ?? 0,
          });
          if (mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Stock updated')),
            );
          }
        },
      ),
    );
  }

  void _showApiLubeDetails(ApiLube item, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ApiItemDetailsSheet(
        name: item.name,
        partNumber: item.partNumber,
        manufacturer: item.manufacturer,
        sellPrice: item.sellPrice,
        buyPrice: item.buyPrice,
        stock: item.stock,
        minStock: item.minStock,
        unit: item.unit ?? 'L',
        itemType: 'lube',
        onEdit: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventoryFormScreen(
                editItemId: item.id,
                initialType: ItemType.lube,
                editItem: InventoryItem(
                  id: item.id,
                  type: ItemType.lube,
                  name: item.name,
                  partNumber: item.partNumber,
                  manufacturer: item.manufacturer,
                  stock: item.stock,
                  buyPrice: item.buyPrice ?? 0,
                  sellPrice: item.sellPrice ?? 0,
                  minStock: item.minStock ?? 0,
                  unit: UnitOfMeasurement.liter,
                ),
              ),
            ),
          );
        },
        onDelete: () async {
          Navigator.pop(context);
          final success = await appState.deleteLube(item.id);
          if (success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Item deleted')),
            );
          }
        },
        onUpdateStock: (newStock) async {
          // Include all required fields for API
          await appState.updateLube(item.id, {
            'itemName': item.name,
            'stockQuantity': newStock.toInt(),
            'manufacturer': item.manufacturer,
            'partNo': item.partNumber,
            'minStockAlert': item.minStock ?? 0,
            'purchasePrice': item.buyPrice ?? 0,
            'sellingPrice': item.sellPrice ?? 0,
          });
          if (mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Stock updated')),
            );
          }
        },
      ),
    );
  }

  void _showApiServiceDetails(ApiServiceItem item, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ApiItemDetailsSheet(
        name: item.name,
        sellPrice: item.price,
        buyPrice: 0,
        stock: -1, // Infinite stock for services
        minStock: 0,
        unit: 'job',
        itemType: 'service',
        onEdit: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventoryFormScreen(
                editItemId: item.id,
                initialType: ItemType.labor,
                editItem: InventoryItem(
                  id: item.id,
                  type: ItemType.labor,
                  name: item.name,
                  stock: double.infinity,
                  buyPrice: 0,
                  sellPrice: item.price ?? 0,
                  minStock: 0,
                  unit: UnitOfMeasurement.service,
                ),
              ),
            ),
          );
        },
        onDelete: () async {
          Navigator.pop(context);
          final success = await appState.deleteService(item.id);
          if (success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Service deleted')),
            );
          }
        },
        onUpdateStock: null,
      ),
    );
  }
}

class _InventoryItemCard extends StatelessWidget {
  final InventoryItem item;
  final VoidCallback onTap;

  const _InventoryItemCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getTypeColor(item.type).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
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
                    fontWeight: FontWeight.w600,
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
                const SizedBox(height: 6),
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
                    if (item.manufacturer != null) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.manufacturer!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textTertiary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!item.hasInfiniteStock)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: item.isLowStock
                    ? AppTheme.warningLight
                    : AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    Formatters.quantity(item.stock),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: item.isLowStock
                          ? AppTheme.warning
                          : AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    item.unit.displayName,
                    style: TextStyle(
                      fontSize: 10,
                      color: item.isLowStock
                          ? AppTheme.warning
                          : AppTheme.textTertiary,
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.successLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.all_inclusive,
                color: AppTheme.success,
                size: 20,
              ),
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

class _ItemDetailsSheet extends StatefulWidget {
  final InventoryItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Function(double) onUpdateStock;

  const _ItemDetailsSheet({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onUpdateStock,
  });

  @override
  State<_ItemDetailsSheet> createState() => _ItemDetailsSheetState();
}

class _ItemDetailsSheetState extends State<_ItemDetailsSheet> {
  late TextEditingController _stockController;
  bool _isEditingStock = false;

  @override
  void initState() {
    super.initState();
    _stockController = TextEditingController(
      text: Formatters.quantity(widget.item.stock),
    );
  }

  @override
  void dispose() {
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.item.partNumber != null)
                      Text(
                        widget.item.partNumber!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textTertiary,
                        ),
                      ),
                  ],
                ),
              ),
              ItemTypeBadge(type: widget.item.type),
            ],
          ),
          const SizedBox(height: 20),

          // Details
          _buildDetailRow('Selling Price', Formatters.currency(widget.item.sellPrice)),
          _buildDetailRow('Purchase Price', Formatters.currency(widget.item.buyPrice)),
          if (widget.item.manufacturer != null)
            _buildDetailRow('Manufacturer', widget.item.manufacturer!),
          _buildDetailRow('Unit', widget.item.unit.displayName),

          if (!widget.item.hasInfiniteStock) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Stock Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Current Stock',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (_isEditingStock)
                  Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _stockController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                          ),
                          autofocus: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          final newStock =
                              double.tryParse(_stockController.text) ?? 0;
                          widget.onUpdateStock(newStock);
                        },
                        icon: const Icon(Icons.check, color: AppTheme.success),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isEditingStock = false;
                            _stockController.text =
                                Formatters.quantity(widget.item.stock);
                          });
                        },
                        icon: const Icon(Icons.close, color: AppTheme.danger),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Text(
                        '${Formatters.quantity(widget.item.stock)} ${widget.item.unit.displayName}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: widget.item.isLowStock
                              ? AppTheme.warning
                              : AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isEditingStock = true;
                          });
                        },
                        icon: const Icon(Icons.edit, size: 20),
                        color: AppTheme.primary,
                      ),
                    ],
                  ),
              ],
            ),
            _buildDetailRow(
              'Min Stock Alert',
              '${Formatters.quantity(widget.item.minStock)} ${widget.item.unit.displayName}',
            ),
          ],

          const SizedBox(height: 24),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onEdit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.danger,
                    side: const BorderSide(color: AppTheme.danger),
                  ),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== API CARD WIDGETS ====================

class _ApiSpareCard extends StatelessWidget {
  final ApiSparePart item;
  final VoidCallback onTap;

  const _ApiSpareCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.settings, color: AppTheme.primary),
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
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (item.partNumber != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.partNumber!,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      Formatters.currency(item.sellPrice ?? 0),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                    if (item.manufacturer != null) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.manufacturer!,
                          style: const TextStyle(fontSize: 11, color: AppTheme.textTertiary),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: item.isLowStock ? AppTheme.warningLight : AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  Formatters.quantity(item.stock),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: item.isLowStock ? AppTheme.warning : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  item.unit ?? 'pcs',
                  style: TextStyle(
                    fontSize: 10,
                    color: item.isLowStock ? AppTheme.warning : AppTheme.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApiLubeCard extends StatelessWidget {
  final ApiLube item;
  final VoidCallback onTap;

  const _ApiLubeCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.water_drop, color: AppTheme.warning),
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
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (item.partNumber != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.partNumber!,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      Formatters.currency(item.sellPrice ?? 0),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                    if (item.manufacturer != null) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.manufacturer!,
                          style: const TextStyle(fontSize: 11, color: AppTheme.textTertiary),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: item.isLowStock ? AppTheme.warningLight : AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  Formatters.quantity(item.stock),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: item.isLowStock ? AppTheme.warning : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  item.unit ?? 'L',
                  style: TextStyle(
                    fontSize: 10,
                    color: item.isLowStock ? AppTheme.warning : AppTheme.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApiServiceCard extends StatelessWidget {
  final ApiServiceItem item;
  final VoidCallback onTap;

  const _ApiServiceCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.build, color: AppTheme.success),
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
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.currency(item.price ?? 0),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.successLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.all_inclusive, color: AppTheme.success, size: 20),
          ),
        ],
      ),
    );
  }
}

class _ApiItemDetailsSheet extends StatefulWidget {
  final String name;
  final String? partNumber;
  final String? manufacturer;
  final double? sellPrice;
  final double? buyPrice;
  final double stock;
  final double? minStock;
  final String unit;
  final String itemType;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;
  final Function(double)? onUpdateStock;

  const _ApiItemDetailsSheet({
    required this.name,
    this.partNumber,
    this.manufacturer,
    this.sellPrice,
    this.buyPrice,
    required this.stock,
    this.minStock,
    required this.unit,
    required this.itemType,
    this.onEdit,
    required this.onDelete,
    this.onUpdateStock,
  });

  @override
  State<_ApiItemDetailsSheet> createState() => _ApiItemDetailsSheetState();
}

class _ApiItemDetailsSheetState extends State<_ApiItemDetailsSheet> {
  late TextEditingController _stockController;
  bool _isEditingStock = false;

  @override
  void initState() {
    super.initState();
    _stockController = TextEditingController(
      text: widget.stock >= 0 ? Formatters.quantity(widget.stock) : '',
    );
  }

  @override
  void dispose() {
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasStock = widget.stock >= 0;
    final isLowStock = hasStock && widget.stock <= (widget.minStock ?? 0);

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    if (widget.partNumber != null)
                      Text(
                        widget.partNumber!,
                        style: const TextStyle(fontSize: 14, color: AppTheme.textTertiary),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getTypeColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.itemType.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getTypeColor(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildDetailRow('Selling Price', Formatters.currency(widget.sellPrice ?? 0)),
          if ((widget.buyPrice ?? 0) > 0)
            _buildDetailRow('Purchase Price', Formatters.currency(widget.buyPrice ?? 0)),
          if (widget.manufacturer != null)
            _buildDetailRow('Manufacturer', widget.manufacturer!),
          _buildDetailRow('Unit', widget.unit),
          if (hasStock) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Current Stock',
                  style: TextStyle(fontWeight: FontWeight.w500, color: AppTheme.textSecondary),
                ),
                if (_isEditingStock)
                  Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _stockController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          ),
                          autofocus: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          final newStock = double.tryParse(_stockController.text) ?? 0;
                          widget.onUpdateStock?.call(newStock);
                        },
                        icon: const Icon(Icons.check, color: AppTheme.success),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isEditingStock = false;
                            _stockController.text = Formatters.quantity(widget.stock);
                          });
                        },
                        icon: const Icon(Icons.close, color: AppTheme.danger),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Text(
                        '${Formatters.quantity(widget.stock)} ${widget.unit}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isLowStock ? AppTheme.warning : AppTheme.textPrimary,
                        ),
                      ),
                      if (widget.onUpdateStock != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => setState(() => _isEditingStock = true),
                          icon: const Icon(Icons.edit, size: 20),
                          color: AppTheme.primary,
                        ),
                      ],
                    ],
                  ),
              ],
            ),
            _buildDetailRow('Min Stock Alert', '${Formatters.quantity(widget.minStock ?? 0)} ${widget.unit}'),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              if (widget.onEdit != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onEdit,
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.danger,
                    side: const BorderSide(color: AppTheme.danger),
                  ),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getTypeColor() {
    switch (widget.itemType) {
      case 'spare':
        return AppTheme.primary;
      case 'lube':
        return AppTheme.warning;
      case 'service':
        return AppTheme.success;
      default:
        return AppTheme.primary;
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}
