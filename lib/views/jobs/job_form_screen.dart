import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../utils/theme.dart';
import 'job_details_screen.dart';

class JobFormScreen extends StatefulWidget {
  final bool isQuickBill;
  final Job? editJob;

  const JobFormScreen({super.key, this.isQuickBill = false, this.editJob});

  @override
  State<JobFormScreen> createState() => _JobFormScreenState();
}

class _JobFormScreenState extends State<JobFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _vehicleNumberController = TextEditingController();
  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _kmReadingController = TextEditingController();
  final _complaintsController = TextEditingController();

  bool _isQuickBill = false;
  VehicleType _vehicleType = VehicleType.twoWheeler;
  FuelLevel? _fuelLevel;
  String? _assignedMechanic;
  JobStatus _initialStatus = JobStatus.pending;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isQuickBill = widget.isQuickBill;

    if (widget.editJob != null) {
      final job = widget.editJob!;
      _customerNameController.text = job.customerName;
      _customerPhoneController.text = job.customerPhone ?? '';
      _vehicleNumberController.text = job.vehicleNumber;
      _vehicleMakeController.text = job.vehicleMake ?? '';
      _vehicleModelController.text = job.vehicleModel ?? '';
      _kmReadingController.text = job.kmReading?.toString() ?? '';
      _complaintsController.text = job.complaints ?? '';
      _vehicleType = job.vehicleType;
      _fuelLevel = job.fuelLevel;
      _assignedMechanic = job.assignedMechanic;
      _isQuickBill = job.isQuickBill;
    }
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _vehicleNumberController.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _kmReadingController.dispose();
    _complaintsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editJob != null ? 'Edit Job' : 'New Job'),
        actions: [
          if (widget.editJob == null)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _isQuickBill = !_isQuickBill;
                  if (_isQuickBill) {
                    _customerNameController.text = 'Walk-in';
                    _vehicleNumberController.text = 'COUNTER SALE';
                  } else {
                    _customerNameController.clear();
                    _vehicleNumberController.clear();
                  }
                });
              },
              icon: Icon(
                _isQuickBill ? Icons.check_box : Icons.check_box_outline_blank,
                size: 20,
              ),
              label: const Text('Quick Bill'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isQuickBill)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.successLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.success.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.flash_on, color: AppTheme.success),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Quick Bill mode - Customer details are optional',
                          style: TextStyle(
                            color: AppTheme.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Vehicle Type Selection
              const Text(
                'Vehicle Type',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _VehicleTypeButton(
                      label: '2-Wheeler',
                      icon: Icons.two_wheeler,
                      isSelected: _vehicleType == VehicleType.twoWheeler,
                      onTap: () {
                        setState(() {
                          _vehicleType = VehicleType.twoWheeler;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _VehicleTypeButton(
                      label: '4-Wheeler',
                      icon: Icons.directions_car,
                      isSelected: _vehicleType == VehicleType.fourWheeler,
                      onTap: () {
                        setState(() {
                          _vehicleType = VehicleType.fourWheeler;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Customer Details Section
              _buildSectionHeader('Customer Details'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _customerNameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (!_isQuickBill && (value == null || value.isEmpty)) {
                    return 'Please enter customer name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _customerPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),

              // Vehicle Details Section
              _buildSectionHeader('Vehicle Details'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _vehicleNumberController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Number',
                  prefixIcon: Icon(Icons.pin),
                  hintText: 'e.g., MH12AB1234',
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) {
                  if (!_isQuickBill && (value == null || value.isEmpty)) {
                    return 'Please enter vehicle number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _vehicleMakeController,
                      decoration: const InputDecoration(
                        labelText: 'Make',
                        hintText: 'e.g., Honda',
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _vehicleModelController,
                      decoration: const InputDecoration(
                        labelText: 'Model',
                        hintText: 'e.g., Activa',
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _kmReadingController,
                      decoration: const InputDecoration(
                        labelText: 'KM Reading',
                        prefixIcon: Icon(Icons.speed),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<FuelLevel>(
                      initialValue: _fuelLevel,
                      decoration: const InputDecoration(
                        labelText: 'Fuel Level',
                        prefixIcon: Icon(Icons.local_gas_station),
                      ),
                      items: FuelLevel.values.map((level) {
                        return DropdownMenuItem(
                          value: level,
                          child: Text(level.displayName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _fuelLevel = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Complaints Section
              _buildSectionHeader('Complaints / Notes'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _complaintsController,
                decoration: const InputDecoration(
                  labelText: 'Customer Complaints',
                  hintText: 'Describe the issues or services needed...',
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 20),

              // Assigned Mechanic
              if (appState.profile.mechanics.isNotEmpty) ...[
                _buildSectionHeader('Assign Mechanic'),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _assignedMechanic,
                  decoration: const InputDecoration(
                    labelText: 'Select Mechanic',
                    prefixIcon: Icon(Icons.engineering),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Not Assigned'),
                    ),
                    ...appState.profile.mechanics.map((mechanic) {
                      return DropdownMenuItem(
                        value: mechanic,
                        child: Text(mechanic),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _assignedMechanic = value;
                    });
                  },
                ),
                const SizedBox(height: 20),
              ],

              // Initial Status
              if (widget.editJob == null) ...[
                _buildSectionHeader('Initial Status'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatusButton(
                        label: 'Pending',
                        color: AppTheme.statusPending,
                        isSelected: _initialStatus == JobStatus.pending,
                        onTap: () {
                          setState(() {
                            _initialStatus = JobStatus.pending;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatusButton(
                        label: 'Start Job',
                        color: AppTheme.statusInProgress,
                        isSelected: _initialStatus == JobStatus.inProgress,
                        onTap: () {
                          setState(() {
                            _initialStatus = JobStatus.inProgress;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 32),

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
                          widget.editJob != null ? 'Update Job' : 'Create Job',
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

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final appState = context.read<AppState>();
      final useApi = appState.useApi && appState.isAuthenticated;

      if (widget.editJob != null) {
        // Update existing job (local mode only for now)
        final updatedJob = widget.editJob!.copyWith(
          customerName: _customerNameController.text.isEmpty
              ? 'Walk-in'
              : _customerNameController.text,
          customerPhone: _customerPhoneController.text.isEmpty
              ? null
              : _customerPhoneController.text,
          vehicleNumber: _vehicleNumberController.text.isEmpty
              ? 'COUNTER SALE'
              : _vehicleNumberController.text.toUpperCase(),
          vehicleType: _vehicleType,
          vehicleMake: _vehicleMakeController.text.isEmpty
              ? null
              : _vehicleMakeController.text,
          vehicleModel: _vehicleModelController.text.isEmpty
              ? null
              : _vehicleModelController.text,
          kmReading: _kmReadingController.text.isEmpty
              ? null
              : int.tryParse(_kmReadingController.text),
          fuelLevel: _fuelLevel,
          complaints: _complaintsController.text.isEmpty
              ? null
              : _complaintsController.text,
          assignedMechanic: _assignedMechanic,
          isQuickBill: _isQuickBill,
        );

        await appState.updateJob(updatedJob);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job updated successfully')),
          );
        }
      } else {
        // Create new job
        if (useApi) {
          // Use API to create job card (always creates as PENDING first)
          final jobCard = await appState.createJobCardApi(
            customerName: _customerNameController.text.isEmpty
                ? 'Walk-in'
                : _customerNameController.text,
            customerPhone: _customerPhoneController.text.isEmpty
                ? null
                : _customerPhoneController.text,
            vehicleNumber: _vehicleNumberController.text.isEmpty
                ? 'COUNTER SALE'
                : _vehicleNumberController.text.toUpperCase(),
            vehicleType: _vehicleType.name,
            vehicleMake: _vehicleMakeController.text.isEmpty
                ? null
                : _vehicleMakeController.text,
            vehicleModel: _vehicleModelController.text.isEmpty
                ? null
                : _vehicleModelController.text,
            kmReading: _kmReadingController.text.isEmpty
                ? null
                : int.tryParse(_kmReadingController.text),
            fuelLevel: _fuelLevel?.name,
            complaints: _complaintsController.text.isEmpty
                ? null
                : _complaintsController.text,
            assignedMechanicId: _assignedMechanic,
            isQuickBill: _isQuickBill,
          );

          if (jobCard != null) {
            // If user selected "Start Job", call the start endpoint
            if (_initialStatus == JobStatus.inProgress) {
              await appState.startJobCard(jobCard.id);
            }

            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => JobDetailsScreen(jobId: jobCard.id),
                ),
              );
            }
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(appState.error ?? 'Failed to create job')),
            );
          }
        } else {
          // Use local storage
          final job = await appState.createJob(
            customerName: _customerNameController.text.isEmpty
                ? 'Walk-in'
                : _customerNameController.text,
            customerPhone: _customerPhoneController.text.isEmpty
                ? null
                : _customerPhoneController.text,
            vehicleNumber: _vehicleNumberController.text.isEmpty
                ? 'COUNTER SALE'
                : _vehicleNumberController.text.toUpperCase(),
            vehicleType: _vehicleType,
            vehicleMake: _vehicleMakeController.text.isEmpty
                ? null
                : _vehicleMakeController.text,
            vehicleModel: _vehicleModelController.text.isEmpty
                ? null
                : _vehicleModelController.text,
            kmReading: _kmReadingController.text.isEmpty
                ? null
                : int.tryParse(_kmReadingController.text),
            fuelLevel: _fuelLevel,
            complaints: _complaintsController.text.isEmpty
                ? null
                : _complaintsController.text,
            assignedMechanic: _assignedMechanic,
            isQuickBill: _isQuickBill,
            initialStatus: _initialStatus,
          );

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => JobDetailsScreen(jobId: job.id),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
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

class _VehicleTypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _VehicleTypeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.1)
              : AppTheme.surface,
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
              size: 30,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            // const SizedBox(height: 8),
            // Text(
            //   label,
            //   style: TextStyle(
            //     fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            //     color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? color : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
