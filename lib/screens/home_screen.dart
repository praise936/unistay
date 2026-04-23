import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/listings_provider.dart';
import '../widgets/listing_card.dart';
import '../widgets/filter_bar.dart';
import '../core/theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Map<String,dynamic> _filters = {'status': 'available'};

  @override
  Widget build(BuildContext context) {
    final listings  = ref.watch(listingsProvider(_filters));
    final authState = ref.watch(authStateProvider);
    final user      = authState.value;

    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('UniStay', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
          Text('Near Moi University', style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => context.push('/notifications'),
            ),
          IconButton(
            icon: Icon(user != null ? Icons.account_circle : Icons.login_rounded),
            onPressed: () => user != null
                ? context.push(user.role == 'landlord' ? '/landlord/dashboard' : '/student/dashboard')
                : context.push('/auth/phone'),
          ),
        ],
      ),
      body: Column(children: [
        FilterBar(onFilter: (f) => setState(() => _filters = {..._filters, ...f})),
        Expanded(child: listings.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error:   (e, _) => Center(child: Text('Error: $e')),
          data:    (data) => data.isEmpty
              ? const Center(child: Text('No listings available'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: data.length,
                  itemBuilder: (_, i) => ListingCard(listing: data[i]),
                ),
        )),
      ]),
      floatingActionButton: user?.role == 'landlord'
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/landlord/create'),
              icon: const Icon(Icons.add),
              label: const Text('Post Vacancy'),
              backgroundColor: AppTheme.secondary,
            )
          : null,
    );
  }
}
