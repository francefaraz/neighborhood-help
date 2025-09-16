
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('You are not logged in.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile', style: GoogleFonts.oswald()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.displayName ?? 'No Name',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              user.email ?? 'No Email',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            Text(
              'My Help Requests',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('help_requests')
                    .where('requester_id', isEqualTo: user.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Something went wrong');
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final requests = snapshot.data!.docs;

                  if (requests.isEmpty) {
                    return const Center(child: Text('You have not posted any requests.'));
                  }

                  return ListView.builder(
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final request = requests[index];
                      return ListTile(
                        title: Text(request['title']),
                        subtitle: Text(request['description']),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'My Offered Help',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collectionGroup('offers')
                    .where('offered_by_id', isEqualTo: user.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    // This is the new line to print the error
                    print("Error in 'My Offered Help' StreamBuilder: ${snapshot.error}");
                    return const Text('Something went wrong');
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final offers = snapshot.data!.docs;

                  if (offers.isEmpty) {
                    return const Center(child: Text('You have not offered to help with any requests.'));
                  }

                  return ListView.builder(
                    itemCount: offers.length,
                    itemBuilder: (context, index) {
                      final offer = offers[index];
                      // The offer itself doesn't have the request title,
                      // so we need to fetch the parent request document.
                      return FutureBuilder<DocumentSnapshot>(
                        future: (offer.reference.parent.parent!).get(),
                        builder: (context, requestSnapshot) {
                          if (requestSnapshot.hasError) {
                            return const ListTile(
                              title: Text('Error loading request'),
                              subtitle: Text('Could not load details'),
                            );
                          }
                          if (requestSnapshot.connectionState == ConnectionState.waiting) {
                              return const ListTile(title: Text('Loading...'));
                          }
                          if (!requestSnapshot.hasData || !requestSnapshot.data!.exists) {
                              return const ListTile(
                                  title: Text('Request not found'),
                                  subtitle: Text('The original request may have been deleted.'),
                              );
                          }
                          final request = requestSnapshot.data!;
                          return ListTile(
                            title: Text(request['title']),
                            subtitle: const Text('You offered to help'),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
