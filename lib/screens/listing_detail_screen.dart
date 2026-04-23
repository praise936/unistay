import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/listings_provider.dart';
import '../providers/auth_provider.dart';
import '../core/theme.dart';
import '../core/api_client.dart';

class ListingDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const ListingDetailScreen({super.key, required this.id});

  @override
  ConsumerState<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends ConsumerState<ListingDetailScreen> {
  String? _unlockedContact;
  String? _unlockedAddress;
  bool _unlocking = false;

  Future<void> _unlockContact() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) {
      context.push('/auth/phone');
      return;
    }
    setState(() => _unlocking = true);
    try {
      final res = await ApiClient.instance.get('/unlocks/${widget.id}/contact/');
      setState(() {
        _unlockedContact = res.data['contact_phone'];
        _unlockedAddress = res.data['exact_address'];
      });
    } catch (e) {
      // 402 = payment required
      _showPaymentSheet();
    } finally {
      setState(() => _unlocking = false);
    }
  }

  void _showPaymentSheet() {
    showModalBottomSheet(context: context, builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Unlock Contact', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Pay KES 20 via M-Pesa to view full contact details & address for 2 hours.'),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ApiClient.instance.post('/payments/initiate/', data: {
                'purpose': 'unlock',
                'listing_id': widget.id,
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('STK Push sent to your phone! Pay to unlock.')));
            },
            child: const Text('Pay KES 20 via M-Pesa'),
          )),
      ]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final listingAsync = ref.watch(listingDetailProvider(widget.id));

    return Scaffold(
      body: listingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:   (e, _) => Center(child: Text('Error: $e')),
        data:    (listing) => CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: listing.images.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: listing.images.first.image,
                      fit: BoxFit.cover,
                    )
                  : Container(color: Colors.grey.shade200,
                      child: const Icon(Icons.home, size: 80, color: Colors.grey)),
            ),
          ),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(listing.title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('KES ${NumberFormat('#,###').format(listing.price)}/mo',
                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(listing.location, style: const TextStyle(color: Colors.grey)),
                const SizedBox(width: 8),
                const Icon(Icons.remove_red_eye, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${listing.viewCount} views', style: const TextStyle(color: Colors.grey)),
              ]),
              const SizedBox(height: 16),
              if (listing.amenities.isNotEmpty) ...[
                const Text('Amenities', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8,
                  children: listing.amenities.map((a) => Chip(
                    label: Text(a),
                    backgroundColor: AppTheme.success.withOpacity(0.1),
                  )).toList()),
                const SizedBox(height: 16),
              ],
              if (listing.description.isNotEmpty) ...[
                const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Text(listing.description),
                const SizedBox(height: 24),
              ],
              // Contact section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _unlockedContact != null
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Contact Landlord',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.phone, color: AppTheme.success),
                          const SizedBox(width: 8),
                          Text(_unlockedContact!, style: const TextStyle(fontSize: 18)),
                        ]),
                        if (_unlockedAddress!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.location_on, color: AppTheme.primary),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_unlockedAddress!)),
                          ]),
                        ],
                      ])
                    : Column(children: [
                        Row(children: [
                          const Icon(Icons.lock_outline, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(listing.maskedContact,
                            style: const TextStyle(fontSize: 18, color: Colors.grey, letterSpacing: 2)),
                        ]),
                        const SizedBox(height: 12),
                        SizedBox(width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _unlocking ? null : _unlockContact,
                            icon: _unlocking
                                ? const SizedBox(width: 16, height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.lock_open),
                            label: const Text('Unlock Contact — KES 20'),
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondary),
                          )),
                      ]),
              ),
            ]),
          )),
        ]),
      ),
    );
  }
}
