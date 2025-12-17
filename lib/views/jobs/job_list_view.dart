import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';
import '../../view_models/job_list_view_model.dart';
import 'job_form_screen.dart';
import 'job_details_screen.dart';

class JobListView extends StatefulWidget {
  final JobStatus? filterStatus;

  const JobListView({super.key, this.filterStatus});

  @override
  State<JobListView> createState() => _JobListViewState();
}

class _JobListViewState extends State<JobListView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late JobListViewModel _viewModel;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = JobListViewModel(filterStatus: widget.filterStatus);
    _tabController = TabController(
      length: 4, // All, Pending, In Progress, Completed
      vsync: this,
      initialIndex: _viewModel.initialTabIndex,
    );
    // Connect ViewModel to AppState after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = context.read<AppState>();
      _viewModel.setAppState(appState);
      _viewModel.init();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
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
                onChanged: (value) => _viewModel.setSearchQuery(value),
                onClear: () {
                  _searchController.clear();
                  _viewModel.clearSearch();
                },
              ),
              Expanded(
                child: _viewModel.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : TabBarView(
                        controller: _tabController,
                        children: _viewModel.useApi
                            ? [
                                _ApiJobList(jobs: _viewModel.allApiJobs),
                                _ApiJobList(jobs: _viewModel.pendingApiJobs),
                                _ApiJobList(jobs: _viewModel.inProgressApiJobs),
                                _ApiJobList(jobs: _viewModel.completedApiJobs),
                              ]
                            : [
                                _LocalJobList(jobs: _viewModel.allLocalJobs),
                                _LocalJobList(
                                  jobs: _viewModel.pendingLocalJobs,
                                ),
                                _LocalJobList(
                                  jobs: _viewModel.inProgressLocalJobs,
                                ),
                                _LocalJobList(
                                  jobs: _viewModel.completedLocalJobs,
                                ),
                              ],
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
      },
    );
  }
}

class _LocalJobList extends StatelessWidget {
  final List<Job> jobs;

  const _LocalJobList({required this.jobs});

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return const EmptyState(
        icon: Icons.work_off_outlined,
        title: 'No jobs found',
        subtitle: 'Create a new job to get started',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: jobs.length,
      itemBuilder: (context, index) {
        final job = jobs[index];
        return _LocalJobCard(
          job: job,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => JobDetailsScreen(jobId: job.id),
            ),
          ),
        );
      },
    );
  }
}

class _ApiJobList extends StatelessWidget {
  final List<ApiJobCard> jobs;

  const _ApiJobList({required this.jobs});

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return const EmptyState(
        icon: Icons.work_off_outlined,
        title: 'No jobs found',
        subtitle: 'Create a new job to get started',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: jobs.length,
      itemBuilder: (context, index) {
        final job = jobs[index];
        return _ApiJobCardWidget(
          job: job,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => JobDetailsScreen(jobId: job.id),
            ),
          ),
        );
      },
    );
  }
}

class _LocalJobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;

  const _LocalJobCard({required this.job, required this.onTap});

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
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        StatusBadge(status: job.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.customerName,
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
                _InfoItem(icon: Icons.tag, label: job.jobNumber),
                _InfoItem(
                  icon: Icons.calendar_today,
                  label: Formatters.shortDate(job.createdAt),
                ),
                _InfoItem(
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
}

class _ApiJobCardWidget extends StatelessWidget {
  final ApiJobCard job;
  final VoidCallback onTap;

  const _ApiJobCardWidget({required this.job, required this.onTap});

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
                _InfoItem(
                  icon: Icons.tag,
                  label: job.jobNumber ?? 'Job #${job.id}',
                ),
                _InfoItem(
                  icon: Icons.calendar_today,
                  label: Formatters.shortDate(job.createdAt),
                ),
                _InfoItem(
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
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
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
