import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/api_models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

class RevenueScreen extends StatefulWidget {
  const RevenueScreen({super.key});

  @override
  State<RevenueScreen> createState() => _RevenueScreenState();
}

class _RevenueScreenState extends State<RevenueScreen> {
  bool _isLoading = true;
  String _selectedFilter = 'all'; // all, today, week, month, custom
  DateTime? _startDate;
  DateTime? _endDate;
  ApiRevenueReport _report = ApiRevenueReport.empty();
  List<ApiPayment> _payments = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final appState = Provider.of<AppState>(context, listen: false);

    try {
      _report = await appState.loadRevenueReport();
      _payments = await appState.getPayments();
    } catch (e) {
      // Handle error
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCustomDateRange() async {
    if (_startDate == null || _endDate == null) return;

    setState(() => _isLoading = true);
    final appState = Provider.of<AppState>(context, listen: false);

    try {
      final startStr = _startDate!.toIso8601String().split('T').first;
      final endStr = _endDate!.toIso8601String().split('T').first;
      _report = await appState.getRevenueByDateRange(startStr, endStr);
      _payments = await appState.getPaymentsByDateRange(startStr, endStr);
    } catch (e) {
      // Handle error
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Revenue'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFilterChips(),
                    const SizedBox(height: 16),
                    _buildRevenueCard(),
                    const SizedBox(height: 24),
                    _buildRevenueByType(),
                    const SizedBox(height: 24),
                    _buildRevenueByMethod(),
                    const SizedBox(height: 24),
                    _buildRecentPayments(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('All Time', 'all'),
          const SizedBox(width: 8),
          _buildFilterChip('Today', 'today'),
          const SizedBox(width: 8),
          _buildFilterChip('This Week', 'week'),
          const SizedBox(width: 8),
          _buildFilterChip('This Month', 'month'),
          const SizedBox(width: 8),
          _buildFilterChip('Custom', 'custom'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) async {
        setState(() => _selectedFilter = value);
        if (value == 'custom') {
          await _showDateRangePicker();
        } else {
          await _loadData();
        }
      },
      backgroundColor: AppTheme.surface,
      selectedColor: AppTheme.primary.withValues(alpha: 0.2),
      checkmarkColor: AppTheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Future<void> _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 30)),
              end: DateTime.now(),
            ),
    );

    if (picked != null) {
      _startDate = picked.start;
      _endDate = picked.end;
      await _loadCustomDateRange();
    }
  }

  Widget _buildRevenueCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getFilterLabel(),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Formatters.currency(_getRevenueByFilter()),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Today',
                  Formatters.currency(_report.todayRevenue),
                  Icons.today,
                ),
                Container(width: 1, height: 40, color: Colors.white24),
                _buildStatItem(
                  'This Week',
                  Formatters.currency(_report.weekRevenue),
                  Icons.date_range,
                ),
                Container(width: 1, height: 40, color: Colors.white24),
                _buildStatItem(
                  'This Month',
                  Formatters.currency(_report.monthRevenue),
                  Icons.calendar_month,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.receipt_long, color: Colors.white70, size: 16),
              const SizedBox(width: 8),
              Text(
                '${_report.totalTransactions} total transactions',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildRevenueByType() {
    final total = _report.serviceRevenue +
        _report.sparePartRevenue +
        _report.lubeRevenue +
        _report.otherRevenue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Revenue by Type',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              _buildRevenueTypeRow(
                'Services',
                _report.serviceRevenue,
                total,
                AppTheme.success,
                Icons.build,
              ),
              const Divider(height: 24),
              _buildRevenueTypeRow(
                'Spare Parts',
                _report.sparePartRevenue,
                total,
                AppTheme.primary,
                Icons.settings,
              ),
              const Divider(height: 24),
              _buildRevenueTypeRow(
                'Lubes',
                _report.lubeRevenue,
                total,
                AppTheme.warning,
                Icons.water_drop,
              ),
              const Divider(height: 24),
              _buildRevenueTypeRow(
                'Other',
                _report.otherRevenue,
                total,
                AppTheme.textSecondary,
                Icons.more_horiz,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRevenueTypeRow(
    String label,
    double amount,
    double total,
    Color color,
    IconData icon,
  ) {
    final percentage = total > 0 ? (amount / total * 100) : 0.0;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: color.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              Formatters.currency(amount),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 12, color: color),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRevenueByMethod() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Revenue by Payment Method',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMethodCard(
                'Cash',
                _report.cashRevenue,
                Icons.money,
                AppTheme.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMethodCard(
                'Card',
                _report.cardRevenue,
                Icons.credit_card,
                AppTheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMethodCard(
                'UPI',
                _report.upiRevenue,
                Icons.qr_code,
                AppTheme.warning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMethodCard(
                'Bank',
                _report.bankTransferRevenue,
                Icons.account_balance,
                Colors.indigo,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMethodCard(
    String label,
    double amount,
    IconData icon,
    Color color,
  ) {
    return AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Formatters.currency(amount),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPayments() {
    if (_payments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Payments',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                // Navigate to full payments list
              },
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...(_payments.take(5).map((payment) => _buildPaymentCard(payment))),
      ],
    );
  }

  Widget _buildPaymentCard(ApiPayment payment) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getPaymentMethodColor(payment.paymentMethod)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getPaymentMethodIcon(payment.paymentMethod),
              color: _getPaymentMethodColor(payment.paymentMethod),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.customerName ?? payment.vehicleNumber ?? 'Payment',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${payment.paymentTypeDisplay} • ${payment.paymentMethodDisplay}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.currency(payment.amount),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.success,
                ),
              ),
              if (payment.paymentDate != null)
                Text(
                  Formatters.date(payment.paymentDate!),
                  style: const TextStyle(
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

  String _getFilterLabel() {
    switch (_selectedFilter) {
      case 'today':
        return 'Today\'s Revenue';
      case 'week':
        return 'This Week\'s Revenue';
      case 'month':
        return 'This Month\'s Revenue';
      case 'custom':
        if (_startDate != null && _endDate != null) {
          return '${Formatters.date(_startDate!)} - ${Formatters.date(_endDate!)}';
        }
        return 'Custom Range';
      default:
        return 'Total Revenue';
    }
  }

  double _getRevenueByFilter() {
    switch (_selectedFilter) {
      case 'today':
        return _report.todayRevenue;
      case 'week':
        return _report.weekRevenue;
      case 'month':
        return _report.monthRevenue;
      default:
        return _report.totalRevenue;
    }
  }

  Color _getPaymentMethodColor(String method) {
    switch (method) {
      case 'CASH':
        return AppTheme.success;
      case 'CARD':
        return AppTheme.primary;
      case 'UPI':
        return AppTheme.warning;
      case 'BANK_TRANSFER':
        return Colors.indigo;
      default:
        return AppTheme.textSecondary;
    }
  }

  IconData _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'CASH':
        return Icons.money;
      case 'CARD':
        return Icons.credit_card;
      case 'UPI':
        return Icons.qr_code;
      case 'BANK_TRANSFER':
        return Icons.account_balance;
      default:
        return Icons.payment;
    }
  }
}
