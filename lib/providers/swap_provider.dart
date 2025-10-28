import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/swap_model.dart';

class SwapProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String?> initiateSwap(String bookRequestedId, String recipientId) async {
    try {
      String swapId = _firestore.collection('swaps').doc().id;
      SwapModel swap = SwapModel(
        id: swapId,
        bookOfferedId: '',
        bookRequestedId: bookRequestedId,
        senderId: _auth.currentUser!.uid,
        recipientId: recipientId,
        timestamp: DateTime.now(),
      );

      await _firestore.collection('swaps').doc(swapId).set(swap.toMap());
      
      await _firestore.collection('books').doc(bookRequestedId).update({
        'status': 'Pending',
        'swapOfferId': swapId,
      });

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> respondToSwap(String swapId, String response) async {
    try {
      await _firestore.collection('swaps').doc(swapId).update({
        'state': response,
      });

      DocumentSnapshot swapDoc = await _firestore.collection('swaps').doc(swapId).get();
      SwapModel swap = SwapModel.fromMap(swapDoc.data() as Map<String, dynamic>);

      String newStatus = response == 'Accepted' ? 'Accepted' : 'Active';
      await _firestore.collection('books').doc(swap.bookRequestedId).update({
        'status': newStatus,
        'swapOfferId': response == 'Rejected' ? null : swapId,
      });

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Stream<List<SwapModel>> getUserSwaps() {
    return _firestore
        .collection('swaps')
        .where('senderId', isEqualTo: _auth.currentUser?.uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SwapModel.fromMap(doc.data()))
            .toList());
  }

  Stream<List<SwapModel>> getReceivedSwaps() {
    return _firestore
        .collection('swaps')
        .where('recipientId', isEqualTo: _auth.currentUser?.uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SwapModel.fromMap(doc.data()))
            .toList());
  }
}