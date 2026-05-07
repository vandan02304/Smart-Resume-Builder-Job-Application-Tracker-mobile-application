import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/job_application.dart';
import '../../models/application_status.dart';
import '../../providers/application_provider.dart';
import '../../providers/resume_provider.dart';

class ApplicationEntryScreen extends StatefulWidget {
  final JobApplication? application;
  const ApplicationEntryScreen({super.key, this.application});
  @override
  State<ApplicationEntryScreen> createState() => _ApplicationEntryScreenState();
}

class _ApplicationEntryScreenState extends State<ApplicationEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _dateApplied = DateTime.now();
  String? _selectedResumeId;
  String? _selectedResumeTitle;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.application != null) {
      _isEditing = true;
      final a = widget.application!;
      _companyCtrl.text = a.companyName;
      _roleCtrl.text = a.jobRole;
      _notesCtrl.text = a.notes ?? '';
      _dateApplied = a.dateApplied;
      _selectedResumeId = a.resumeId;
      _selectedResumeTitle = a.resumeTitle;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResumeProvider>().loadResumes();
    });
  }

  @override
  void dispose() {
    _companyCtrl.dispose(); _roleCtrl.dispose(); _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resumeProvider = context.watch<ResumeProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Application' : 'New Application')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Auto-generated ID notice
            if (!_isEditing)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text('Application ID will be auto-generated', style: TextStyle(fontSize: 13, color: AppColors.primary)),
                ]),
              ),
            const SizedBox(height: 20),

            // Company Name
            TextFormField(
              controller: _companyCtrl,
              decoration: const InputDecoration(labelText: 'Company Name *', prefixIcon: Icon(Icons.business_rounded)),
              validator: (v) => Validators.required(v, 'Company name'),
            ),
            const SizedBox(height: 16),

            // Job Role
            TextFormField(
              controller: _roleCtrl,
              decoration: const InputDecoration(labelText: 'Job Role *', prefixIcon: Icon(Icons.work_rounded)),
              validator: (v) => Validators.required(v, 'Job role'),
            ),
            const SizedBox(height: 16),

            // Date Applied
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dateApplied,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null) setState(() => _dateApplied = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Date Applied *', prefixIcon: Icon(Icons.calendar_today_rounded)),
                child: Text(DateFormatter.formatDate(_dateApplied)),
              ),
            ),
            const SizedBox(height: 16),

            // Resume Selector
            DropdownButtonFormField<String>(
              value: _selectedResumeId,
              decoration: const InputDecoration(labelText: 'Resume Version *', prefixIcon: Icon(Icons.description_rounded)),
              items: resumeProvider.resumes.map((r) => DropdownMenuItem(
                value: r.id,
                child: Text(r.displayTitle, overflow: TextOverflow.ellipsis),
              )).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedResumeId = value;
                  final resume = resumeProvider.resumes.firstWhere((r) => r.id == value);
                  _selectedResumeTitle = resume.displayTitle;
                });
              },
              validator: (v) => v == null ? 'Please select a resume' : null,
            ),
            if (resumeProvider.resumes.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('No resumes available. Create one first.', style: TextStyle(fontSize: 12, color: Colors.orange.shade700)),
              ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes / Remarks', prefixIcon: Icon(Icons.note_rounded), alignLabelWithHint: true),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Submit
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _saveApplication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                child: Text(_isEditing ? 'Update Application' : 'Submit Application', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _saveApplication() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedResumeId == null) return;

    final appProvider = context.read<ApplicationProvider>();

    // Check duplicates for new entries
    if (!_isEditing && appProvider.checkDuplicate(_companyCtrl.text.trim(), _roleCtrl.text.trim(), _dateApplied)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Duplicate application detected!'), backgroundColor: Colors.orange),
      );
      return;
    }

    final application = JobApplication(
      id: widget.application?.id ?? '',
      companyName: _companyCtrl.text.trim(),
      jobRole: _roleCtrl.text.trim(),
      dateApplied: _dateApplied,
      resumeId: _selectedResumeId!,
      resumeTitle: _selectedResumeTitle!,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      status: widget.application?.status ?? ApplicationStatus.applied,
      statusHistory: widget.application?.statusHistory,
    );

    bool success;
    if (_isEditing) {
      success = await appProvider.updateApplication(application);
    } else {
      final created = await appProvider.createApplication(application);
      success = created != null;
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_isEditing ? 'Application updated!' : 'Application submitted!'), backgroundColor: Colors.green));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(appProvider.error ?? 'Failed'), backgroundColor: Colors.red));
      }
    }
  }
}
