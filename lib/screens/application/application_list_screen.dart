import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/application_provider.dart';
import '../../widgets/application_card.dart';
import '../../widgets/empty_state.dart';
import 'application_entry_screen.dart';
import 'application_detail_screen.dart';

class ApplicationListScreen extends StatefulWidget {
  const ApplicationListScreen({super.key});
  @override
  State<ApplicationListScreen> createState() => _ApplicationListScreenState();
}

class _ApplicationListScreenState extends State<ApplicationListScreen> {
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
    final provider = context.watch<ApplicationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Applications'),
        actions: [
          if (provider.applications.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${provider.applications.length} apps', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
                ),
              ),
            ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.applications.isEmpty
              ? EmptyState(
                  icon: Icons.work_outline_rounded,
                  title: 'No Applications Yet',
                  message: 'Start tracking your job applications here!',
                  actionLabel: 'Add Application',
                  onAction: () => _navigateToEntry(context),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.applications.length,
                  itemBuilder: (context, index) {
                    final app = provider.applications[index];
                    return ApplicationCard(
                      application: app,
                      onTap: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => ApplicationDetailScreen(application: app)));
                        if (mounted) provider.loadApplications();
                      },
                    );
                  },
                ),
      floatingActionButton: provider.applications.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _navigateToEntry(context),
              child: const Icon(Icons.add_rounded),
            )
          : null,
    );
  }

  void _navigateToEntry(BuildContext context) async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const ApplicationEntryScreen()));
    if (result == true && mounted) {
      context.read<ApplicationProvider>().loadApplications();
    }
  }
}
