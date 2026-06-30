import 'package:flutter/material.dart';
import 'package:profix/Customer/Request&Rating/Models/FilterTab.dart';
import 'package:profix/Customer/Request&Rating/Screen/RequestDetailsScreen.dart';
import 'package:profix/Customer/Request&Rating/Widget/GlassBackground.dart';
import 'package:profix/Customer/Request&Rating/Widget/GlassFilterChip.dart';
import 'package:profix/Customer/Request&Rating/Widget/GlassRequestCard.dart';

import '../Models/ServiceRequestModel & Rating.dart';
import '../Services/ServiceRequestApi & Rating.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  List<ServiceRequestModel> _allRequests = [];
  FilterTab _selectedTab = FilterTab.all;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await ServiceRequestApi.getMyRequests();

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.success) {
        _allRequests = result.data ?? [];
      } else {
        _errorMessage = result.errorMessage;
      }
    });
  }

  List<ServiceRequestModel> get _filteredRequests {
    switch (_selectedTab) {
      case FilterTab.all:
        return _allRequests;
      case FilterTab.pending:
        return _allRequests
            .where((r) => r.normalizedStatus == RequestStatus.pending)
            .toList();
      case FilterTab.inProgress:
        return _allRequests
            .where((r) => r.normalizedStatus == RequestStatus.inProgress)
            .toList();
      case FilterTab.completed:
        return _allRequests
            .where((r) => r.normalizedStatus == RequestStatus.completed)
            .toList();
    }
  }

  void _openDetails(ServiceRequestModel request) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestDetailsScreen(requestId: request.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: GlassBackground(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _fetchRequests,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'My Requests',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              GlassFilterChip(
                                label: 'All',
                                icon: Icons.build,
                                selected: _selectedTab == FilterTab.all,
                                onTap: () => setState(
                                  () => _selectedTab = FilterTab.all,
                                ),
                              ),
                              const SizedBox(width: 10),
                              GlassFilterChip(
                                label: 'Pending',
                                icon: Icons.access_time,
                                selected: _selectedTab == FilterTab.pending,
                                onTap: () => setState(
                                  () => _selectedTab = FilterTab.pending,
                                ),
                              ),
                              const SizedBox(width: 10),
                              GlassFilterChip(
                                label: 'In progress',
                                icon: Icons.build_circle_outlined,
                                selected: _selectedTab == FilterTab.inProgress,
                                onTap: () => setState(
                                  () => _selectedTab = FilterTab.inProgress,
                                ),
                              ),
                              const SizedBox(width: 10),
                              GlassFilterChip(
                                label: 'Completed',
                                icon: Icons.check_circle_outline,
                                selected: _selectedTab == FilterTab.completed,
                                onTap: () => setState(
                                  () => _selectedTab = FilterTab.completed,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildBody(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return SliverFillRemaining(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _fetchRequests,
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final requests = _filteredRequests;

    if (requests.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Text(
            'لا توجد طلبات في هذا التصنيف',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final request = requests[index];
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: GlassRequestCard(
            request: request,
            onTap: () => _openDetails(request),
          ),
        );
      }, childCount: requests.length),
    );
  }
}
