import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../utils/number_to_words.dart';
import '../../utils/pdf_generator.dart';
import '../../widgets/widgets.dart';
import 'job_form_screen.dart';
import 'item_picker_screen.dart';
import 'mechanic_copy_screen.dart';

class JobDetailsScreen extends StatefulWidget {
  final String jobId;

  const JobDetailsScreen({super.key, required this.jobId});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  Future<void> _refreshJobDetails() async {
    final appState = Provider.of<AppState>(context, listen: false);
    await appState.refreshJobCards();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final useApi = appState.useApi && appState.isAuthenticated;

        // Try to get job from API first, then fall back to local
        if (useApi) {
          final apiJob = appState.getJobCardById(widget.jobId);
          if (apiJob != null) {
            return _buildApiJobDetails(context, apiJob, appState);
          }
        }

        final job = appState.getJobById(widget.jobId);

        if (job == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Job Details')),
            body: const Center(child: Text('Job not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(job.jobNumber),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) => _handleMenuAction(value, job, appState),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Edit Job'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'mechanic_copy',
                    child: ListTile(
                      leading: Icon(Icons.engineering),
                      title: Text('Mechanic Copy'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  if (job.status == JobStatus.completed)
                    const PopupMenuItem(
                      value: 'print',
                      child: ListTile(
                        leading: Icon(Icons.print),
                        title: Text('Print Invoice'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete, color: AppTheme.danger),
                      title: Text('Delete', style: TextStyle(color: AppTheme.danger)),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refreshJobDetails,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusHeader(job),
                  const SizedBox(height: 16),
                  _buildCustomerVehicleCard(job),
                  const SizedBox(height: 16),
                  if (job.complaints != null && job.complaints!.isNotEmpty)
                    _buildComplaintsCard(job),
                  const SizedBox(height: 16),
                  _buildItemsSection(job, appState),
                  const SizedBox(height: 16),
                  _buildTotalsCard(job),
                  const SizedBox(height: 16),
                  _buildAmountInWords(job),
                  const SizedBox(height: 24),
                  _buildActionButtons(job, appState),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusHeader(Job job) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.getStatusColor(job.status.name).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.getStatusColor(job.status.name).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.getStatusColor(job.status.name).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getStatusIcon(job.status),
              color: AppTheme.getStatusColor(job.status.name),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.status.documentTitle,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getStatusColor(job.status.name),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Created: ${Formatters.dateTime(job.createdAt)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (job.status == JobStatus.completed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.success,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'PAID',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(JobStatus status) {
    switch (status) {
      case JobStatus.pending:
        return Icons.pending_outlined;
      case JobStatus.inProgress:
        return Icons.work_outline;
      case JobStatus.completed:
        return Icons.check_circle_outline;
    }
  }

  Widget _buildCustomerVehicleCard(Job job) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Customer',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.customerName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (job.customerPhone != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        Formatters.phoneNumber(job.customerPhone),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: AppTheme.border,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vehicle',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.vehicleNumber,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (job.vehicleMake != null || job.vehicleModel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${job.vehicleMake ?? ''} ${job.vehicleModel ?? ''}'.trim(),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (job.kmReading != null || job.fuelLevel != null) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                if (job.kmReading != null) ...[
                  Icon(Icons.speed, size: 16, color: AppTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    '${job.kmReading} km',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                if (job.fuelLevel != null) ...[
                  Icon(Icons.local_gas_station, size: 16, color: AppTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    job.fuelLevel!.displayName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
                if (job.assignedMechanic != null) ...[
                  const Spacer(),
                  Icon(Icons.engineering, size: 16, color: AppTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    job.assignedMechanic!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildComplaintsCard(Job job) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.report_problem_outlined,
                  size: 18, color: AppTheme.warning),
              const SizedBox(width: 8),
              const Text(
                'Complaints / Notes',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            job.complaints!,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection(Job job, AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Items',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            if (job.status != JobStatus.completed)
              TextButton.icon(
                onPressed: () => _addItem(job),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Item'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (job.items.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                'No items added yet',
                style: TextStyle(color: AppTheme.textTertiary),
              ),
            ),
          )
        else ...[
          // Services
          if (job.services.isNotEmpty) ...[
            _buildItemGroup('Services', Icons.build, AppTheme.success, job.services, job, appState),
            const SizedBox(height: 12),
          ],
          // Spares
          if (job.spares.isNotEmpty) ...[
            _buildItemGroup('Spares', Icons.settings, AppTheme.primary, job.spares, job, appState),
            const SizedBox(height: 12),
          ],
          // Lubes
          if (job.lubes.isNotEmpty)
            _buildItemGroup('Lubricants', Icons.water_drop, AppTheme.warning, job.lubes, job, appState),
        ],
      ],
    );
  }

  Widget _buildItemGroup(
    String title,
    IconData icon,
    Color color,
    List<JobItem> items,
    Job job,
    AppState appState,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...items.map((item) => _buildItemRow(item, job, appState)),
        ],
      ),
    );
  }

  Widget _buildItemRow(JobItem item, Job job, AppState appState) {
    return Dismissible(
      key: Key(item.id),
      direction: job.status != JobStatus.completed
          ? DismissDirection.endToStart
          : DismissDirection.none,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: AppTheme.danger,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Remove Item'),
            content: Text('Remove "${item.name}" from this job?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Remove', style: TextStyle(color: AppTheme.danger)),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (direction) {
        appState.removeJobItem(job.id, item.id);
      },
      child: InkWell(
        onTap: job.status != JobStatus.completed
            ? () => _editItem(job, item, appState)
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '${Formatters.quantity(item.quantity)} ${item.unit.displayName} × ${Formatters.currency(item.unitPrice)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                Formatters.currency(item.total),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalsCard(Job job) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          _buildTotalRow('Subtotal', Formatters.currency(job.subtotal)),
          if (job.discount > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow('Discount', '-${Formatters.currency(job.discount)}',
                color: AppTheme.success),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          _buildTotalRow(
            'Total',
            Formatters.currency(job.total),
            isBold: true,
            fontSize: 18,
          ),
          if (job.amountPaid > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow('Paid', Formatters.currency(job.amountPaid),
                color: AppTheme.success),
          ],
          if (job.balanceDue > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow('Balance Due', Formatters.currency(job.balanceDue),
                color: AppTheme.danger, isBold: true),
          ],
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    String value, {
    bool isBold = false,
    double fontSize = 14,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            color: color ?? AppTheme.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: color ?? AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountInWords(Job job) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.text_fields, size: 18, color: AppTheme.textTertiary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              NumberToWords.convert(job.total),
              style: const TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Job job, AppState appState) {
    switch (job.status) {
      case JobStatus.pending:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _applyDiscount(job, appState),
                icon: const Icon(Icons.discount),
                label: const Text('Discount'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _startJob(job, appState),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Job'),
              ),
            ),
          ],
        );

      case JobStatus.inProgress:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _applyDiscount(job, appState),
                icon: const Icon(Icons.discount),
                label: const Text('Discount'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _markCompleted(job, appState),
                icon: const Icon(Icons.check_circle),
                label: const Text('Mark Completed'),
              ),
            ),
          ],
        );

      case JobStatus.completed:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _printInvoice(job, appState),
            icon: const Icon(Icons.print),
            label: const Text('Print Invoice'),
          ),
        );
    }
  }

  void _handleMenuAction(String action, Job job, AppState appState) {
    switch (action) {
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => JobFormScreen(editJob: job),
          ),
        );
        break;
      case 'mechanic_copy':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MechanicCopyScreen(job: job),
          ),
        );
        break;
      case 'print':
        _printInvoice(job, appState);
        break;
      case 'delete':
        _deleteJob(job, appState);
        break;
    }
  }

  void _addItem(Job job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ItemPickerScreen(jobId: job.id),
      ),
    );
  }

  void _editItem(Job job, JobItem item, AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _EditItemSheet(
        item: item,
        onSave: (updatedItem) {
          appState.updateJobItem(job.id, updatedItem);
        },
      ),
    );
  }

  void _applyDiscount(Job job, AppState appState) {
    final controller = TextEditingController(
      text: job.discount > 0 ? job.discount.toString() : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply Discount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Discount Amount',
            prefixText: '₹ ',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final discount = double.tryParse(controller.text) ?? 0;
              appState.updateJob(job.copyWith(discount: discount));
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _startJob(Job job, AppState appState) {
    appState.updateJobStatus(job.id, JobStatus.inProgress);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Job started')),
    );
  }

  void _markCompleted(Job job, AppState appState) {
    appState.updateJobStatus(job.id, JobStatus.completed);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Job marked as completed')),
    );
  }

  void _printInvoice(Job job, AppState appState) {
    PdfGenerator.printInvoice(job, appState.profile);
  }

  void _deleteJob(Job job, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Job'),
        content: Text('Are you sure you want to delete ${job.jobNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              appState.deleteJob(job.id);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Job deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }

  // ==================== API JOB CARD DETAILS ====================

  Widget _buildApiJobDetails(BuildContext context, ApiJobCard job, AppState appState) {
    return Scaffold(
      appBar: AppBar(
        title: Text(job.jobNumber ?? 'Job #${job.id}'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => _handleApiMenuAction(value, job, appState),
            itemBuilder: (context) => [
              if (job.status.toUpperCase() == 'COMPLETED')
                const PopupMenuItem(
                  value: 'print',
                  child: ListTile(
                    leading: Icon(Icons.print),
                    title: Text('Print Invoice'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: AppTheme.danger),
                  title: Text('Delete', style: TextStyle(color: AppTheme.danger)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshJobDetails,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildApiStatusHeader(job),
              const SizedBox(height: 16),
              _buildApiCustomerVehicleCard(job),
              const SizedBox(height: 16),
              if (job.complaints != null && job.complaints!.isNotEmpty)
                _buildApiComplaintsCard(job),
              const SizedBox(height: 16),
              _buildApiItemsSection(job, appState),
              const SizedBox(height: 16),
              _buildApiTotalsCard(job),
              const SizedBox(height: 16),
              _buildApiAmountInWords(job),
              const SizedBox(height: 24),
              _buildApiActionButtons(job, appState),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApiStatusHeader(ApiJobCard job) {
    final statusColor = AppTheme.getStatusColor(job.status);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getApiStatusIcon(job.status),
              color: statusColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.documentTitle,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Created: ${Formatters.dateTime(job.createdAt)}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          if (job.status.toUpperCase() == 'COMPLETED')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.success,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'DONE',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  IconData _getApiStatusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return Icons.pending_outlined;
      case 'IN_PROGRESS':
        return Icons.work_outline;
      case 'COMPLETED':
        return Icons.check_circle_outline;
      default:
        return Icons.work_outline;
    }
  }

  Widget _buildApiCustomerVehicleCard(ApiJobCard job) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Customer', style: TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                    const SizedBox(height: 4),
                    Text(
                      job.customerName ?? 'Walk-in',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                    ),
                    if (job.customerPhone != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        Formatters.phoneNumber(job.customerPhone ?? ''),
                        style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              Container(width: 1, height: 50, color: AppTheme.border),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Vehicle', style: TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                    const SizedBox(height: 4),
                    Text(
                      job.vehicleNumber,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                    ),
                    if (job.vehicleMake != null || job.vehicleModel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${job.vehicleMake ?? ''} ${job.vehicleModel ?? ''}'.trim(),
                        style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (job.kmReading != null || job.fuelLevel != null) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                if (job.kmReading != null) ...[
                  Icon(Icons.speed, size: 16, color: AppTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text('${job.kmReading} km', style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                  const SizedBox(width: 16),
                ],
                if (job.fuelLevel != null) ...[
                  Icon(Icons.local_gas_station, size: 16, color: AppTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text(job.fuelLevel!, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                ],
                if (job.assignedMechanicName != null) ...[
                  const Spacer(),
                  Icon(Icons.engineering, size: 16, color: AppTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text(job.assignedMechanicName!, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildApiComplaintsCard(ApiJobCard job) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.report_problem_outlined, size: 18, color: AppTheme.warning),
              const SizedBox(width: 8),
              const Text('Complaints / Notes', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(job.complaints!, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildApiItemsSection(ApiJobCard job, AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            if (job.status.toUpperCase() != 'COMPLETED')
              TextButton.icon(
                onPressed: () => _addApiItem(job),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Item'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (job.items.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(12)),
            child: const Center(child: Text('No items added yet', style: TextStyle(color: AppTheme.textTertiary))),
          )
        else ...[
          if (job.services.isNotEmpty) ...[
            _buildApiItemGroup('Services', Icons.build, AppTheme.success, job.services),
            const SizedBox(height: 12),
          ],
          if (job.spares.isNotEmpty) ...[
            _buildApiItemGroup('Spares', Icons.settings, AppTheme.primary, job.spares),
            const SizedBox(height: 12),
          ],
          if (job.lubes.isNotEmpty)
            _buildApiItemGroup('Lubricants', Icons.water_drop, AppTheme.warning, job.lubes),
        ],
      ],
    );
  }

  Widget _buildApiItemGroup(String title, IconData icon, Color color, List<ApiJobCardItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
              ],
            ),
          ),
          const Divider(height: 1),
          ...items.map((item) => _buildApiItemRow(item)),
        ],
      ),
    );
  }

  Widget _buildApiItemRow(ApiJobCardItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                Text(
                  '${Formatters.quantity(item.quantity)} ${item.unit ?? 'pcs'} × ${Formatters.currency(item.unitPrice)}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary),
                ),
              ],
            ),
          ),
          Text(Formatters.currency(item.total), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildApiTotalsCard(ApiJobCard job) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          _buildTotalRow('Subtotal', Formatters.currency(job.subtotal)),
          if (job.discount > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow('Discount', '-${Formatters.currency(job.discount)}', color: AppTheme.success),
          ],
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
          _buildTotalRow('Total', Formatters.currency(job.total), isBold: true, fontSize: 18),
          if (job.amountPaid > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow('Paid', Formatters.currency(job.amountPaid), color: AppTheme.success),
          ],
          if (job.balanceDue > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow('Balance Due', Formatters.currency(job.balanceDue), color: AppTheme.danger, isBold: true),
          ],
        ],
      ),
    );
  }

  Widget _buildApiAmountInWords(ApiJobCard job) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.text_fields, size: 18, color: AppTheme.textTertiary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              NumberToWords.convert(job.total),
              style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiActionButtons(ApiJobCard job, AppState appState) {
    final status = job.status.toUpperCase();
    switch (status) {
      case 'PENDING':
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _applyApiDiscount(job, appState),
                icon: const Icon(Icons.discount),
                label: const Text('Discount'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _startApiJob(job, appState),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Job'),
              ),
            ),
          ],
        );
      case 'IN_PROGRESS':
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _applyApiDiscount(job, appState),
                icon: const Icon(Icons.discount),
                label: const Text('Discount'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _showPaymentConfirmation(job, appState),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                icon: const Icon(Icons.payments),
                label: const Text('Complete & Pay'),
              ),
            ),
          ],
        );
      case 'COMPLETED':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _printApiInvoice(job, appState),
            icon: const Icon(Icons.print),
            label: const Text('Print Invoice'),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  void _handleApiMenuAction(String action, ApiJobCard job, AppState appState) {
    switch (action) {
      case 'print':
        _printApiInvoice(job, appState);
        break;
      case 'delete':
        _deleteApiJob(job, appState);
        break;
    }
  }

  void _addApiItem(ApiJobCard job) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ItemPickerScreen(jobId: job.id, useApi: true)),
    );
  }

  void _applyApiDiscount(ApiJobCard job, AppState appState) {
    final controller = TextEditingController(text: job.discount > 0 ? job.discount.toString() : '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply Discount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Discount Amount', prefixText: '₹ '),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final discount = double.tryParse(controller.text) ?? 0;
              final updatedJob = job.copyWith(discount: discount);
              await appState.updateJobCardApi(updatedJob);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  /// Start a job using the dedicated start endpoint
  Future<void> _startApiJob(ApiJobCard job, AppState appState) async {
    final success = await appState.startJobCard(job.id);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Job started'),
          backgroundColor: AppTheme.primary,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to start job: ${appState.error ?? "Unknown error"}'),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }

  Future<void> _updateApiJobStatus(ApiJobCard job, String newStatus, AppState appState, {String? paymentMethod}) async {
    final success = await appState.updateJobCardStatus(job.id, newStatus);
    if (success && mounted) {
      String message;
      switch (newStatus) {
        case 'IN_PROGRESS':
          message = 'Job started';
          break;
        case 'COMPLETED':
          message = paymentMethod != null
              ? 'Payment received via ${paymentMethod.toUpperCase()}. Job completed!'
              : 'Job marked as completed';
          break;
        default:
          message = 'Status updated to $newStatus';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: newStatus == 'COMPLETED' ? AppTheme.success : null,
        ),
      );
    }
  }

  void _showPaymentConfirmation(ApiJobCard job, AppState appState) {
    String selectedMethod = 'cash';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Confirm Payment',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Total amount display
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Total Amount',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.currency(job.total),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Payment Method',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Payment method options
                  Row(
                    children: [
                      _buildPaymentOption(
                        'cash',
                        Icons.money,
                        'Cash',
                        selectedMethod,
                        (method) => setModalState(() => selectedMethod = method),
                      ),
                      const SizedBox(width: 12),
                      _buildPaymentOption(
                        'upi',
                        Icons.qr_code,
                        'UPI',
                        selectedMethod,
                        (method) => setModalState(() => selectedMethod = method),
                      ),
                      const SizedBox(width: 12),
                      _buildPaymentOption(
                        'card',
                        Icons.credit_card,
                        'Card',
                        selectedMethod,
                        (method) => setModalState(() => selectedMethod = method),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildPaymentOption(
                        'bank',
                        Icons.account_balance,
                        'Bank',
                        selectedMethod,
                        (method) => setModalState(() => selectedMethod = method),
                      ),
                      const SizedBox(width: 12),
                      _buildPaymentOption(
                        'credit',
                        Icons.access_time,
                        'Credit',
                        selectedMethod,
                        (method) => setModalState(() => selectedMethod = method),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Container()), // Empty space for alignment
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Confirm button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(sheetContext);
                        // Create payment record via API
                        await _createPaymentAndComplete(job, selectedMethod, appState);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle),
                      label: Text(
                        'Confirm ${selectedMethod.toUpperCase()} Payment',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPaymentOption(
    String value,
    IconData icon,
    String label,
    String selectedMethod,
    Function(String) onSelect,
  ) {
    final isSelected = selectedMethod == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onSelect(value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary.withValues(alpha: 0.1) : AppTheme.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppTheme.primary : AppTheme.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createPaymentAndComplete(ApiJobCard job, String paymentMethod, AppState appState) async {
    // Map local payment method to API payment method
    String apiPaymentMethod;
    switch (paymentMethod.toLowerCase()) {
      case 'cash':
        apiPaymentMethod = 'CASH';
        break;
      case 'upi':
        apiPaymentMethod = 'UPI';
        break;
      case 'card':
        apiPaymentMethod = 'CARD';
        break;
      case 'bank':
        apiPaymentMethod = 'BANK_TRANSFER';
        break;
      case 'credit':
        apiPaymentMethod = 'CASH'; // Credit goes to OTHER or CASH
        break;
      default:
        apiPaymentMethod = 'CASH';
    }

    try {
      // Use the complete job card API which handles job completion and invoice generation
      final result = await appState.completeJobCard(
        job.id,
        discountAmount: job.discount,
        notes: job.complaints,
        generateInvoice: true,
        invoiceDiscountAmount: job.discount,
        invoiceNotes: 'Thank you for your business!',
        dueDays: 0, // Paid immediately
      );

      if (result != null) {
        // Also create a payment record for tracking
        final paymentType = job.services.isNotEmpty ? 'SERVICE'
            : job.spares.isNotEmpty ? 'SPARE_PART'
            : job.lubes.isNotEmpty ? 'LUBE' : 'SERVICE';

        final paymentData = {
          'jobCardId': int.tryParse(job.id) ?? job.id,
          'amount': job.total,
          'paymentMethod': apiPaymentMethod,
          'paymentType': paymentType,
          'description': 'Payment for Job #${job.jobNumber ?? job.id}',
          'customerName': job.customerName,
          'customerPhone': job.customerPhone,
          'vehicleNumber': job.vehicleNumber,
          'invoiceNumber': result['invoice']?['invoiceNumber'] ?? job.jobNumber ?? 'INV-${job.id}',
          'paymentDate': DateTime.now().toIso8601String().split('T').first,
        };

        await appState.createPayment(paymentData);

        // Mark invoice as paid if it was generated
        int? invoiceIdInt;
        String? invoiceNumber;
        if (result['invoice'] != null) {
          final invoiceId = result['invoice']['id']?.toString();
          invoiceIdInt = int.tryParse(invoiceId ?? '');
          invoiceNumber = result['invoice']['invoiceNumber']?.toString();
          if (invoiceId != null) {
            await appState.markInvoicePaid(invoiceId);
          }
        }

        // Create cashbook credit entry for the payment
        await appState.createCashbookCreditEntry(
          amount: job.total,
          description: 'Payment received for Job #${job.jobNumber ?? job.id}',
          paymentMethod: apiPaymentMethod,
          referenceNumber: invoiceNumber ?? job.jobNumber ?? 'INV-${job.id}',
          partyName: job.customerName,
          partyPhone: job.customerPhone,
          invoiceId: invoiceIdInt,
          jobCardId: int.tryParse(job.id),
          notes: 'Full payment received via ${paymentMethod.toUpperCase()}',
          category: 'INVOICE_PAYMENT',
        );

        // Refresh job cards (cashbook is already refreshed in createCashbookCreditEntry)
        await appState.refreshJobCards();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment of ${Formatters.currency(job.total)} received via ${paymentMethod.toUpperCase()}. Invoice ready!'),
              backgroundColor: AppTheme.success,
              duration: const Duration(seconds: 2),
            ),
          );

          // Navigate to invoice view
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => JobDetailsScreen(jobId: job.id),
            ),
          );
        }
      } else {
        throw Exception(appState.error ?? 'Failed to complete job');
      }
    } catch (e) {
      // Fallback: Try to complete using the old method
      try {
        // Determine payment type
        String paymentType = 'SERVICE';
        if (job.spares.isNotEmpty && job.services.isEmpty) {
          paymentType = 'SPARE_PART';
        } else if (job.lubes.isNotEmpty && job.services.isEmpty && job.spares.isEmpty) {
          paymentType = 'LUBE';
        }

        // Create payment record
        final paymentData = {
          'jobCardId': int.tryParse(job.id) ?? job.id,
          'amount': job.total,
          'paymentMethod': apiPaymentMethod,
          'paymentType': paymentType,
          'description': 'Payment for Job #${job.jobNumber ?? job.id}',
          'customerName': job.customerName,
          'customerPhone': job.customerPhone,
          'vehicleNumber': job.vehicleNumber,
          'invoiceNumber': job.jobNumber ?? 'INV-${job.id}',
          'paymentDate': DateTime.now().toIso8601String().split('T').first,
        };

        // Create payment - status is automatically set to COMPLETED when payment is done
        await appState.createPayment(paymentData);

        // Update job card with payment info
        final updatedJob = job.copyWith(
          amountPaid: job.total,
          paymentMethod: apiPaymentMethod,
          status: 'COMPLETED',
          closedAt: DateTime.now(),
          storedTotal: job.total,
          storedSubtotal: job.subtotal,
        );
        await appState.updateJobCard(updatedJob);

        // Try to create invoice
        int? invoiceIdInt;
        String? invoiceNumber;
        try {
          final invoice = await appState.createInvoiceFromJobCard(job.id);
          if (invoice != null) {
            invoiceIdInt = int.tryParse(invoice.id);
            invoiceNumber = invoice.invoiceNumber;
            await appState.markInvoicePaid(invoice.id);
          }
        } catch (_) {}

        // Create cashbook credit entry for the payment
        await appState.createCashbookCreditEntry(
          amount: job.total,
          description: 'Payment received for Job #${job.jobNumber ?? job.id}',
          paymentMethod: apiPaymentMethod,
          referenceNumber: invoiceNumber ?? job.jobNumber ?? 'INV-${job.id}',
          partyName: job.customerName,
          partyPhone: job.customerPhone,
          invoiceId: invoiceIdInt,
          jobCardId: int.tryParse(job.id),
          notes: 'Full payment received via ${paymentMethod.toUpperCase()}',
          category: 'INVOICE_PAYMENT',
        );

        // Refresh job cards (cashbook is already refreshed in createCashbookCreditEntry)
        await appState.refreshJobCards();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment of ${Formatters.currency(job.total)} received via ${paymentMethod.toUpperCase()}. Invoice ready!'),
              backgroundColor: AppTheme.success,
              duration: const Duration(seconds: 2),
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => JobDetailsScreen(jobId: job.id),
            ),
          );
        }
      } catch (fallbackError) {
        // Last resort: just update status
        await _updateApiJobStatus(job, 'COMPLETED', appState, paymentMethod: paymentMethod);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Job completed. Error: $e'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    }
  }

  void _printApiInvoice(ApiJobCard job, AppState appState) {
    // Convert ApiJobCard to Job for PDF generation
    final localJob = Job(
      id: job.id,
      jobNumber: job.jobNumber ?? 'Job #${job.id}',
      customerName: job.customerName ?? 'Walk-in',
      customerPhone: job.customerPhone,
      vehicleNumber: job.vehicleNumber,
      vehicleType: job.vehicleType == 'fourWheeler' ? VehicleType.fourWheeler : VehicleType.twoWheeler,
      vehicleMake: job.vehicleMake,
      vehicleModel: job.vehicleModel,
      kmReading: job.kmReading,
      complaints: job.complaints,
      status: JobStatus.fromApiValue(job.status),
      items: job.items.map((i) => JobItem(
        id: i.id ?? '',
        inventoryItemId: i.itemId,
        name: i.name,
        type: i.itemType == 'spare' ? ItemType.spare : (i.itemType == 'lube' ? ItemType.lube : ItemType.labor),
        quantity: i.quantity,
        unitPrice: i.unitPrice,
      )).toList(),
      discount: job.discount,
      amountPaid: job.amountPaid,
      createdAt: job.createdAt,
    );
    PdfGenerator.printInvoice(localJob, appState.profile);
  }

  void _deleteApiJob(ApiJobCard job, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Job'),
        content: Text('Are you sure you want to delete ${job.jobNumber}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await appState.deleteJobCardApi(job.id);
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job deleted')));
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}

class _EditItemSheet extends StatefulWidget {
  final JobItem item;
  final Function(JobItem) onSave;

  const _EditItemSheet({required this.item, required this.onSave});

  @override
  State<_EditItemSheet> createState() => _EditItemSheetState();
}

class _EditItemSheetState extends State<_EditItemSheet> {
  late TextEditingController _qtyController;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(
      text: Formatters.quantity(widget.item.quantity),
    );
    _priceController = TextEditingController(
      text: widget.item.unitPrice.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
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
          Text(
            widget.item.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qtyController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Unit Price',
                    prefixText: '₹ ',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final qty = double.tryParse(_qtyController.text) ?? 1;
                final price = double.tryParse(_priceController.text) ?? 0;
                widget.onSave(widget.item.copyWith(
                  quantity: qty,
                  unitPrice: price,
                ));
                Navigator.pop(context);
              },
              child: const Text('Save Changes'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentSheet extends StatefulWidget {
  final Job job;
  final Function(double, PaymentMethod) onPaymentReceived;

  const _PaymentSheet({required this.job, required this.onPaymentReceived});

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  late TextEditingController _amountController;
  PaymentMethod _selectedMethod = PaymentMethod.cash;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.job.balanceDue.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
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
          const Text(
            'Receive Payment',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Total: ${Formatters.currency(widget.job.total)}',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₹ ',
            ),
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
            children: PaymentMethod.values.map((method) {
              final isSelected = _selectedMethod == method;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedMethod = method;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primary.withValues(alpha: 0.1)
                          : AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _getPaymentIcon(method),
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          method.displayName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(_amountController.text) ?? 0;
                if (amount > 0) {
                  widget.onPaymentReceived(amount, _selectedMethod);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.success,
              ),
              child: const Text('Confirm Payment'),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPaymentIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return Icons.payments;
      case PaymentMethod.upi:
        return Icons.qr_code;
      case PaymentMethod.card:
        return Icons.credit_card;
      case PaymentMethod.credit:
        return Icons.account_balance;
    }
  }
}
