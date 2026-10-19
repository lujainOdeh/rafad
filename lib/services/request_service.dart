import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/request_model.dart';

class RequestService {
  final CollectionReference _requestsCollection =
      FirebaseFirestore.instance.collection('requests');

  Future<void> createRequest(RequestModel request) async {
    try {
      await _requestsCollection.doc(request.request_id).set(request.toJson());
    } on FirebaseException catch (e) {
      print('Error creating request: ${e.message}');
      rethrow;
    }
  }

  Future<List<RequestModel>> getUserRequests(String userId) async {
    try {
      final QuerySnapshot querySnapshot = await _requestsCollection
          .where('requester_id', isEqualTo: userId)
          .get();
      return querySnapshot.docs
          .map((doc) => RequestModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } on FirebaseException catch (e) {
      print('Error getting user requests: ${e.message}');
      rethrow;
    }
  }

  Future<List<RequestModel>> getIncomingRequestsForEntity(String entityId) async {
    try {
      final QuerySnapshot querySnapshot = await _requestsCollection
          .where('target_entity_id', isEqualTo: entityId)
          .get();
      return querySnapshot.docs
          .map((doc) => RequestModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } on FirebaseException catch (e) {
      print('Error getting incoming requests for entity: ${e.message}');
      rethrow;
    }
  }

  Future<void> updateRequestStatus(
      String requestId, String status, String? notes) async {
    try {
      await _requestsCollection.doc(requestId).update({
        'status': status,
        if (notes != null) 'decision_notes': notes,
      });
    } on FirebaseException catch (e) {
      print('Error updating request status: ${e.message}');
      rethrow;
    }
  }
}