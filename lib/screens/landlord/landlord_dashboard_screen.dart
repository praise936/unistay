import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../models/listing.dart';
import '../../widgets/listing_card.dart';

class LandlordDashboardScreen extends StatefulWidget {
  const LandlordDashboardScreen({super.key});

  @override
  State<LandlordDashboardScreen> createState() => _LandlordDashboardState();
}

class _LandlordDashboardState extends State<LandlordDashboardScreen> {
  List<Listing> _listings = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final res = await ApiClient.instance.get('/listings/my/listings/');
    setState(() {
      _listings = (res.data as List).map((j) => Listing.fromJson(j)).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final available = _listings.where((l) => l.status == 'available').length;
    final taken     = _listings.where((l) => l.status == 'taken').length;

    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/landlord/create').then((_) => _load()),
        icon: const Icon(Icons.add),
        label: const Text('Post Vacancy'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  _StatCard(label: 'Available', value: available, color: Colors.green),
                  const SizedBox(width: 12),
                  _StatCard(label: 'Taken', value: taken, color: Colors.red),
                  const SizedBox(width: 12),
                  _StatCard(label: 'Total', value: _listings.length, color: Colors.blue),
                ]),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _listings.length,
                  itemBuilder: (_, i) => ListingCard(listing: _listings[i]),
                ),
              ),
            ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(children: [
      Text('$value', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      Text(label, style: const TextStyle(fontSize: 12)),
    ]),
  ));
}
