import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/resume.dart';

class ResumePreviewScreen extends StatelessWidget {
  final Resume resume;
  const ResumePreviewScreen({super.key, required this.resume});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(resume.displayTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2A2A3C) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08), blurRadius: 16, offset: const Offset(0, 4))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Header
            Center(child: Column(children: [
              Text(resume.fullName, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF1E293B))),
              const SizedBox(height: 6),
              Wrap(spacing: 16, runSpacing: 4, alignment: WrapAlignment.center, children: [
                _ContactItem(icon: Icons.email_rounded, text: resume.email, isDark: isDark),
                _ContactItem(icon: Icons.phone_rounded, text: resume.phone, isDark: isDark),
                if (resume.linkedIn != null && resume.linkedIn!.isNotEmpty)
                  _ContactItem(icon: Icons.link_rounded, text: 'LinkedIn', isDark: isDark),
              ]),
            ])),
            if (resume.summary != null && resume.summary!.isNotEmpty) ...[
              const SizedBox(height: 20),
              _SectionTitle(title: 'PROFESSIONAL SUMMARY', isDark: isDark),
              const SizedBox(height: 8),
              Text(resume.summary!, style: TextStyle(fontSize: 14, height: 1.5, color: isDark ? Colors.white70 : const Color(0xFF475569))),
            ],
            if (resume.education.isNotEmpty) ...[
              const SizedBox(height: 20),
              _SectionTitle(title: 'EDUCATION', isDark: isDark),
              ...resume.education.map((e) => Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.school_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.institution, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                    Text('${e.degree} in ${e.field}', style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
                    if (e.gpa != null) Text('GPA: ${e.gpa}', style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
                  ])),
                ]),
              )),
            ],
            if (resume.skills.isNotEmpty) ...[
              const SizedBox(height: 20),
              _SectionTitle(title: 'SKILLS', isDark: isDark),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: resume.skills.map((s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
                child: Text('${s.name} • ${s.proficiency}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.primary)),
              )).toList()),
            ],
            if (resume.experience.isNotEmpty) ...[
              const SizedBox(height: 20),
              _SectionTitle(title: 'WORK EXPERIENCE', isDark: isDark),
              ...resume.experience.map((e) => Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.work_rounded, size: 18, color: AppColors.secondary),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.role, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                    Text(e.company, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
                    if (e.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(e.description, style: TextStyle(fontSize: 13, height: 1.4, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
                    ],
                  ])),
                ]),
              )),
            ],
            if (resume.projects.isNotEmpty) ...[
              const SizedBox(height: 20),
              _SectionTitle(title: 'PROJECTS & CERTIFICATIONS', isDark: isDark),
              ...resume.projects.map((p) => Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.folder_rounded, size: 18, color: AppColors.accent),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                    Text(p.description, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
                    Text('Tech: ${p.technologies}', style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
                  ])),
                ]),
              )),
            ],
            const SizedBox(height: 20),
            Divider(color: isDark ? Colors.white12 : Colors.grey.shade200),
            const SizedBox(height: 8),
            Center(child: Text('Updated ${DateFormatter.formatDate(resume.updatedAt)}', style: TextStyle(fontSize: 11, color: isDark ? Colors.white38 : const Color(0xFFBDC3C7)))),
          ]),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isDark;
  const _SectionTitle({required this.title, required this.isDark});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppColors.primary)),
      const SizedBox(height: 4),
      Container(height: 2, width: 40, color: AppColors.primary),
    ]);
  }
}

class _ContactItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;
  const _ContactItem({required this.icon, required this.text, required this.isDark});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: isDark ? Colors.white54 : const Color(0xFF94A3B8)),
      const SizedBox(width: 4),
      Text(text, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
    ]);
  }
}
