import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/request_model.dart';

class RequestService {
  RequestService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _collectionName = 'requests';
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _requestCollection =>
      _firestore.collection(_collectionName);

  Future<String> createRequest(RequestModel request) async {
    try {
      final DocumentReference<Map<String, dynamic>> document =
          request.id.isEmpty
          ? _requestCollection.doc()
          : _requestCollection.doc(request.id);
      final Map<String, dynamic> data = request.toJson();
      data['id'] = document.id;
      await document.set(data);
      return document.id;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to create request: $error'),
        stackTrace,
      );
    }
  }

  Future<List<RequestModel>> getRequestsByRequester(String requesterId) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
          await _requestCollection
              .where('requesterId', isEqualTo: requesterId)
              .get();
      return _mapDocuments(snapshot);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception(
          'Failed to fetch requests for requester $requesterId: $error',
        ),
        stackTrace,
      );
    }
  }

  Future<List<RequestModel>> getIncomingRequests(String ownerId) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
          await _requestCollection.where('ownerId', isEqualTo: ownerId).get();
      return _mapDocuments(snapshot);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception(
          'Failed to fetch incoming requests for owner $ownerId: $error',
        ),
        stackTrace,
      );
    }
  }

  Future<void> acceptRequest(String requestId) =>
      updateRequestStatus(requestId, 'accepted');

  Future<void> rejectRequest(String requestId) =>
      updateRequestStatus(requestId, 'rejected');

  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      await _requestCollection.doc(requestId).update(<String, dynamic>{
        'status': status,
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to update request $requestId status: $error'),
        stackTrace,
      );
    }
  }

  List<RequestModel> _mapDocuments(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map(
          (DocumentSnapshot<Map<String, dynamic>> document) =>
              RequestModel.fromJson(<String, dynamic>{
                ...document.data()!,
                'id': document.id,
              }),
        )
        .toList();
  }
}
