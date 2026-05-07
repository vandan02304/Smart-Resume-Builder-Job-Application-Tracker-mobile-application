import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/application_status.dart';
import '../../providers/application_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/sync_service.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/chart_widgets.dart';
import '../../widgets/status_chip.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplicationProvider>().loadApplications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appProvider = context.watch<ApplicationProvider>();
    final syncService = context.watch<SyncService>();
    final themeProvider = context.read<ThemeProvider>();
    final statusCounts = appProvider.statusCounts;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async { appProvider.loadApplications(); },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true, pinned: false,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ResumeTracker', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                    Text('Build. Apply. Track.', style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
                  ],
                ),
                actions: [
                  // Sync indicator
                  IconButton(
                    icon: Icon(
                      syncService.status == SyncStatus.offline ? Icons.cloud_off_rounded
                        : syncService.status == SyncStatus.syncing ? Icons.sync_rounded
                        : syncService.pendingCount > 0 ? Icons.cloud_upload_rounded
                        : Icons.cloud_done_rounded,
                      color: syncService.status == SyncStatus.offline ? AppColors.statusRejected
                        : syncService.status == SyncStatus.syncing ? AppColors.accent
                        : AppColors.statusSelected,
                    ),
                    onPressed: () => syncService.syncNow(),
                  ),
                  IconButton(
                    icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                    onPressed: () => themeProvider.toggleTheme(),
                  ),
                ],
              ),
              // Content
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Welcome Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.dashboardGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Welcome Back! 👋', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                                const SizedBox(height: 6),
                                Text('You have ${appProvider.totalApplications} total applications', style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
                                const SizedBox(height: 4),
                                Text('Success Rate: ${appProvider.successRate.toStringAsFixed(1)}%', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7))),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                            child: Text('${appProvider.totalApplications}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Stats Row
                    GridView.count(
                      crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.3,
                      children: [
                        StatCard(title: 'Applied', value: '${statusCounts[ApplicationStatus.applied] ?? 0}', icon: Icons.send_rounded, color: AppColors.statusApplied),
                        StatCard(title: 'Shortlisted', value: '${statusCounts[ApplicationStatus.shortlisted] ?? 0}', icon: Icons.star_rounded, color: AppColors.statusShortlisted),
                        StatCard(title: 'Interviews', value: '${statusCounts[ApplicationStatus.interviewScheduled] ?? 0}', icon: Icons.event_rounded, color: AppColors.statusInterview),
                        StatCard(title: 'Selected', value: '${statusCounts[ApplicationStatus.selected] ?? 0}', icon: Icons.check_circle_rounded, color: AppColors.statusSelected, gradient: AppColors.successGradient),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Status Distribution
                    _SectionCard(
                      title: 'Status Distribution',
                      isDark: isDark,
                      child: StatusPieChart(statusCounts: statusCounts),
                    ),
                    const SizedBox(height: 16),

                    // Monthly Trends
                    _SectionCard(
                      title: 'Monthly Trends',
                      isDark: isDark,
                      child: MonthlyBarChart(monthlyData: appProvider.monthlyApplications),
                    ),
                    const SizedBox(height: 16),

                    // Interview Ratio
                    _SectionCard(
                      title: 'Performance Metrics',
                      isDark: isDark,
                      child: Column(
                        children: [
                          _MetricRow(label: 'Interview Ratio', value: appProvider.interviewRatio, color: AppColors.statusInterview, isDark: isDark),
                          const SizedBox(height: 12),
                          _MetricRow(label: 'Success Rate', value: appProvider.successRate, color: AppColors.statusSelected, isDark: isDark),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Resume Usage
                    if (appProvider.resumeUsageStats.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Resume Usage',
                        isDark: isDark,
                        child: Column(
                          children: appProvider.resumeUsageStats.entries.map((e) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(Icons.description_rounded, size: 16, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(e.key, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : const Color(0xFF64748B)))),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                    child: Text('${e.value} apps', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Recent Applications
                    Text('Recent Applications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                    const SizedBox(height: 12),
                    if (appProvider.recentApplications.isEmpty)
                      Center(child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text('No applications yet', style: TextStyle(color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
                      ))
                    else
                      ...appProvider.recentApplications.map((app) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2A2A3C) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(color: AppColors.getStatusColor(app.status.displayName).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                              child: Center(child: Text(app.companyName[0].toUpperCase(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.getStatusColor(app.status.displayName)))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(app.companyName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                                Text('${app.jobRole} • ${DateFormatter.timeAgo(app.dateApplied)}', style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))),
                              ]),
                            ),
                            StatusChip(status: app.status.displayName, compact: true),
                          ],
                        ),
                      )),
                    const SizedBox(height: 80),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isDark;
  const _SectionCard({required this.title, required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A3C) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool isDark;
  const _MetricRow({required this.label, required this.value, required this.color, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(label, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
        const Spacer(),
        Text('${value.toStringAsFixed(1)}%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(value: value / 100, backgroundColor: color.withValues(alpha: 0.12), valueColor: AlwaysStoppedAnimation(color), minHeight: 8),
      ),
    ]);
  }
}
