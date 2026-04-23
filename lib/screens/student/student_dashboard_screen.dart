import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../core/api_client.dart';
import '../../models/listing.dart';
import '../../widgets/listing_card.dart';

class StudentDashboardScreen extends ConsumerStatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  ConsumerState<StudentDashboardScreen> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends ConsumerState<StudentDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  List<Listing> _bookmarks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final res = await ApiClient.instance.get('/listings/my/bookmarks/');
    setState(() {
      _bookmarks = (res.data as List).map((j) => Listing.fromJson(j)).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${user?.name.isNotEmpty == true ? user!.name : user?.phoneNumber ?? ''}'),
        actions: [
          if (user?.isPremium == false)
            TextButton.icon(
              icon: const Icon(Icons.star, color: Colors.amber),
              label: const Text('Go Premium'),
              onPressed: () async {
                await ApiClient.instance.post('/payments/initiate/', data: {'purpose': 'premium'});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Check your phone for M-Pesa prompt')));
              },
            ),
          IconButton(icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authNotifierProvider.notifier).logout();
              context.go('/');
            }),
        ],
        bottom: TabBar(controller: _tabs, tabs: const [
          Tab(text: 'Saved Houses'),
          Tab(text: 'Preferences'),
        ]),
      ),
      body: TabBarView(controller: _tabs, children: [
        _loading
            ? const Center(child: CircularProgressIndicator())
            : _bookmarks.isEmpty
                ? const Center(child: Text('No saved houses yet'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _bookmarks.length,
                    itemBuilder: (_, i) => ListingCard(listing: _bookmarks[i]),
                  ),
        const _PreferencesTab(),
      ]),
    );
  }
}

class _PreferencesTab extends ConsumerStatefulWidget {
  const _PreferencesTab();
  @override
  ConsumerState<_PreferencesTab> createState() => _PreferencesTabState();
}

class _PreferencesTabState extends ConsumerState<_PreferencesTab> {
  RangeValues _budget = const RangeValues(2000, 10000);
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final res = await ApiClient.instance.get('/auth/preferences/');
      setState(() {
        _budget = RangeValues(
          res.data['budget_min'].toDouble(),
          res.data['budget_max'].toDouble(),
        );
        _loading = false;
      });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _save() async {
    await ApiClient.instance.put('/auth/preferences/', data: {
      'budget_min': _budget.start.toInt(),
      'budget_max': _budget.end.toInt(),
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preferences saved!')));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Padding(padding: const EdgeInsets.all(20), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Budget Range: KES ${_budget.start.toInt()} – ${_budget.end.toInt()}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        RangeSlider(
          values: _budget,
          min: 500, max: 30000, divisions: 60,
          onChanged: (v) => setState(() => _budget = v),
        ),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity,
          child: ElevatedButton(onPressed: _save, child: const Text('Save Preferences'))),
      ],
    ));
  }
}
