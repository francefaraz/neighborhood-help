
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class HelpBoardScreen extends StatefulWidget {
  const HelpBoardScreen({super.key});

  @override
  State<HelpBoardScreen> createState() => _HelpBoardScreenState();
}

class _HelpBoardScreenState extends State<HelpBoardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  void _offerHelp(DocumentReference requestRef, BuildContext context) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final offerData = {
      'offered_by_id': user.uid,
      'offered_by_name': user.displayName ?? user.email,
      'timestamp': FieldValue.serverTimestamp(),
    };

    try {
      await requestRef.collection('offers').add(offerData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have successfully offered help!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to offer help: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Help Board', style: GoogleFonts.oswald()),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).pushNamed('/profile');
            },
            tooltip: 'Profile',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _auth.signOut();
              Navigator.of(context).pushReplacementNamed('/login');
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('help_requests').orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              final requestRef = request.reference;
              final data = request.data() as Map<String, dynamic>;

              final String title = data['title'] ?? 'No Title';
              final String description = data['description'] ?? 'No Description';
              final String requesterName = data['requester_name'] ?? 'Anonymous';
              final Timestamp timestamp = data['timestamp'] ?? Timestamp.now();
              final formattedDate = DateFormat.yMMMd().add_jm().format(timestamp.toDate());

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            child: Text(requesterName.isNotEmpty ? requesterName[0] : 'A'),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(requesterName, style: GoogleFonts.roboto(fontWeight: FontWeight.bold)),
                              Text(formattedDate, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(
                        title,
                        style: GoogleFonts.oswald(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(description, style: GoogleFonts.openSans(fontSize: 15)),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          StreamBuilder<QuerySnapshot>(
                            stream: requestRef.collection('offers').snapshots(),
                            builder: (context, offerSnapshot) {
                              final offerCount = offerSnapshot.data?.docs.length ?? 0;
                              return Text('$offerCount offers');
                            },
                          ),
                          const Spacer(),
                          StreamBuilder<QuerySnapshot>(
                            stream: requestRef.collection('offers').where('offered_by_id', isEqualTo: currentUser?.uid).snapshots(),
                            builder: (context, offerSnapshot) {
                              final hasOffered = offerSnapshot.data?.docs.isNotEmpty ?? false;

                              return ElevatedButton(
                                onPressed: hasOffered
                                    ? null
                                    : () {
                                        showDialog(
                                          context: context,
                                          builder: (dialogContext) => AlertDialog(
                                            title: const Text('Offer Help'),
                                            content: const Text('Are you sure you want to offer help for this request?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.of(dialogContext).pop(),
                                                child: const Text('Cancel'),
                                              ),
                                              ElevatedButton(
                                                onPressed: () {
                                                  _offerHelp(requestRef, context);
                                                  Navigator.of(dialogContext).pop();
                                                },
                                                child: const Text('Offer Help'),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                child: Text(hasOffered ? 'Help Offered' : 'Offer Help'),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/post_request');
        },
        tooltip: 'Post a Request',
        child: const Icon(Icons.add),
      ),
    );
  }
}
