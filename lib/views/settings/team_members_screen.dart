import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../models/api_models.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

class TeamMembersScreen extends StatefulWidget {
  const TeamMembersScreen({super.key});

  @override
  State<TeamMembersScreen> createState() => _TeamMembersScreenState();
}

class _TeamMembersScreenState extends State<TeamMembersScreen> {
  List<ApiTeamMember> _teamMembers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTeamMembers();
  }

  Future<void> _loadTeamMembers() async {
    setState(() => _isLoading = true);
    final appState = context.read<AppState>();
    final members = await appState.getTeamMembers();
    setState(() {
      _teamMembers = members;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Members'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _teamMembers.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadTeamMembers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _teamMembers.length,
                    itemBuilder: (context, index) {
                      return _TeamMemberCard(
                        member: _teamMembers[index],
                        onEdit: () => _showEditMemberSheet(_teamMembers[index]),
                        onDelete: () => _confirmDelete(_teamMembers[index]),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMemberSheet(),
        icon: const Icon(Icons.add),
        label: const Text('Add Member'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: AppTheme.textTertiary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No Team Members',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add mechanics and staff to your team',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddMemberSheet(),
            icon: const Icon(Icons.add),
            label: const Text('Add Team Member'),
          ),
        ],
      ),
    );
  }

  void _showAddMemberSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _TeamMemberFormSheet(
        onSave: (data) async {
          final appState = context.read<AppState>();
          final success = await appState.createTeamMember(data);
          if (success && mounted) {
            Navigator.pop(context);
            _loadTeamMembers();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Team member added')),
            );
          }
        },
      ),
    );
  }

  void _showEditMemberSheet(ApiTeamMember member) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _TeamMemberFormSheet(
        member: member,
        onSave: (data) async {
          final appState = context.read<AppState>();
          final success = await appState.updateTeamMember(member.id, data);
          if (success && mounted) {
            Navigator.pop(context);
            _loadTeamMembers();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Team member updated')),
            );
          }
        },
      ),
    );
  }

  void _confirmDelete(ApiTeamMember member) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Team Member'),
        content: Text('Are you sure you want to remove "${member.name}" from the team?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () async {
              final appState = context.read<AppState>();
              final success = await appState.deleteTeamMember(member.id);
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
              if (success && mounted) {
                _loadTeamMembers();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Team member removed')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _TeamMemberCard extends StatelessWidget {
  final ApiTeamMember member;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TeamMemberCard({
    required this.member,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                child: Text(
                  member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (member.position != null)
                      Text(
                        member.position!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Edit'),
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
          if (member.contactNumber != null || member.email != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  if (member.contactNumber != null) ...[
                    Icon(Icons.phone, size: 16, color: AppTheme.textTertiary),
                    const SizedBox(width: 4),
                    Text(
                      member.contactNumber!,
                      style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                    if (member.email != null) const SizedBox(width: 16),
                  ],
                  if (member.email != null) ...[
                    Icon(Icons.email, size: 16, color: AppTheme.textTertiary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        member.email!,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (member.joiningDate != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: AppTheme.textTertiary),
                const SizedBox(width: 4),
                Text(
                  'Joined: ${Formatters.shortDate(member.joiningDate!)}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TeamMemberFormSheet extends StatefulWidget {
  final ApiTeamMember? member;
  final Future<void> Function(Map<String, dynamic>) onSave;

  const _TeamMemberFormSheet({this.member, required this.onSave});

  @override
  State<_TeamMemberFormSheet> createState() => _TeamMemberFormSheetState();
}

class _TeamMemberFormSheetState extends State<_TeamMemberFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _positionController;
  late TextEditingController _contactController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _panController;
  DateTime? _joiningDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.member?.name ?? '');
    _positionController = TextEditingController(text: widget.member?.position ?? '');
    _contactController = TextEditingController(text: widget.member?.contactNumber ?? '');
    _emailController = TextEditingController(text: widget.member?.email ?? '');
    _addressController = TextEditingController(text: widget.member?.address ?? '');
    _panController = TextEditingController(text: widget.member?.pan ?? '');
    _joiningDate = widget.member?.joiningDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _positionController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _panController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _joiningDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = <String, dynamic>{
      'name': _nameController.text.trim(),
    };

    if (_positionController.text.isNotEmpty) {
      data['position'] = _positionController.text.trim();
    }
    if (_contactController.text.isNotEmpty) {
      data['contactNumber'] = _contactController.text.trim();
    }
    if (_emailController.text.isNotEmpty) {
      data['email'] = _emailController.text.trim();
    }
    if (_addressController.text.isNotEmpty) {
      data['address'] = _addressController.text.trim();
    }
    if (_panController.text.isNotEmpty) {
      data['pan'] = _panController.text.trim().toUpperCase();
    }
    if (_joiningDate != null) {
      data['joiningDate'] = _joiningDate!.toIso8601String().split('T').first;
    }

    await widget.onSave(data);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.member != null;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Edit Team Member' : 'Add Team Member',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Name *',
                          prefixIcon: Icon(Icons.person_outlined),
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Name is required';
                          }
                          if (value.length < 2) {
                            return 'Name must be at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _positionController,
                        decoration: const InputDecoration(
                          labelText: 'Position',
                          prefixIcon: Icon(Icons.work_outlined),
                          hintText: 'e.g., Mechanic, Electrician',
                        ),
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _contactController,
                        decoration: const InputDecoration(
                          labelText: 'Contact Number',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value != null && value.isNotEmpty && value.length > 15) {
                            return 'Phone number is too long';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value != null && value.isNotEmpty && !value.contains('@')) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Address',
                          prefixIcon: Icon(Icons.location_on_outlined),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _panController,
                        decoration: const InputDecoration(
                          labelText: 'PAN Number',
                          prefixIcon: Icon(Icons.credit_card_outlined),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: (value) {
                          if (value != null && value.isNotEmpty && value.length > 10) {
                            return 'PAN must be max 10 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: _selectDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Joining Date',
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                          ),
                          child: Text(
                            _joiningDate != null
                                ? Formatters.shortDate(_joiningDate!)
                                : 'Select date',
                            style: TextStyle(
                              color: _joiningDate != null
                                  ? AppTheme.textPrimary
                                  : AppTheme.textTertiary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _save,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(isEditing ? 'Update' : 'Add Member'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
