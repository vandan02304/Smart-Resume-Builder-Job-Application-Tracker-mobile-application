import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/application_status.dart';
import '../../models/job_application.dart';
import '../../providers/application_provider.dart';
import '../../providers/resume_provider.dart';
import '../../widgets/application_card.dart';
import '../../widgets/empty_state.dart';
import '../application/application_detail_screen.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});
  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final _searchCtrl = TextEditingController();
  ApplicationStatus? _statusFilter;
  String? _resumeFilter;
  DateTime? _startDate;
  DateTime? _endDate;
  List<JobApplication> _results = [];
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplicationProvider>().loadApplications();
      context.read<ResumeProvider>().loadResumes();
      _performSearch();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _performSearch() {
    final provider = context.read<ApplicationProvider>();
    setState(() {
      _hasSearched = true;
      if (_searchCtrl.text.isNotEmpty) {
        _results = provider.search(_searchCtrl.text);
      } else {
        _results = provider.filter(
          status: _statusFilter,
          resumeId: _resumeFilter,
          startDate: _startDate,
          endDate: _endDate,
        );
      }
      // Apply additional filters on search results
      if (_searchCtrl.text.isNotEmpty && (_statusFilter != null || _resumeFilter != null)) {
        if (_statusFilter != null) {
          _results = _results.where((a) => a.status == _statusFilter).toList();
        }
        if (_resumeFilter != null) {
          _results = _results.where((a) => a.resumeId == _resumeFilter).toList();
        }
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _statusFilter = null;
      _resumeFilter = null;
      _startDate = null;
      _endDate = null;
      _hasSearched = false;
      _results = [];
    });
    _performSearch();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resumeProvider = context.watch<ResumeProvider>();
    final hasFilters = _statusFilter != null || _resumeFilter != null || _startDate != null || _endDate != null || _searchCtrl.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
        actions: [
          if (hasFilters)
            TextButton(onPressed: _clearFilters, child: const Text('Clear All')),
        ],
      ),
      body: Column(children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => _performSearch(),
            decoration: InputDecoration(
              hintText: 'Search by company, role, or ID...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () { _searchCtrl.clear(); _performSearch(); })
                  : null,
              filled: true,
              fillColor: isDark ? const Color(0xFF2A2A3C) : const Color(0xFFF1F5F9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),

        // Filter Chips
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              // Status Filter
              _FilterChipWidget(
                label: _statusFilter?.displayName ?? 'Status',
                isActive: _statusFilter != null,
                onTap: () => _showStatusFilter(),
              ),
              const SizedBox(width: 8),
              // Resume Filter
              _FilterChipWidget(
                label: _resumeFilter != null
                    ? resumeProvider.resumes.where((r) => r.id == _resumeFilter).isNotEmpty
                        ? resumeProvider.resumes.firstWhere((r) => r.id == _resumeFilter).title
                        : 'Resume'
                    : 'Resume',
                isActive: _resumeFilter != null,
                onTap: () => _showResumeFilter(),
              ),
              const SizedBox(width: 8),
              // Date Filter
              _FilterChipWidget(
                label: _startDate != null ? '${DateFormatter.formatShortDate(_startDate!)} - ${_endDate != null ? DateFormatter.formatShortDate(_endDate!) : 'Now'}' : 'Date Range',
                isActive: _startDate != null,
                onTap: () => _showDateFilter(),
              ),
            ],
          ),
        ),

        // Results Count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            Text('${_results.length} results', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
            const Spacer(),
            if (hasFilters)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('Filtered', style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500)),
              ),
          ]),
        ),

        // Results
        Expanded(
          child: _results.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: _hasSearched ? 'No Results Found' : 'Start Searching',
                  message: _hasSearched ? 'Try different search terms or filters' : 'Search for applications by company, role, or use filters',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final app = _results[index];
                    return ApplicationCard(
                      application: app,
                      onTap: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => ApplicationDetailScreen(application: app)));
                        if (mounted) _performSearch();
                      },
                    );
                  },
                ),
        ),
      ]),
    );
  }

  void _showStatusFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Filter by Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.all_inclusive_rounded),
            title: const Text('All'),
            selected: _statusFilter == null,
            onTap: () { setState(() => _statusFilter = null); Navigator.pop(ctx); _performSearch(); },
          ),
          ...ApplicationStatus.values.map((s) => ListTile(
            leading: Icon(AppColors.getStatusIcon(s.displayName), color: AppColors.getStatusColor(s.displayName)),
            title: Text(s.displayName),
            selected: _statusFilter == s,
            onTap: () { setState(() => _statusFilter = s); Navigator.pop(ctx); _performSearch(); },
          )),
        ]),
      ),
    );
  }

  void _showResumeFilter() {
    final resumes = context.read<ResumeProvider>().resumes;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Filter by Resume', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.all_inclusive_rounded),
            title: const Text('All Resumes'),
            selected: _resumeFilter == null,
            onTap: () { setState(() => _resumeFilter = null); Navigator.pop(ctx); _performSearch(); },
          ),
          ...resumes.map((r) => ListTile(
            leading: const Icon(Icons.description_rounded, color: AppColors.primary),
            title: Text(r.displayTitle),
            selected: _resumeFilter == r.id,
            onTap: () { setState(() => _resumeFilter = r.id); Navigator.pop(ctx); _performSearch(); },
          )),
        ]),
      ),
    );
  }

  void _showDateFilter() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDateRange: _startDate != null && _endDate != null ? DateTimeRange(start: _startDate!, end: _endDate!) : null,
    );
    if (range != null) {
      setState(() { _startDate = range.start; _endDate = range.end; });
      _performSearch();
    }
  }
}

class _FilterChipWidget extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _FilterChipWidget({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.filter_list_rounded, size: 16, color: isActive ? Colors.white : AppColors.primary),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isActive ? Colors.white : AppColors.primary)),
        ]),
      ),
    );
  }
}
