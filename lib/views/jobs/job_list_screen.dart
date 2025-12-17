import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';
import 'job_form_screen.dart';
import 'job_details_screen.dart';

class JobListScreen extends StatefulWidget {
  final JobStatus? filterStatus;

  const JobListScreen({super.key, this.filterStatus});

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4, // All, Pending, In Progress, Completed
      vsync: this,
      initialIndex: _getInitialTabIndex(),
    );
  }

  int _getInitialTabIndex() {
    if (widget.filterStatus == null) return 0;
    switch (widget.filterStatus!) {
      case JobStatus.pending:
        return 1;
      case JobStatus.inProgress:
        return 2;
      case JobStatus.completed:
        return 3;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshJobs() async {
    final appState = Provider.of<AppState>(context, listen: false);
    await appState.refreshJobCards();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jobs'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primary,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Open'),
            Tab(text: 'Completed'),
            Tab(text: 'Closed'),
          ],
        ),
      ),
      body: Column(
        children: [
          SearchField(
            controller: _searchController,
            hintText: 'Search by vehicle, customer, job number...',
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
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildJobList(appState.jobCards),
                    _buildJobList(appState.pendingJobCards),
                    _buildJobList(appState.inProgressJobCards),
                    _buildJobList(appState.completedJobCards),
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
            MaterialPageRoute(builder: (context) => const JobFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Job'),
      ),
    );
  }

  Widget _buildJobList(List<ApiJobCard> jobs) {
    List<ApiJobCard> filteredJobs = jobs;
    if (_searchQuery.isNotEmpty) {
      filteredJobs = jobs.where((job) {
        final q = _searchQuery.toLowerCase();
        return (job.customerName?.toLowerCase().contains(q) ?? false) ||
            job.vehicleNumber.toLowerCase().contains(q) ||
            (job.jobNumber?.toLowerCase().contains(q) ?? false) ||
            (job.customerPhone?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    if (filteredJobs.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshJobs,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.work_off_outlined,
              title: _searchQuery.isEmpty
                  ? 'No jobs found'
                  : 'No matching jobs',
              subtitle: _searchQuery.isEmpty
                  ? 'Create a new job to get started'
                  : 'Try a different search term',
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshJobs,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        itemCount: filteredJobs.length,
        itemBuilder: (context, index) {
          final job = filteredJobs[index];
          return _JobCard(
            job: job,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => JobDetailsScreen(jobId: job.id),
                ),
              );
              // Refresh jobs when returning from details
              _refreshJobs();
            },
          );
        },
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final ApiJobCard job;
  final VoidCallback onTap;

  const _JobCard({required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.getStatusColor(
                    job.status,
                  ).withValues(alpha: 0.1),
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
                            fontSize: 16,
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
                      job.customerName ?? 'Walk-in',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoItem(
                  icon: Icons.tag,
                  label: job.jobNumber ?? 'Job #${job.id}',
                ),
                _buildInfoItem(
                  icon: Icons.calendar_today,
                  label: Formatters.shortDate(job.createdAt),
                ),
                _buildInfoItem(
                  icon: Icons.currency_rupee,
                  label: Formatters.currency(job.total),
                ),
              ],
            ),
          ),
          if (job.vehicleMake != null || job.vehicleModel != null) ...[
            const SizedBox(height: 8),
            Text(
              '${job.vehicleMake ?? ''} ${job.vehicleModel ?? ''}'.trim(),
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textTertiary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem({required IconData icon, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textTertiary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
