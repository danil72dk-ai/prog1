import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models.dart';

class OrderRepository {
  OrderRepository({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
    required FirebaseAuth auth,
    required Uuid uuid,
  })  : _firestore = firestore,
        _storage = storage,
        _auth = auth,
        _uuid = uuid;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  final Uuid _uuid;

  Stream<List<Order>> watchMyOrders() {
    final uid = _auth.currentUser!.uid;
    return _firestore
        .collection('orders')
        .where('clientId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Order.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<Order>> watchOpenOrders({String? category, String? city}) {
    Query<Map<String, dynamic>> query = _firestore
        .collection('orders')
        .where('status', isEqualTo: OrderStatus.open.name)
        .orderBy('createdAt', descending: true)
        .limit(20);

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    if (city != null && city.isNotEmpty) {
      query = query.where('location', isEqualTo: city);
    }

    return query
        .snapshots()
        .map((snap) => snap.docs.map((d) => Order.fromMap(d.data(), d.id)).toList());
  }

  Stream<Order> watchOrder(String orderId) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((doc) => Order.fromMap(doc.data()!, doc.id));
  }

  Stream<List<Offer>> watchOffers(String orderId) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .collection('offers')
        .orderBy('price')
        .snapshots()
        .map((snap) => snap.docs.map((d) => Offer.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<Offer>> watchMyOffers() {
    final uid = _auth.currentUser!.uid;
    return _firestore
        .collectionGroup('offers')
        .where('specialistId', isEqualTo: uid)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Offer.fromMap(d.data(), d.id)).toList());
  }

  Future<void> createOrder({
    required String title,
    required String category,
    required String description,
    required List<File> photos,
    String? location,
    num? budget,
  }) async {
    final uid = _auth.currentUser!.uid;
    final orderId = _uuid.v4();
    final photoUrls = <String>[];

    for (final file in photos.take(5)) {
      final ref = _storage.ref('orders/$orderId/${_uuid.v4()}.jpg');
      await ref.putFile(file);
      photoUrls.add(await ref.getDownloadURL());
    }

    await _firestore.collection('orders').doc(orderId).set({
      'clientId': uid,
      'title': title,
      'category': category,
      'description': description,
      'photoUrls': photoUrls,
      'status': OrderStatus.open.name,
      'createdAt': FieldValue.serverTimestamp(),
      'location': location,
      'budget': budget,
    });
  }

  Future<void> createOffer({
    required String orderId,
    required num price,
    String? comment,
  }) async {
    final uid = _auth.currentUser!.uid;
    final offerId = _uuid.v4();
    await _firestore.collection('orders').doc(orderId).collection('offers').doc(offerId).set({
      'orderId': orderId,
      'specialistId': uid,
      'price': price,
      'comment': comment,
      'status': OfferStatus.pending.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> acceptOffer({
    required String orderId,
    required String offerId,
    required String specialistId,
  }) async {
    final batch = _firestore.batch();
    final orderRef = _firestore.collection('orders').doc(orderId);
    batch.update(orderRef, {
      'status': OrderStatus.inProgress.name,
      'assignedSpecialistId': specialistId,
    });
    batch.update(orderRef.collection('offers').doc(offerId), {
      'status': OfferStatus.accepted.name,
    });
    final others = await orderRef.collection('offers').where(FieldPath.documentId, isNotEqualTo: offerId).get();
    for (final offer in others.docs) {
      batch.update(offer.reference, {'status': OfferStatus.rejected.name});
    }
    await batch.commit();
  }
}
