import 'dart:developer';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_section/services/firebase_services.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final remoteConfig = FirebaseRemoteConfig.instance;

  String title = 'Home Screen';
  @override
  void initState() {
    setRemoteConfig();
    fetchTitle();
    super.initState();
  }

  Future<void> setRemoteConfig() async {
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        // minimumFetchInterval ===> The time needed to wait to fetch new values from Remote Config to your app
        minimumFetchInterval: Duration.zero,
      ),
    );
  }

  Future<void> fetchTitle() async {
    try {
      await remoteConfig.fetchAndActivate();
      final newTitle = remoteConfig.getString('mainTitle');
      log('Fetched title: $newTitle');

      setState(() {
        title = newTitle;
      });
    } catch (e) {
      log('Failed to fetch remote config: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Add action
          FirebaseServices.addUser(
            'boda_74',
            'Boda74',
            'boda74@example.com',
            'Developer',
          );
        },
        child: const Icon(Icons.add),
      ),
      appBar: AppBar(
        title: const Text('Home Screen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Search action
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: StreamBuilder(
              // Listen to the usersDocuments of the users collection
              // users.snapshots() ===> A real-time snapshot of the users collection
              stream: FirebaseServices.getUsers(),
              // asyncSnapshot is of type AsyncSnapshot<QuerySnapshot> ===> QuerySnapshot contains a list of DocumentSnapshot
              // each DocumentSnapshot contains the data of a single document
              builder: (context, asyncSnapshot) {
                if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (asyncSnapshot.hasError) {
                  return Center(child: Text('Error: ${asyncSnapshot.error}'));
                } else if (asyncSnapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'Add Users To Show Here',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: asyncSnapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final userDoc = asyncSnapshot.data!.docs[index];
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ListTile(
                        leading: const Icon(Icons.person),
                        onTap: () {
                          // Tap action
                        },
                        iconColor: Colors.blue,
                        tileColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        style: ListTileStyle.drawer,
                        title: Text('Item ${userDoc['name']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            // Delete action
                            FirebaseServices().deleteUser(userDoc.id);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void mySnackBar(BuildContext context, {required String message}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }
}
