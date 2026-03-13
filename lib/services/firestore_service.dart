import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ngo_listing_model.dart';
import '../models/donation_model.dart';
import '../models/volunteer_request_model.dart';

class FirestoreService {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // -------------------------------
  // NGO Listings
  // -------------------------------

  /// Create NGO Listing
  Future<void> createNgoListing(NgoListingModel listing) async {
    try {
      await _firestore
          .collection('ngo_listings')
          .doc(listing.listingId)
          .set(listing.toMap());
    } catch (e) {
      print('Error creating listing: $e');
      rethrow;
    }
  }

  /// REAL TIME OPEN LISTINGS (Donor Page)
  Stream<List<NgoListingModel>> getOpenListingsStream() {

    return _firestore
        .collection('ngo_listings')
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {

      if (snapshot.docs.isEmpty) {
        return getDefaultListings();
      }

      return snapshot.docs.map((doc) {
        return NgoListingModel.fromMap(doc.data(), doc.id);
      }).toList();

    });

  }

  /// DEFAULT DATA (when Firestore empty)
  List<NgoListingModel> getDefaultListings() {

    return [

      NgoListingModel(
        listingId: "default1",
        ngoId: "ngo_demo_1",
        ngoName: "Hope Foundation",
        ngoLocation: "Chennai",
        type: "food",
        foodType: "Breakfast",
        quantity: 50,
        unit: "members",
        category: null,
        productName: null,
        availability: "available",
        liveUntil: DateTime.now().add(const Duration(hours: 6)),
        createdAt: DateTime.now(),
        status: "open",
      ),

      NgoListingModel(
        listingId: "default2",
        ngoId: "ngo_demo_2",
        ngoName: "Helping Hands",
        ngoLocation: "Tambaram",
        type: "product",
        foodType: null,
        quantity: 20,
        unit: "packs",
        category: "Clothes",
        productName: "Winter Clothes",
        availability: "available",
        liveUntil: DateTime.now().add(const Duration(hours: 12)),
        createdAt: DateTime.now(),
        status: "open",
      )

    ];
  }

  /// Get NGO Listings for specific NGO
  Stream<List<NgoListingModel>> getNgoListingsStream(String ngoId) {

    return _firestore
        .collection('ngo_listings')
        .where('ngoId', isEqualTo: ngoId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {
        return NgoListingModel.fromMap(doc.data(), doc.id);
      }).toList();

    });

  }

  /// Update listing status
  Future<void> updateListingStatus(String listingId, String newStatus) async {

    try {

      await _firestore
          .collection('ngo_listings')
          .doc(listingId)
          .update({
        'status': newStatus,
      });

    } catch (e) {
      print('Error updating listing status: $e');
      rethrow;
    }

  }

  // -------------------------------
  // Donations
  // -------------------------------

  /// Process Donation (Transaction Safe)
  Future<void> processDonation(DonationModel donation) async {

    try {

      await _firestore.runTransaction((transaction) async {

        DocumentReference listingRef =
            _firestore.collection('ngo_listings').doc(donation.listingId);

        DocumentReference donationRef =
            _firestore.collection('donations').doc(donation.donationId);

        /// Verify listing still open
        DocumentSnapshot listingSnapshot =
            await transaction.get(listingRef);

        if (!listingSnapshot.exists) {
          throw Exception("Listing does not exist!");
        }

        String currentStatus = listingSnapshot.get('status');

        if (currentStatus != 'open') {
          throw Exception("Listing has already been claimed.");
        }

        /// Update listing
        transaction.update(listingRef, {
          'status': 'claimed'
        });

        /// Save donation
        transaction.set(donationRef, donation.toMap());

        /// Create volunteer request automatically
        DocumentReference volunteerRequestRef =
            _firestore.collection('volunteer_requests').doc();

        VolunteerRequestModel vRequest = VolunteerRequestModel(
          requestId: volunteerRequestRef.id,
          ngoId: donation.ngoId,
          donorId: donation.donorId,
          listingId: donation.listingId,
          status: 'pending',
          createdAt: DateTime.now(),
        );

        transaction.set(volunteerRequestRef, vRequest.toMap());

      });

    } catch (e) {
      print('Error processing donation: $e');
      rethrow;
    }

  }

  /// Get donations for donor profile
  Stream<List<DonationModel>> getUserDonationsStream(String donorId) {

    return _firestore
        .collection('donations')
        .where('donorId', isEqualTo: donorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {
        return DonationModel.fromMap(doc.data(), doc.id);
      }).toList();

    });

  }
}