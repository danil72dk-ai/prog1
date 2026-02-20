import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../features/orders/data/order_repository.dart';
import 'models.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((_) => FirebaseAuth.instance);
final firestoreProvider = Provider<FirebaseFirestore>((_) => FirebaseFirestore.instance);
final storageProvider = Provider<FirebaseStorage>((_) => FirebaseStorage.instance);
final messagingProvider = Provider<FirebaseMessaging>((_) => FirebaseMessaging.instance);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(firebaseAuthProvider).currentUser;
  if (user == null) {
    return Stream.value(null);
  }
  return ref
      .watch(firestoreProvider)
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((doc) => doc.data() == null ? null : UserProfile.fromMap(doc.data()!));
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(
    firestore: ref.watch(firestoreProvider),
    storage: ref.watch(storageProvider),
    auth: ref.watch(firebaseAuthProvider),
    uuid: const Uuid(),
  );
});

final fcmBootstrapProvider = FutureProvider<void>((ref) async {
  final messaging = ref.read(messagingProvider);
  await messaging.requestPermission();
  if (Platform.isIOS) {
    await messaging.getAPNSToken();
  }
  final token = await messaging.getToken();
  final user = ref.read(firebaseAuthProvider).currentUser;
  if (token != null && user != null) {
    await ref.read(firestoreProvider).collection('users').doc(user.uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }
});
