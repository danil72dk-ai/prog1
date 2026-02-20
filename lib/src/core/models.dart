enum UserRole { client, specialist }
enum OrderStatus { open, inProgress, completed }
enum OfferStatus { pending, accepted, rejected }

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.phone,
    required this.displayName,
    required this.roles,
    this.rating = 0,
    this.photoUrl,
    this.city,
    this.fcmToken,
  });

  final String uid;
  final String phone;
  final String displayName;
  final List<UserRole> roles;
  final double rating;
  final String? photoUrl;
  final String? city;
  final String? fcmToken;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phone': phone,
      'displayName': displayName,
      'roles': roles.map((e) => e.name).toList(),
      'rating': rating,
      'photoUrl': photoUrl,
      'city': city,
      'fcmToken': fcmToken,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] as String,
      phone: map['phone'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      roles: (map['roles'] as List<dynamic>? ?? [])
          .map((e) => UserRole.values.firstWhere((r) => r.name == e))
          .toList(),
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      photoUrl: map['photoUrl'] as String?,
      city: map['city'] as String?,
      fcmToken: map['fcmToken'] as String?,
    );
  }
}

class Order {
  const Order({
    required this.id,
    required this.clientId,
    required this.title,
    required this.category,
    required this.description,
    required this.photoUrls,
    required this.status,
    required this.createdAt,
    this.location,
    this.assignedSpecialistId,
    this.budget,
  });

  final String id;
  final String clientId;
  final String title;
  final String category;
  final String description;
  final List<String> photoUrls;
  final OrderStatus status;
  final DateTime createdAt;
  final String? location;
  final String? assignedSpecialistId;
  final num? budget;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'title': title,
      'category': category,
      'description': description,
      'photoUrls': photoUrls,
      'status': status.name,
      'createdAt': createdAt,
      'location': location,
      'assignedSpecialistId': assignedSpecialistId,
      'budget': budget,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map, String id) {
    return Order(
      id: id,
      clientId: map['clientId'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      photoUrls: (map['photoUrls'] as List<dynamic>? ?? []).cast<String>(),
      status: OrderStatus.values.firstWhere(
        (v) => v.name == map['status'],
        orElse: () => OrderStatus.open,
      ),
      createdAt: (map['createdAt'] as dynamic).toDate() as DateTime,
      location: map['location'] as String?,
      assignedSpecialistId: map['assignedSpecialistId'] as String?,
      budget: map['budget'] as num?,
    );
  }
}

class Offer {
  const Offer({
    required this.id,
    required this.specialistId,
    required this.orderId,
    required this.price,
    required this.createdAt,
    required this.status,
    this.comment,
  });

  final String id;
  final String specialistId;
  final String orderId;
  final num price;
  final DateTime createdAt;
  final OfferStatus status;
  final String? comment;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'specialistId': specialistId,
      'orderId': orderId,
      'price': price,
      'createdAt': createdAt,
      'status': status.name,
      'comment': comment,
    };
  }

  factory Offer.fromMap(Map<String, dynamic> map, String id) {
    return Offer(
      id: id,
      specialistId: map['specialistId'] as String,
      orderId: map['orderId'] as String,
      price: map['price'] as num,
      createdAt: (map['createdAt'] as dynamic).toDate() as DateTime,
      status: OfferStatus.values.firstWhere(
        (v) => v.name == map['status'],
        orElse: () => OfferStatus.pending,
      ),
      comment: map['comment'] as String?,
    );
  }
}
