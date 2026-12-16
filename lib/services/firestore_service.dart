
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create - Save Trip Plan
  Future<void> saveTripPlan({
    required String destinationName,
    required String location,
    required DateTime travelDate,
    required int travellers,
    required String notes,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    await _firestore.collection('tripPlans').add({
      'userId': user.uid,
      'destinationName': destinationName,
      'location': location,
      'travelDate': Timestamp.fromDate(travelDate),
      'travellers': travellers,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Read - Get Trip Plans
  Future<List<Map<String, dynamic>>> getTripPlans() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    final snapshot = await _firestore
        .collection('tripPlans')
        .where('userId', isEqualTo: user.uid)
        .get();

    return snapshot.docs.map((document) {
      return {
        'id': document.id,
        ...document.data(),
      };
    }).toList();
  }

  // Update Code
  Future<void> updateTripPlan({
    required String documentId,
    required String destinationName,
    required String location,
    required DateTime travelDate,
    required int travellers,
    required String notes,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    await _firestore
        .collection('tripPlans')
        .doc(documentId)
        .update({
      'destinationName': destinationName,
      'location': location,
      'travelDate': Timestamp.fromDate(travelDate),
      'travellers': travellers,
      'notes': notes,
    });
  }

  // Delete Code
  Future<void> deleteTripPlan(String documentId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    await _firestore
        .collection('tripPlans')
        .doc(documentId)
        .delete();
  }
}
