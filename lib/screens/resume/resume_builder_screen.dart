import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/id_generator.dart';
import '../../core/constants/app_constants.dart';
import '../../models/resume.dart';
import '../../models/education.dart';
import '../../models/skill.dart';
import '../../models/experience.dart';
import '../../models/project.dart';
import '../../providers/resume_provider.dart';

class ResumeBuilderScreen extends StatefulWidget {
  final Resume? resume;
  const ResumeBuilderScreen({super.key, this.resume});
  @override
  State<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen> {
  int _currentStep = 0;
  final _formKeys = List.generate(5, (_) => GlobalKey<FormState>());

  // Personal Info
  final _titleCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _summaryCtrl = TextEditingController();
  final _linkedInCtrl = TextEditingController();

  // Lists
  List<Education> _education = [];
  List<Skill> _skills = [];
  List<Experience> _experience = [];
  List<Project> _projects = [];

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.resume != null) {
      _isEditing = true;
      final r = widget.resume!;
      _titleCtrl.text = r.title;
      _nameCtrl.text = r.fullName;
      _emailCtrl.text = r.email;
      _phoneCtrl.text = r.phone;
      _summaryCtrl.text = r.summary ?? '';
      _linkedInCtrl.text = r.linkedIn ?? '';
      _education = List.from(r.education);
      _skills = List.from(r.skills);
      _experience = List.from(r.experience);
      _projects = List.from(r.projects);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose(); _nameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _summaryCtrl.dispose(); _linkedInCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Resume' : 'Create Resume'),
        actions: [
          TextButton.icon(
            onPressed: _saveResume,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save'),
          ),
        ],
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 4) {
            if (_currentStep == 0 && !_formKeys[0].currentState!.validate()) return;
            setState(() => _currentStep++);
          } else {
            _saveResume();
          }
        },
        onStepCancel: () { if (_currentStep > 0) setState(() => _currentStep--); },
        onStepTapped: (step) => setState(() => _currentStep = step),
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(children: [
              ElevatedButton(
                onPressed: details.onStepContinue,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: Text(_currentStep == 4 ? 'Save Resume' : 'Continue'),
              ),
              if (_currentStep > 0) ...[
                const SizedBox(width: 12),
                TextButton(onPressed: details.onStepCancel, child: const Text('Back')),
              ],
            ]),
          );
        },
        steps: [
          _buildPersonalInfoStep(isDark),
          _buildEducationStep(isDark),
          _buildSkillsStep(isDark),
          _buildExperienceStep(isDark),
          _buildProjectsStep(isDark),
        ],
      ),
    );
  }

  Step _buildPersonalInfoStep(bool isDark) {
    return Step(
      title: const Text('Personal Information'),
      subtitle: const Text('Basic details'),
      isActive: _currentStep >= 0,
      state: _currentStep > 0 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKeys[0],
        child: Column(children: [
          TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Resume Title *', hintText: 'e.g., Software Engineer Resume', prefixIcon: Icon(Icons.title_rounded)), validator: (v) => Validators.required(v, 'Title')),
          const SizedBox(height: 14),
          TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *', prefixIcon: Icon(Icons.person_rounded)), validator: (v) => Validators.required(v, 'Name')),
          const SizedBox(height: 14),
          TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email *', prefixIcon: Icon(Icons.email_rounded)), keyboardType: TextInputType.emailAddress, validator: Validators.email),
          const SizedBox(height: 14),
          TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *', prefixIcon: Icon(Icons.phone_rounded)), keyboardType: TextInputType.phone, validator: Validators.phone),
          const SizedBox(height: 14),
          TextFormField(controller: _linkedInCtrl, decoration: const InputDecoration(labelText: 'LinkedIn URL', prefixIcon: Icon(Icons.link_rounded)), validator: Validators.url),
          const SizedBox(height: 14),
          TextFormField(controller: _summaryCtrl, decoration: const InputDecoration(labelText: 'Professional Summary', prefixIcon: Icon(Icons.short_text_rounded), alignLabelWithHint: true), maxLines: 3),
        ]),
      ),
    );
  }

  Step _buildEducationStep(bool isDark) {
    return Step(
      title: const Text('Education'),
      subtitle: Text('${_education.length} entries'),
      isActive: _currentStep >= 1,
      state: _currentStep > 1 ? StepState.complete : StepState.indexed,
      content: Column(children: [
        ..._education.asMap().entries.map((entry) => _EducationTile(
          education: entry.value, isDark: isDark,
          onDelete: () => setState(() => _education.removeAt(entry.key)),
        )),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _addEducation(isDark),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Education'),
          style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        ),
      ]),
    );
  }

  Step _buildSkillsStep(bool isDark) {
    return Step(
      title: const Text('Skills'),
      subtitle: Text('${_skills.length} skills'),
      isActive: _currentStep >= 2,
      state: _currentStep > 2 ? StepState.complete : StepState.indexed,
      content: Column(children: [
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _skills.map((skill) => Chip(
            label: Text('${skill.name} (${skill.proficiency})'),
            deleteIcon: const Icon(Icons.close, size: 16),
            onDeleted: () => setState(() => _skills.remove(skill)),
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          )).toList(),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _addSkill(isDark),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Skill'),
          style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        ),
      ]),
    );
  }

  Step _buildExperienceStep(bool isDark) {
    return Step(
      title: const Text('Work Experience'),
      subtitle: Text('${_experience.length} entries (Optional)'),
      isActive: _currentStep >= 3,
      state: _currentStep > 3 ? StepState.complete : StepState.indexed,
      content: Column(children: [
        ..._experience.asMap().entries.map((entry) => _ExperienceTile(
          experience: entry.value, isDark: isDark,
          onDelete: () => setState(() => _experience.removeAt(entry.key)),
        )),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _addExperience(isDark),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Experience'),
          style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        ),
      ]),
    );
  }

  Step _buildProjectsStep(bool isDark) {
    return Step(
      title: const Text('Projects & Certifications'),
      subtitle: Text('${_projects.length} entries (Optional)'),
      isActive: _currentStep >= 4,
      state: _currentStep == 4 ? StepState.indexed : StepState.indexed,
      content: Column(children: [
        ..._projects.asMap().entries.map((entry) => _ProjectTile(
          project: entry.value, isDark: isDark,
          onDelete: () => setState(() => _projects.removeAt(entry.key)),
        )),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _addProject(isDark),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Project'),
          style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        ),
      ]),
    );
  }

  void _addEducation(bool isDark) {
    final instCtrl = TextEditingController();
    final degreeCtrl = TextEditingController();
    final fieldCtrl = TextEditingController();
    final gpaCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Add Education', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TextFormField(controller: instCtrl, decoration: const InputDecoration(labelText: 'Institution *'), validator: (v) => Validators.required(v, 'Institution')),
              const SizedBox(height: 12),
              TextFormField(controller: degreeCtrl, decoration: const InputDecoration(labelText: 'Degree *'), validator: (v) => Validators.required(v, 'Degree')),
              const SizedBox(height: 12),
              TextFormField(controller: fieldCtrl, decoration: const InputDecoration(labelText: 'Field of Study *'), validator: (v) => Validators.required(v, 'Field')),
              const SizedBox(height: 12),
              TextFormField(controller: gpaCtrl, decoration: const InputDecoration(labelText: 'GPA (Optional)')),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    setState(() => _education.add(Education(id: IdGenerator.generateId(), institution: instCtrl.text.trim(), degree: degreeCtrl.text.trim(), field: fieldCtrl.text.trim(), startDate: DateTime.now(), gpa: gpaCtrl.text.trim().isEmpty ? null : gpaCtrl.text.trim())));
                    Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Add'),
              )),
            ]),
          ),
        ),
      ),
    );
  }

  void _addSkill(bool isDark) {
    final nameCtrl = TextEditingController();
    String proficiency = 'Intermediate';
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Add Skill', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Skill Name *')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: proficiency,
              decoration: const InputDecoration(labelText: 'Proficiency'),
              items: AppConstants.proficiencyLevels.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
              onChanged: (v) => setModalState(() => proficiency = v!),
            ),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  setState(() => _skills.add(Skill(id: IdGenerator.generateId(), name: nameCtrl.text.trim(), proficiency: proficiency)));
                  Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Add'),
            )),
          ]),
        ),
      ),
    );
  }

  void _addExperience(bool isDark) {
    final compCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Add Experience', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextFormField(controller: compCtrl, decoration: const InputDecoration(labelText: 'Company *'), validator: (v) => Validators.required(v, 'Company')),
            const SizedBox(height: 12),
            TextFormField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role *'), validator: (v) => Validators.required(v, 'Role')),
            const SizedBox(height: 12),
            TextFormField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  setState(() => _experience.add(Experience(id: IdGenerator.generateId(), company: compCtrl.text.trim(), role: roleCtrl.text.trim(), description: descCtrl.text.trim(), startDate: DateTime.now())));
                  Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Add'),
            )),
          ])),
        ),
      ),
    );
  }

  void _addProject(bool isDark) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final techCtrl = TextEditingController();
    final linkCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Add Project', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextFormField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Project Title *'), validator: (v) => Validators.required(v, 'Title')),
            const SizedBox(height: 12),
            TextFormField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description *'), maxLines: 2, validator: (v) => Validators.required(v, 'Description')),
            const SizedBox(height: 12),
            TextFormField(controller: techCtrl, decoration: const InputDecoration(labelText: 'Technologies *'), validator: (v) => Validators.required(v, 'Technologies')),
            const SizedBox(height: 12),
            TextFormField(controller: linkCtrl, decoration: const InputDecoration(labelText: 'Link (Optional)')),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  setState(() => _projects.add(Project(id: IdGenerator.generateId(), title: titleCtrl.text.trim(), description: descCtrl.text.trim(), technologies: techCtrl.text.trim(), link: linkCtrl.text.trim().isEmpty ? null : linkCtrl.text.trim())));
                  Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Add'),
            )),
          ])),
        ),
      ),
    );
  }

  void _saveResume() async {
    if (!_formKeys[0].currentState!.validate()) {
      setState(() => _currentStep = 0);
      return;
    }
    final resume = Resume(
      id: widget.resume?.id ?? '',
      title: _titleCtrl.text.trim(),
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      summary: _summaryCtrl.text.trim().isEmpty ? null : _summaryCtrl.text.trim(),
      linkedIn: _linkedInCtrl.text.trim().isEmpty ? null : _linkedInCtrl.text.trim(),
      education: _education,
      skills: _skills,
      experience: _experience,
      projects: _projects,
      version: widget.resume?.version ?? 1,
    );

    final provider = context.read<ResumeProvider>();
    bool success;
    if (_isEditing) {
      success = await provider.updateResume(resume);
    } else {
      final created = await provider.createResume(resume);
      success = created != null;
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_isEditing ? 'Resume updated!' : 'Resume created!'), backgroundColor: Colors.green));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error ?? 'Failed to save'), backgroundColor: Colors.red));
      }
    }
  }
}

class _EducationTile extends StatelessWidget {
  final Education education;
  final bool isDark;
  final VoidCallback onDelete;
  const _EducationTile({required this.education, required this.isDark, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        const Icon(Icons.school_rounded, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(education.institution, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          Text('${education.degree} in ${education.field}', style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
        ])),
        IconButton(icon: const Icon(Icons.delete_rounded, size: 18, color: Colors.red), onPressed: onDelete),
      ]),
    );
  }
}

class _ExperienceTile extends StatelessWidget {
  final Experience experience;
  final bool isDark;
  final VoidCallback onDelete;
  const _ExperienceTile({required this.experience, required this.isDark, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        const Icon(Icons.work_rounded, size: 20, color: AppColors.secondary),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(experience.company, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          Text(experience.role, style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
        ])),
        IconButton(icon: const Icon(Icons.delete_rounded, size: 18, color: Colors.red), onPressed: onDelete),
      ]),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  final Project project;
  final bool isDark;
  final VoidCallback onDelete;
  const _ProjectTile({required this.project, required this.isDark, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        const Icon(Icons.folder_rounded, size: 20, color: AppColors.accent),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(project.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          Text(project.technologies, style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
        ])),
        IconButton(icon: const Icon(Icons.delete_rounded, size: 18, color: Colors.red), onPressed: onDelete),
      ]),
    );
  }
}
