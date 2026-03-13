import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/ngo_listing_model.dart';

class DonationPage extends StatefulWidget {
  final NgoListingModel listing;

  const DonationPage({super.key, required this.listing});

  @override
  State<DonationPage> createState() => _DonationPageState();
}

class _DonationPageState extends State<DonationPage> {

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final locationController = TextEditingController();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  bool loading = false;

  Future donate() async {

    setState(() {
      loading = true;
    });

    final user = FirebaseAuth.instance.currentUser;

    await firestore.collection("donations").add({
      "donorId": user!.uid,
      "donorName": nameController.text,
      "phone": phoneController.text,
      "location": locationController.text,

      "ngoId": widget.listing.ngoId,
      "ngoName": widget.listing.ngoName,

      "itemType": widget.listing.type,
      "foodType": widget.listing.foodType,
      "productName": widget.listing.productName,
      "quantity": widget.listing.quantity,

      "status": "pending",
      "createdAt": Timestamp.now()
    });

    /// Mark listing as claimed
    await firestore
        .collection("ngo_listings")
        .doc(widget.listing.listingId)
        .update({"status": "claimed"});

    setState(() {
      loading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Donation Successful"))
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Donate")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            /// NGO Info
            Text("NGO: ${widget.listing.ngoName}",
                style: const TextStyle(fontSize: 18)),

            const SizedBox(height: 10),

            Text("Location: ${widget.listing.ngoLocation}"),

            const SizedBox(height: 20),

            /// Requirement Info
            if(widget.listing.type == "food")
              Text("Food: ${widget.listing.foodType}"),

            if(widget.listing.type == "product")
              Text("Product: ${widget.listing.productName}"),

            Text("Quantity: ${widget.listing.quantity} ${widget.listing.unit}"),

            const SizedBox(height: 30),

            /// Donor Details

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Your Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone Number",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: "Your Location",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            /// Donate Button

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : donate,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Donate"),
              ),
            )

          ],
        ),
      ),
    );
  }
}