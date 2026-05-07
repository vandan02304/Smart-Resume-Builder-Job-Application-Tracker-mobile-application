import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resume_provider.dart';
import '../../widgets/resume_card.dart';
import '../../widgets/empty_state.dart';
import 'resume_builder_screen.dart';
import 'resume_preview_screen.dart';

class ResumeListScreen extends StatefulWidget {
  const ResumeListScreen({super.key});
  @override
  State<ResumeListScreen> createState() => _ResumeListScreenState();
}

class _ResumeListScreenState extends State<ResumeListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResumeProvider>().loadResumes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<ResumeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Resumes'),
        actions: [
          if (provider.resumes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${provider.resumes.length} resumes', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
                ),
              ),
            ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.resumes.isEmpty
              ? EmptyState(
                  icon: Icons.description_rounded,
                  title: 'No Resumes Yet',
                  message: 'Create your first resume to start applying for jobs!',
                  actionLabel: 'Create Resume',
                  onAction: () => _navigateToBuilder(context),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.resumes.length,
                  itemBuilder: (context, index) {
                    final resume = provider.resumes[index];
                    return ResumeCard(
                      resume: resume,
                      usageCount: provider.getUsageCount(resume.id),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResumePreviewScreen(resume: resume))),
                      onEdit: () => _navigateToBuilder(context, resume: resume),
                      onClone: () => _cloneResume(context, resume),
                      onDelete: () => _deleteResume(context, resume),
                    );
                  },
                ),
      floatingActionButton: provider.resumes.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _navigateToBuilder(context),
              child: const Icon(Icons.add_rounded),
            )
          : null,
    );
  }

  void _navigateToBuilder(BuildContext context, {dynamic resume}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResumeBuilderScreen(resume: resume)),
    );
    if (result == true && mounted) {
      context.read<ResumeProvider>().loadResumes();
    }
  }

  void _cloneResume(BuildContext context, dynamic resume) async {
    final cloned = await context.read<ResumeProvider>().cloneResume(resume);
    if (cloned != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cloned as "${cloned.displayTitle}"'), backgroundColor: Colors.green),
      );
    }
  }

  void _deleteResume(BuildContext context, dynamic resume) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Resume'),
        content: Text('Are you sure you want to delete "${resume.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final success = await context.read<ResumeProvider>().deleteResume(resume.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Resume deleted' : context.read<ResumeProvider>().error ?? 'Cannot delete'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}
