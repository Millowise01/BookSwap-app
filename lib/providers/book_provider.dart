import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import '../models/book_model.dart';

class BookProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<BookModel>> getAllBooks() {
    return _firestore
        .collection('books')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookModel.fromMap(doc.data()))
            .toList());
  }

  Stream<List<BookModel>> getUserBooks() {
    return _firestore
        .collection('books')
        .where('ownerId', isEqualTo: _auth.currentUser?.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookModel.fromMap(doc.data()))
            .toList());
  }

  Future<String?> addBook(String title, String author, String swapFor, 
      String condition, File imageFile) async {
    try {
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference ref = _storage.ref().child('book_images').child(fileName);
      UploadTask uploadTask = ref.putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      String imageUrl = await snapshot.ref.getDownloadURL();

      String bookId = _firestore.collection('books').doc().id;
      BookModel book = BookModel(
        id: bookId,
        title: title,
        author: author,
        swapFor: swapFor,
        condition: condition,
        imageUrl: imageUrl,
        ownerId: _auth.currentUser!.uid,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('books').doc(bookId).set(book.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateBook(String bookId, String title, String author, 
      String swapFor, String condition) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'title': title,
        'author': author,
        'swapFor': swapFor,
        'condition': condition,
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteBook(String bookId) async {
    try {
      await _firestore.collection('books').doc(bookId).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateBookStatus(String bookId, String status, String? swapOfferId) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'status': status,
        'swapOfferId': swapOfferId,
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}