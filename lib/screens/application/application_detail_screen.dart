import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/job_application.dart';
import '../../models/application_status.dart';
import '../../providers/application_provider.dart';
import '../../widgets/status_chip.dart';

class ApplicationDetailScreen extends StatefulWidget {
  final JobApplication application;
  const ApplicationDetailScreen({super.key, required this.application});
  @override
  State<ApplicationDetailScreen> createState() => _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  late JobApplication _app;

  @override
  void initState() {
    super.initState();
    _app = widget.application;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = AppColors.getStatusColor(_app.status.displayName);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_rounded, color: Colors.red),
            onPressed: () => _deleteApp(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [statusColor, statusColor.withValues(alpha: 0.7)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text(_app.companyName[0].toUpperCase(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white))),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_app.companyName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text(_app.jobRole, style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.85))),
                ])),
              ]),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                child: Text(_app.id, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: 'monospace')),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // Details Card
          _InfoCard(isDark: isDark, children: [
            _DetailRow(icon: Icons.calendar_today_rounded, label: 'Date Applied', value: DateFormatter.formatDate(_app.dateApplied), isDark: isDark),
            _DetailRow(icon: Icons.description_rounded, label: 'Resume Used', value: _app.resumeTitle, isDark: isDark),
            _DetailRow(icon: Icons.flag_rounded, label: 'Current Status', value: _app.status.displayName, isDark: isDark, valueColor: statusColor),
            if (_app.notes != null && _app.notes!.isNotEmpty)
              _DetailRow(icon: Icons.note_rounded, label: 'Notes', value: _app.notes!, isDark: isDark),
          ]),
          const SizedBox(height: 20),

          // Update Status
          Text('Update Status', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: ApplicationStatus.values.map((status) {
            final isActive = _app.status == status;
            return GestureDetector(
              onTap: isActive ? null : () => _updateStatus(status),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.getStatusColor(status.displayName) : AppColors.getStatusColor(status.displayName).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.getStatusColor(status.displayName).withValues(alpha: isActive ? 1 : 0.3)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(AppColors.getStatusIcon(status.displayName), size: 16, color: isActive ? Colors.white : AppColors.getStatusColor(status.displayName)),
                  const SizedBox(width: 6),
                  Text(status.displayName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isActive ? Colors.white : AppColors.getStatusColor(status.displayName))),
                ]),
              ),
            );
          }).toList()),
          const SizedBox(height: 24),

          // Status Timeline
          Text('Status History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          const SizedBox(height: 12),
          ..._app.statusHistory.reversed.map((update) => _TimelineItem(
            status: update.status.displayName,
            timestamp: DateFormatter.formatDateTime(update.timestamp),
            note: update.note,
            isDark: isDark,
          )),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  void _updateStatus(ApplicationStatus newStatus) async {
    final noteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update to ${newStatus.displayName}?'),
        content: TextField(
          controller: noteCtrl,
          decoration: const InputDecoration(labelText: 'Add a note (optional)', hintText: 'e.g., Interview on Monday'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.getStatusColor(newStatus.displayName), foregroundColor: Colors.white),
            child: const Text('Update'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<ApplicationProvider>().updateStatus(_app.id, newStatus, note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim());
      final updated = context.read<ApplicationProvider>().getApplicationById(_app.id);
      if (updated != null) setState(() => _app = updated);
    }
  }

  void _deleteApp(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Application'),
        content: Text('Delete application for ${_app.companyName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<ApplicationProvider>().deleteApplication(_app.id);
      if (mounted) Navigator.pop(context);
    }
  }
}

class _InfoCard extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;
  const _InfoCard({required this.isDark, required this.children});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A3C) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)],
      ),
      child: Column(children: children.expand((w) => [w, const SizedBox(height: 12)]).toList()..removeLast()),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon; final String label; final String value; final bool isDark; final Color? valueColor;
  const _DetailRow({required this.icon, required this.label, required this.value, required this.isDark, this.valueColor});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 18, color: isDark ? Colors.white54 : const Color(0xFF94A3B8)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: valueColor ?? (isDark ? Colors.white : const Color(0xFF1E293B)))),
      ])),
    ]);
  }
}

class _TimelineItem extends StatelessWidget {
  final String status; final String timestamp; final String? note; final bool isDark;
  const _TimelineItem({required this.status, required this.timestamp, this.note, required this.isDark});
  @override
  Widget build(BuildContext context) {
    final color = AppColors.getStatusColor(status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          Container(width: 2, height: 30, color: color.withValues(alpha: 0.2)),
        ]),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          StatusChip(status: status, compact: true),
          const SizedBox(height: 4),
          Text(timestamp, style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
          if (note != null) Text(note!, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
        ])),
      ]),
    );
  }
}
