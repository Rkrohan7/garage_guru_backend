import 'package:flutter/material.dart';
import '../../core/base/base.dart';
import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';
import '../../view_models/dashboard_view_model.dart';
import '../jobs/job_form_screen.dart';
import '../jobs/job_list_screen.dart';
import '../jobs/job_details_screen.dart';
import '../inventory/inventory_form_screen.dart';
import '../cashbook/cashbook_screen.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView<DashboardViewModel>(
      viewModelBuilder: () => DashboardViewModel(),
      builder: (context, viewModel, child) {
        if (viewModel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: viewModel.refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DashboardHeader(profile: viewModel.profile),
                    const SizedBox(height: 16),
                    _StatusCards(
                      pendingCount: viewModel.pendingCount,
                      inProgressCount: viewModel.inProgressCount,
                      completedCount: viewModel.completedCount,
                    ),
                    const SizedBox(height: 24),
                    const _QuickActions(),
                    const SizedBox(height: 24),
                    _FinancialOverview(
                      totalCredit: viewModel.totalCreditThisMonth,
                      totalDebit: viewModel.totalDebitThisMonth,
                      netBalance: viewModel.netBalanceThisMonth,
                    ),
                    const SizedBox(height: 24),
                    _LowStockAlert(items: viewModel.lowStockItems),
                    const SizedBox(height: 24),
                    _JobsSection(
                      title: 'Pending Jobs',
                      status: JobStatus.pending,
                      color: AppTheme.statusPending,
                      icon: Icons.pending_outlined,
                      useApi: viewModel.useApi,
                      localJobs: viewModel.pendingLocalJobs,
                      apiJobs: viewModel.pendingApiJobs,
                    ),
                    const SizedBox(height: 24),
                    _JobsSection(
                      title: 'In Progress Jobs',
                      status: JobStatus.inProgress,
                      color: AppTheme.statusInProgress,
                      icon: Icons.work_outline,
                      useApi: viewModel.useApi,
                      localJobs: viewModel.inProgressLocalJobs,
                      apiJobs: viewModel.inProgressApiJobs,
                    ),
                    const SizedBox(height: 24),
                    _JobsSection(
                      title: 'Completed Jobs',
                      status: JobStatus.completed,
                      color: AppTheme.statusCompleted,
                      icon: Icons.check_circle_outline,
                      useApi: viewModel.useApi,
                      localJobs: viewModel.completedLocalJobs,
                      apiJobs: viewModel.completedApiJobs,
                    ),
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
}

class _DashboardHeader extends StatelessWidget {
  final GarageProfile profile;

  const _DashboardHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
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
            child: const Icon(Icons.garage, color: AppTheme.primary, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.shopName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Text(
                  'Welcome back!',
                  style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // Notifications
            },
            icon: const Icon(Icons.notifications_outlined),
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _StatusCards extends StatelessWidget {
  final int pendingCount;
  final int inProgressCount;
  final int completedCount;

  const _StatusCards({
    required this.pendingCount,
    required this.inProgressCount,
    required this.completedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          StatCard(
            title: 'Open',
            value: pendingCount.toString(),
            // icon: Icons.pending_outlined,
            color: AppTheme.statusPending,
            onTap: () => _navigateToJobList(context, JobStatus.pending),
          ),
          const SizedBox(width: 12),
          StatCard(
            title: 'Completed',
            value: inProgressCount.toString(),
            icon: Icons.work_outline,
            color: AppTheme.statusInProgress,
            onTap: () => _navigateToJobList(context, JobStatus.inProgress),
          ),
          const SizedBox(width: 12),
          StatCard(
            title: 'Closed',
            value: completedCount.toString(),
            icon: Icons.check_circle_outline,
            color: AppTheme.statusCompleted,
            onTap: () => _navigateToJobList(context, JobStatus.completed),
          ),
        ],
      ),
    );
  }

  void _navigateToJobList(BuildContext context, JobStatus status) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JobListScreen(filterStatus: status),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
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
                label: 'Cashbook',
                icon: Icons.account_balance_wallet_outlined,
                color: AppTheme.danger,
                onTap: () => _navigateToCashbook(context),
              ),
            ],
          ),
        ],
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

  void _navigateToCashbook(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CashbookScreen()),
    );
  }
}

class _FinancialOverview extends StatelessWidget {
  final double totalCredit;
  final double totalDebit;
  final double netBalance;

  const _FinancialOverview({
    required this.totalCredit,
    required this.totalDebit,
    required this.netBalance,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This Month',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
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
                          'Total Revenue',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.currency(totalCredit),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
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
                        Icons.trending_up,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _FinancialItem(
                        label: 'Income',
                        value: Formatters.currency(totalCredit),
                        icon: Icons.arrow_upward,
                        color: Colors.green.shade300,
                      ),
                      Container(width: 1, height: 40, color: Colors.white24),
                      _FinancialItem(
                        label: 'Expenses',
                        value: Formatters.currency(totalDebit),
                        icon: Icons.arrow_downward,
                        color: Colors.red.shade300,
                      ),
                      Container(width: 1, height: 40, color: Colors.white24),
                      _FinancialItem(
                        label: 'Net',
                        value: Formatters.currency(netBalance),
                        icon: Icons.account_balance,
                        color: Colors.white,
                      ),
                    ],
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

class _FinancialItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _FinancialItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
}

class _LowStockAlert extends StatelessWidget {
  final List<dynamic> items;

  const _LowStockAlert({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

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
                  '${items.length}',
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
              children: items.take(3).map((item) {
                final isLocal = item is InventoryItem;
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
                          isLocal
                              ? (item.type == ItemType.spare
                                    ? Icons.settings
                                    : Icons.water_drop)
                              : Icons.settings,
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
                              'Stock: ${Formatters.quantity(item.stock)} ${isLocal ? item.unit.displayName : (item.unit ?? 'pcs')}',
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
}

class _JobsSection extends StatelessWidget {
  final String title;
  final JobStatus status;
  final Color color;
  final IconData icon;
  final bool useApi;
  final List<Job> localJobs;
  final List<ApiJobCard> apiJobs;

  const _JobsSection({
    required this.title,
    required this.status,
    required this.color,
    required this.icon,
    required this.useApi,
    required this.localJobs,
    required this.apiJobs,
  });

  @override
  Widget build(BuildContext context) {
    final jobs = useApi ? apiJobs : localJobs;
    if (jobs.isEmpty) return const SizedBox.shrink();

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
                  Icon(icon, color: color, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${jobs.length}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => JobListScreen(filterStatus: status),
                  ),
                ),
                child: const Text('See All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (useApi)
            ...apiJobs.take(3).map((job) => _ApiJobCard(job: job))
          else
            ...localJobs.take(3).map((job) => _LocalJobCard(job: job)),
        ],
      ),
    );
  }
}

class _LocalJobCard extends StatelessWidget {
  final Job job;

  const _LocalJobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => JobDetailsScreen(jobId: job.id),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.getStatusColor(
                job.status.name,
              ).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              job.vehicleType == VehicleType.twoWheeler
                  ? Icons.two_wheeler
                  : Icons.directions_car,
              color: AppTheme.getStatusColor(job.status.name),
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
                    StatusBadge(status: job.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${job.customerName} • ${job.jobNumber}',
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
}

class _ApiJobCard extends StatelessWidget {
  final ApiJobCard job;

  const _ApiJobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => JobDetailsScreen(jobId: job.id),
        ),
      ),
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
                  '${job.customerName} • ${job.jobNumber}',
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
}
