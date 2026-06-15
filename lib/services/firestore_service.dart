import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/subscriber_model.dart';

class FirestoreService {
  final CollectionReference subscribersCollection =
  FirebaseFirestore.instance.collection('subscribers');

  Future<void> addSubscriberToFirestore(Subscriber subscriber) async {
    await subscribersCollection.doc(subscriber.id.toString()).set({
      'id': subscriber.id,
      'name': subscriber.name,
      'phone': subscriber.phone,
      'address': subscriber.address,
      'packageName': subscriber.packageName,
      'monthlyPrice': subscriber.monthlyPrice,
      'startDate': subscriber.startDate,
      'endDate': subscriber.endDate,
      'paymentStatus': subscriber.paymentStatus,
      'notes': subscriber.notes,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateSubscriberInFirestore(Subscriber subscriber) async {
    await subscribersCollection.doc(subscriber.id.toString()).update({
      'name': subscriber.name,
      'phone': subscriber.phone,
      'address': subscriber.address,
      'packageName': subscriber.packageName,
      'monthlyPrice': subscriber.monthlyPrice,
      'startDate': subscriber.startDate,
      'endDate': subscriber.endDate,
      'paymentStatus': subscriber.paymentStatus,
      'notes': subscriber.notes,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteSubscriberFromFirestore(int id) async {
    await subscribersCollection.doc(id.toString()).delete();
  }

  Future<void> syncSubscribers(List<Subscriber> subscribers) async {
    for (var subscriber in subscribers) {
      await addSubscriberToFirestore(subscriber);
    }
  }
}