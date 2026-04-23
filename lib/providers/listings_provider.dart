import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/listing.dart';
import '../core/api_client.dart';

final listingsProvider = FutureProvider.family<List<Listing>, Map<String,dynamic>>((ref, filters) async {
  final res = await ApiClient.instance.get('/listings/', queryParameters: filters);
  return (res.data['results'] as List).map((j) => Listing.fromJson(j)).toList();
});

final listingDetailProvider = FutureProvider.family<Listing, String>((ref, id) async {
  final res = await ApiClient.instance.get('/listings/$id/');
  return Listing.fromJson(res.data);
});
