import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/ngo_listing_model.dart';
import '../providers/auth_provider.dart';
import 'create_listing_screen.dart';

class NgoDashboard extends StatefulWidget {
  const NgoDashboard({super.key});

  @override
  State<NgoDashboard> createState() => _NgoDashboardState();
}

class _NgoDashboardState extends State<NgoDashboard> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUserModel;

    if (user == null) {
      return const Center(child: Text('User not found'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("NGO Dashboard"),
      ),

      /// LISTINGS STREAM
      body: StreamBuilder<List<NgoListingModel>>(
        stream: _firestoreService.getNgoListingsStream(user.uid),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final listings = snapshot.data ?? [];

          /// NO LISTINGS
          if (listings.isEmpty) {
            return const Center(
              child: Text(
                'You have not created any listings yet.',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          /// LISTINGS UI
          return ListView.builder(
            itemCount: listings.length,

            itemBuilder: (context, index) {

              final listing = listings[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

                child: ListTile(

                  /// TITLE
                  title: Text(
                    listing.type == 'food'
                        ? 'Food: ${listing.foodType}'
                        : 'Product: ${listing.productName}',
                  ),

                  /// DETAILS
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text('Quantity: ${listing.quantity} ${listing.unit}'),

                      Text('Location: ${listing.ngoLocation}'),

                      Text('Status: ${listing.status}'),

                    ],
                  ),

                  /// STATUS ICON
                  trailing: Icon(
                    listing.status == 'open'
                        ? Icons.check_circle_outline
                        : Icons.check_circle,

                    color: listing.status == 'open'
                        ? Colors.green
                        : Colors.grey,
                  ),

                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),

      /// CREATE REQUIREMENT BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: () {

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateListingScreen(),
            ),
          );

        },

        tooltip: 'Create Requirement',

        child: const Icon(Icons.add),
      ),
    );
  }
}