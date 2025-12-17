import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';
import '../jobs/job_form_screen.dart';
import '../jobs/job_list_screen.dart';
import '../jobs/job_details_screen.dart';
import '../inventory/inventory_form_screen.dart';
import '../revenue/revenue_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load cashbook data when dashboard is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = Provider.of<AppState>(context, listen: false);
      if (appState.isAuthenticated) {
        appState.loadCashbook();
      }
    });
  }

  Future<void> _refreshData(AppState appState) async {
    await appState.refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () => _refreshData(appState),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, appState),
                    const SizedBox(height: 16),
                    _buildStatusCards(context, appState),
                    const SizedBox(height: 24),
                    _buildQuickActions(context),
                    const SizedBox(height: 24),
                    _buildFinancialOverview(context, appState),
                    const SizedBox(height: 24),
                    _buildLowStockAlert(context, appState),
                    const SizedBox(height: 24),
                    _buildRecentJobs(context, appState),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AppState appState) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.garage,
                    color: AppTheme.primary,
                    size: 28,
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appState.profile.shopName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'Welcome back!',
                  style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // Notifications or search
            },
            icon: const Icon(Icons.notifications_outlined),
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCards(BuildContext context, AppState appState) {
    final pendingCount = appState.pendingJobCards.length;
    final inProgressCount = appState.inProgressJobCards.length;
    final completedCount = appState.completedJobCards.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          StatCard(
            title: 'Pending',
            value: pendingCount.toString(),
            icon: Icons.pending_outlined,
            color: AppTheme.statusOpen,
            onTap: () => _navigateToJobList(context, JobStatus.pending),
          ),
          const SizedBox(width: 12),
          StatCard(
            title: 'In Progress',
            value: inProgressCount.toString(),
            icon: Icons.work_outline,
            color: AppTheme.statusCompleted,
            onTap: () => _navigateToJobList(context, JobStatus.inProgress),
          ),
          const SizedBox(width: 12),
          StatCard(
            title: 'Completed',
            value: completedCount.toString(),
            icon: Icons.check_circle_outline,
            color: AppTheme.statusClosed,
            onTap: () => _navigateToJobList(context, JobStatus.completed),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              QuickActionButton(
                label: 'New Job',
                icon: Icons.add_circle_outline,
                color: AppTheme.primary,
                onTap: () => _navigateToNewJob(context, false),
              ),
              const SizedBox(width: 12),
              QuickActionButton(
                label: 'Quick Bill',
                icon: Icons.receipt_long_outlined,
                color: AppTheme.success,
                onTap: () => _navigateToNewJob(context, true),
              ),
              const SizedBox(width: 12),
              QuickActionButton(
                label: 'Add Stock',
                icon: Icons.inventory_2_outlined,
                color: AppTheme.warning,
                onTap: () => _navigateToAddStock(context),
              ),
              const SizedBox(width: 12),
              QuickActionButton(
                label: 'Revenue',
                icon: Icons.trending_up,
                color: AppTheme.danger,
                onTap: () => _navigateToRevenue(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialOverview(BuildContext context, AppState appState) {
    final cashbook = appState.apiCashbook;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Cashbook Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => _navigateToRevenue(context),
                child: const Text('View Details'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _navigateToRevenue(context),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Net Balance',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.currency(cashbook.totalNet),
                            style: TextStyle(
                              color: cashbook.totalProfit
                                  ? Colors.white
                                  : Colors.red.shade200,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${cashbook.totalIncomeTransactions + cashbook.totalExpenseTransactions} transactions',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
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
                        child: Icon(
                          cashbook.totalProfit
                              ? Icons.trending_up
                              : Icons.trending_down,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Today, Week, Month Net Row
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildFinancialItem(
                          'Today',
                          Formatters.currency(cashbook.todayNet),
                          Icons.today,
                          cashbook.todayProfit
                              ? Colors.green.shade300
                              : Colors.red.shade300,
                        ),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _buildFinancialItem(
                          'This Week',
                          Formatters.currency(cashbook.weekNet),
                          Icons.date_range,
                          cashbook.weekProfit
                              ? Colors.green.shade300
                              : Colors.red.shade300,
                        ),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _buildFinancialItem(
                          'This Month',
                          Formatters.currency(cashbook.monthNet),
                          Icons.calendar_month,
                          cashbook.monthProfit
                              ? Colors.green.shade300
                              : Colors.red.shade300,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Income, Expenses, Net Row (This Month)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildFinancialItem(
                          'Income',
                          Formatters.currency(cashbook.monthIncome),
                          Icons.arrow_upward,
                          Colors.green.shade300,
                        ),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _buildFinancialItem(
                          'Expenses',
                          Formatters.currency(cashbook.monthExpenses),
                          Icons.arrow_downward,
                          Colors.red.shade300,
                        ),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _buildFinancialItem(
                          'Net',
                          Formatters.currency(cashbook.monthNet),
                          Icons.account_balance,
                          cashbook.monthProfit
                              ? Colors.green.shade200
                              : Colors.red.shade200,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLowStockAlert(BuildContext context, AppState appState) {
    final lowStockItems = appState.lowStockItems;
    if (lowStockItems.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppTheme.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Low Stock Alert',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.warningLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${lowStockItems.length}',
                  style: TextStyle(
                    color: AppTheme.warning,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.warningLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.warning.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: lowStockItems.take(3).map((item) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          item.type == ItemType.spare
                              ? Icons.settings
                              : Icons.water_drop,
                          color: AppTheme.warning,
                          size: 20,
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
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'Stock: ${Formatters.quantity(item.stock)} ${item.unit.displayName}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Min: ${Formatters.quantity(item.minStock)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentJobs(BuildContext context, AppState appState) {
    final recentJobs = appState.jobCards.take(5).toList();
    if (recentJobs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Jobs',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => _navigateToJobList(context, null),
                child: const Text('See All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...recentJobs.map((job) => _buildJobCard(context, job)),
        ],
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, ApiJobCard job) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => JobDetailsScreen(jobId: job.id),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.getStatusColor(job.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              job.vehicleType == 'fourWheeler'
                  ? Icons.directions_car
                  : Icons.two_wheeler,
              color: AppTheme.getStatusColor(job.status),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      job.vehicleNumber,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.getStatusColor(
                          job.status,
                        ).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        job.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.getStatusColor(job.status),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${job.customerName ?? 'Walk-in'} • ${job.jobNumber ?? job.id}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToJobList(BuildContext context, JobStatus? status) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JobListScreen(filterStatus: status),
      ),
    );
  }

  void _navigateToNewJob(BuildContext context, bool isQuickBill) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JobFormScreen(isQuickBill: isQuickBill),
      ),
    );
  }

  void _navigateToAddStock(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const InventoryFormScreen()),
    );
  }

  void _navigateToRevenue(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RevenueScreen()),
    );
  }
}
