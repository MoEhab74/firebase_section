import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseServices {
  // Firestore CRUD Operations

  // final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference users = FirebaseFirestore.instance.collection(
    'users',
  );

  static Future<void> addUser(
    String id,
    String name,
    String email,
    String job,
  ) async {
    final user = <String, dynamic>{'name': name, 'email': email, 'job': job};

    // Add user method ===> Using set() to add a new document with a specific ID

    await users
        .doc(id)
        .set(user)
        .then((value) => log("User Added Successfully"))
        .catchError((error) => log("Failed to add user: $error"));

    // Add user method ===> Using add() to add a new document with a unique random ID

    // await users
    //     .add(user)
    //     .then((value) => log("User Added Successfully"))
    //     .catchError((error) => log("Failed to add user: $error"));
  }

  // Return a list of users
  static Stream<QuerySnapshot<Object?>> getUsers() {
    // Return type is a Stream of QuerySnapshot because i deal with a collection not a document
    return users.snapshots(); // _firestore.collection('users').snapshots();
  }

  // Update user method
  static Future<void> updateUser(
    String id,
    Map<String, dynamic> user,
  ) async {
    await users
        .doc(id)
        .update(user)
        .then((value) => log("User Updated Successfully"))
        .catchError((error) => log("Failed to update user: $error"));
  }

  // Delete user method

  Future<void> deleteUser(String id) async {
    await users
        .doc(id)
        .delete()
        .then((value) => log("User Deleted Successfully"))
        .catchError((error) => log("Failed to delete user: $error"));
  }
}
