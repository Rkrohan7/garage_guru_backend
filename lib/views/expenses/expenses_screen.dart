import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/api_models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  bool _isLoading = true;
  List<ApiExpense> _expenses = [];
  String _selectedCategory = 'ALL';

  final List<String> _categories = [
    'ALL',
    'RENT',
    'SALARY',
    'UTILITIES',
    'MAINTENANCE',
    'INVENTORY',
    'FUEL',
    'TOOLS',
    'MARKETING',
    'INSURANCE',
    'TAX',
    'OTHER',
  ];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);
    final appState = Provider.of<AppState>(context, listen: false);
    _expenses = await appState.getExpenses();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  List<ApiExpense> get _filteredExpenses {
    if (_selectedCategory == 'ALL') return _expenses;
    return _expenses.where((e) => e.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadExpenses,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildCategoryFilter(),
                Expanded(
                  child: _filteredExpenses.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _loadExpenses,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredExpenses.length,
                            itemBuilder: (context, index) {
                              return _buildExpenseCard(_filteredExpenses[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddExpenseSheet(context),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(category == 'ALL' ? 'All' : _getCategoryDisplay(category)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedCategory = category);
              },
              backgroundColor: AppTheme.surface,
              selectedColor: AppTheme.primary.withValues(alpha: 0.2),
              checkmarkColor: AppTheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 64, color: AppTheme.textTertiary),
          const SizedBox(height: 16),
          Text(
            'No expenses recorded',
            style: TextStyle(
              fontSize: 18,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first expense',
            style: TextStyle(color: AppTheme.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(ApiExpense expense) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => _showExpenseDetails(expense),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getCategoryColor(expense.category).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getCategoryIcon(expense.category),
              color: _getCategoryColor(expense.category),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${expense.categoryDisplay} • ${expense.paymentMethodDisplay}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (expense.vendorName != null)
                  Text(
                    expense.vendorName!,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textTertiary,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.currency(expense.amount),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppTheme.danger,
                ),
              ),
              if (expense.expenseDate != null)
                Text(
                  Formatters.date(expense.expenseDate!),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textTertiary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showExpenseDetails(ApiExpense expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(expense.category).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCategoryIcon(expense.category),
                    color: _getCategoryColor(expense.category),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        expense.categoryDisplay,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Text(
                  Formatters.currency(expense.amount),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.danger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            if (expense.description != null) ...[
              _buildDetailRow('Description', expense.description!),
              const SizedBox(height: 8),
            ],
            _buildDetailRow('Payment Method', expense.paymentMethodDisplay),
            const SizedBox(height: 8),
            if (expense.vendorName != null) ...[
              _buildDetailRow('Vendor', expense.vendorName!),
              const SizedBox(height: 8),
            ],
            if (expense.receiptNumber != null) ...[
              _buildDetailRow('Receipt #', expense.receiptNumber!),
              const SizedBox(height: 8),
            ],
            if (expense.expenseDate != null)
              _buildDetailRow('Date', Formatters.date(expense.expenseDate!)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditExpenseSheet(expense);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmDelete(expense),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.danger,
                    ),
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  void _showAddExpenseSheet(BuildContext context) {
    _showExpenseForm(context, null);
  }

  void _showEditExpenseSheet(ApiExpense expense) {
    _showExpenseForm(context, expense);
  }

  void _showExpenseForm(BuildContext context, ApiExpense? expense) {
    final titleController = TextEditingController(text: expense?.title ?? '');
    final amountController = TextEditingController(
      text: expense?.amount.toStringAsFixed(2) ?? '',
    );
    final descriptionController = TextEditingController(text: expense?.description ?? '');
    final vendorController = TextEditingController(text: expense?.vendorName ?? '');
    final receiptController = TextEditingController(text: expense?.receiptNumber ?? '');

    String selectedCategory = expense?.category ?? 'OTHER';
    String selectedMethod = expense?.paymentMethod ?? 'CASH';
    DateTime selectedDate = expense?.expenseDate ?? DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                    Expanded(
                      child: Text(
                        expense == null ? 'Add Expense' : 'Edit Expense',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: 'Title *',
                          hintText: 'e.g., Monthly Rent, Staff Salary',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Amount *',
                          hintText: '0.00',
                          prefixText: '₹ ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Category',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.skip(1).map((cat) {
                          final isSelected = cat == selectedCategory;
                          return ChoiceChip(
                            label: Text(_getCategoryDisplay(cat)),
                            selected: isSelected,
                            onSelected: (selected) {
                              setSheetState(() => selectedCategory = cat);
                            },
                            selectedColor: _getCategoryColor(cat).withValues(alpha: 0.2),
                            avatar: Icon(
                              _getCategoryIcon(cat),
                              size: 16,
                              color: isSelected ? _getCategoryColor(cat) : AppTheme.textSecondary,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Payment Method',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildMethodChip('CASH', 'Cash', Icons.money, selectedMethod, (m) {
                            setSheetState(() => selectedMethod = m);
                          }),
                          const SizedBox(width: 8),
                          _buildMethodChip('UPI', 'UPI', Icons.qr_code, selectedMethod, (m) {
                            setSheetState(() => selectedMethod = m);
                          }),
                          const SizedBox(width: 8),
                          _buildMethodChip('CARD', 'Card', Icons.credit_card, selectedMethod, (m) {
                            setSheetState(() => selectedMethod = m);
                          }),
                          const SizedBox(width: 8),
                          _buildMethodChip('BANK_TRANSFER', 'Bank', Icons.account_balance, selectedMethod, (m) {
                            setSheetState(() => selectedMethod = m);
                          }),
                        ],
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setSheetState(() => selectedDate = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.border),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, color: AppTheme.textSecondary),
                              const SizedBox(width: 12),
                              Text(
                                Formatters.date(selectedDate),
                                style: const TextStyle(color: AppTheme.textPrimary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          hintText: 'Optional notes',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: vendorController,
                        decoration: InputDecoration(
                          labelText: 'Vendor Name',
                          hintText: 'Optional',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: receiptController,
                        decoration: InputDecoration(
                          labelText: 'Receipt Number',
                          hintText: 'Optional',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (titleController.text.isEmpty || amountController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill required fields')),
                              );
                              return;
                            }

                            final appState = Provider.of<AppState>(context, listen: false);
                            final data = {
                              'title': titleController.text,
                              'amount': double.tryParse(amountController.text) ?? 0,
                              'category': selectedCategory,
                              'paymentMethod': selectedMethod,
                              'expenseDate': selectedDate.toIso8601String().split('T').first,
                            };

                            if (descriptionController.text.isNotEmpty) {
                              data['description'] = descriptionController.text;
                            }
                            if (vendorController.text.isNotEmpty) {
                              data['vendorName'] = vendorController.text;
                            }
                            if (receiptController.text.isNotEmpty) {
                              data['receiptNumber'] = receiptController.text;
                            }

                            bool success;
                            if (expense == null) {
                              final result = await appState.createExpense(data);
                              success = result != null;
                            } else {
                              success = await appState.updateExpense(expense.id, data);
                            }

                            if (success && mounted) {
                              Navigator.pop(sheetContext);
                              _loadExpenses();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(expense == null ? 'Expense added' : 'Expense updated'),
                                  backgroundColor: AppTheme.success,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            expense == null ? 'Add Expense' : 'Update Expense',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMethodChip(
    String value,
    String label,
    IconData icon,
    String selected,
    Function(String) onSelect,
  ) {
    final isSelected = value == selected;
    return Expanded(
      child: InkWell(
        onTap: () => onSelect(value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary.withValues(alpha: 0.1) : AppTheme.surface,
            border: Border.all(
              color: isSelected ? AppTheme.primary : AppTheme.border,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(ApiExpense expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Are you sure you want to delete "${expense.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close bottom sheet
              final appState = Provider.of<AppState>(context, listen: false);
              final success = await appState.deleteExpense(expense.id);
              if (success && mounted) {
                _loadExpenses();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Expense deleted'),
                    backgroundColor: AppTheme.success,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _getCategoryDisplay(String category) {
    switch (category) {
      case 'RENT': return 'Rent';
      case 'SALARY': return 'Salary';
      case 'UTILITIES': return 'Utilities';
      case 'MAINTENANCE': return 'Maintenance';
      case 'INVENTORY': return 'Inventory';
      case 'FUEL': return 'Fuel';
      case 'TOOLS': return 'Tools';
      case 'MARKETING': return 'Marketing';
      case 'INSURANCE': return 'Insurance';
      case 'TAX': return 'Tax';
      case 'OTHER': return 'Other';
      default: return category;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'RENT': return Icons.home;
      case 'SALARY': return Icons.people;
      case 'UTILITIES': return Icons.electrical_services;
      case 'MAINTENANCE': return Icons.build;
      case 'INVENTORY': return Icons.inventory;
      case 'FUEL': return Icons.local_gas_station;
      case 'TOOLS': return Icons.handyman;
      case 'MARKETING': return Icons.campaign;
      case 'INSURANCE': return Icons.shield;
      case 'TAX': return Icons.receipt;
      case 'OTHER': return Icons.more_horiz;
      default: return Icons.receipt;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'RENT': return Colors.blue;
      case 'SALARY': return Colors.green;
      case 'UTILITIES': return Colors.orange;
      case 'MAINTENANCE': return Colors.purple;
      case 'INVENTORY': return Colors.teal;
      case 'FUEL': return Colors.red;
      case 'TOOLS': return Colors.brown;
      case 'MARKETING': return Colors.pink;
      case 'INSURANCE': return Colors.indigo;
      case 'TAX': return Colors.grey;
      case 'OTHER': return Colors.blueGrey;
      default: return Colors.grey;
    }
  }
}
