class Listing {
  final String id;
  final String title;
  final String description;
  final String houseType;
  final int price;
  final String location;
  final double? latitude;
  final double? longitude;
  final List<String> amenities;
  final String status;
  final int viewCount;
  final String maskedContact;
  final List<ListingImage> images;
  final bool isBookmarked;
  final DateTime createdAt;

  Listing({
    required this.id, required this.title, required this.description,
    required this.houseType, required this.price, required this.location,
    this.latitude, this.longitude, required this.amenities,
    required this.status, required this.viewCount,
    required this.maskedContact, required this.images,
    required this.isBookmarked, required this.createdAt,
  });

  factory Listing.fromJson(Map<String, dynamic> j) => Listing(
    id:            j['id'],
    title:         j['title'],
    description:   j['description'] ?? '',
    houseType:     j['house_type'],
    price:         j['price'],
    location:      j['location'],
    latitude:      j['latitude'] != null ? double.tryParse(j['latitude'].toString()) : null,
    longitude:     j['longitude'] != null ? double.tryParse(j['longitude'].toString()) : null,
    amenities:     List<String>.from(j['amenities'] ?? []),
    status:        j['status'],
    viewCount:     j['view_count'] ?? 0,
    maskedContact: j['masked_contact'] ?? '',
    images:        (j['images'] as List? ?? []).map((i) => ListingImage.fromJson(i)).toList(),
    isBookmarked:  j['is_bookmarked'] ?? false,
    createdAt:     DateTime.parse(j['created_at']),
  );
}

class ListingImage {
  final String id;
  final String image;
  final bool isPrimary;

  ListingImage({required this.id, required this.image, required this.isPrimary});

  factory ListingImage.fromJson(Map<String, dynamic> j) => ListingImage(
    id: j['id'].toString(), image: j['image'], isPrimary: j['is_primary'] ?? false,
  );
}
