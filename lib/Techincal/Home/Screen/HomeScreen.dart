import 'package:flutter/material.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';
import 'package:profix/Techincal/Home/Service/ServiceRequestApiTechical.dart';
import 'package:profix/Techincal/Home/Widget/GlassContainer.dart';
import 'package:profix/Techincal/Home/Widget/LiveLocation.dart';
import 'package:profix/Techincal/Home/Widget/RequestGlassCard.dart';
import 'package:profix/Techincal/Home/models/ServiceRequestModelTechical.dart'
    show ServiceRequestModel, RequestStatus;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum _Tab { newR, active, done, rejects }

class _HomeScreenState extends State<HomeScreen> {
  _Tab _selectedTab = _Tab.newR;

  List<ServiceRequestModel> _all = [];
  bool _loading = true;
  String? _error;
  // ignore: unused_field
  String? _technicianId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _technicianId = await TokenStorage.getUserId();
      final list = await ServiceRequestApi.getAll();
      setState(() {
        _all = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  bool _matches(ServiceRequestModel r, _Tab tab) {
    switch (tab) {
      case _Tab.newR:
        return r.status == RequestStatus.noTechnicianAvailable;
      case _Tab.active:
        return r.status == RequestStatus.assigned ||
            r.status == RequestStatus.inProgress;
      case _Tab.done:
        return r.status == RequestStatus.completed;
      case _Tab.rejects:
        return r.status == RequestStatus.rejected;
    }
  }

  List<ServiceRequestModel> get _filtered =>
      _all.where((r) => _matches(r, _selectedTab)).toList();

  int _countFor(_Tab tab) => _all.where((r) => _matches(r, tab)).length;

  Future<void> _acceptRequest(ServiceRequestModel request) async {
    try {
      await ServiceRequestApi.updateStatus(request.id, RequestStatus.assigned);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LiveLocationScreen(request: request)),
      );
      _load();
    } catch (e) {
      _showError('Failed to accept request: $e');
    }
  }

  Future<void> _completeRequest(ServiceRequestModel request) async {
    try {
      await ServiceRequestApi.complete(request.id);
      _load();
    } catch (e) {
      _showError('Failed to complete request: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDCE8FB), Color(0xFFF4F3F0), Color(0xFFE9D9F3)],
        ),
      ),
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 18),
              _buildStatsRow(),
              const SizedBox(height: 18),
              _buildTabsRow(),
              const SizedBox(height: 18),
              Expanded(child: _buildList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFF0B3D91).withOpacity(0.15),
            child: const Icon(
              Icons.engineering,
              color: Color(0xFF0B3D91),
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back',
                  style: TextStyle(fontSize: 15, color: Colors.black54),
                ),
                Text(
                  'Demo User',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final stats = [
      ('New', _countFor(_Tab.newR), const Color(0xFFBDBDBD)),
      ('Active', _countFor(_Tab.active), const Color(0xFF7FD679)),
      ('Done', _countFor(_Tab.done), const Color(0xFF7FA8DD)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: stats
            .map(
              (s) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: s.$3,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${s.$2}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(s.$1, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildTabsRow() {
    final tabs = [
      (_Tab.newR, Icons.schedule, 'New'),
      (_Tab.active, Icons.build_outlined, 'Active'),
      (_Tab.done, Icons.check_box_outlined, 'Done'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: tabs
            .map(
              (t) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GlassPill(
                  selected: _selectedTab == t.$1,
                  onTap: () => setState(() => _selectedTab = t.$1),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(t.$2, size: 16, color: const Color(0xFF0B3D91)),
                      const SizedBox(width: 6),
                      Text(
                        t.$3,
                        style: const TextStyle(
                          color: Color(0xFF0B3D91),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    final items = _filtered;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.schedule, size: 60, color: Colors.black87),
            const SizedBox(height: 14),
            const Text('No requests', style: TextStyle(fontSize: 20)),
          ],
        ),
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 110),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final request = items[index];
        return RequestGlassCard(
          key: ValueKey(request.id),
          request: request,
          index: index,
          onAccept: _selectedTab == _Tab.newR
              ? () => _acceptRequest(request)
              : null,
          onComplete: _selectedTab == _Tab.active
              ? () => _completeRequest(request)
              : null,
        );
      },
    );
  }
}
