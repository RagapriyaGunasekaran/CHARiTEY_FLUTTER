import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final user = FirebaseAuth.instance.currentUser;

  String type = "food";

  String? foodType;
  String? productCategory;
  String? productName;

  String unit = "members";
  int quantity = 1;

  final ngoNameController = TextEditingController();
  final locationController = TextEditingController();

  bool loading = false;

  /// FOOD OPTIONS
  final List<String> foodOptions = [
    "Breakfast",
    "Lunch",
    "Dinner",
    "Snacks"
  ];

  /// PRODUCT OPTIONS
  final List<String> productCategories = [
    "Clothes",
    "Furniture",
    "Stationary",
    "Groceries"
  ];

  Future postRequirement() async {

    setState(() {
      loading = true;
    });

    await firestore.collection("ngo_listings").add({

      "ngoId": user!.uid,
      "ngoName": ngoNameController.text,
      "ngoLocation": locationController.text,

      "type": type,

      "foodType": foodType,
      "category": productCategory,
      "productName": productName,

      "quantity": quantity,
      "unit": unit,

      "status": "open",
      "availability": "available",

      "createdAt": Timestamp.now(),
      "liveUntil": Timestamp.now()

    });

    setState(() {
      loading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Requirement Posted"))
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Create Requirement")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// SELECT TYPE
            const Text("Select Requirement Type"),

            Row(
              children: [

                ChoiceChip(
                  label: const Text("Food"),
                  selected: type == "food",
                  onSelected: (_) {
                    setState(() {
                      type = "food";
                    });
                  },
                ),

                const SizedBox(width: 10),

                ChoiceChip(
                  label: const Text("Product"),
                  selected: type == "product",
                  onSelected: (_) {
                    setState(() {
                      type = "product";
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// FOOD TYPE
            if(type == "food")
              DropdownButtonFormField<String>(
                hint: const Text("Select Food Type"),
                items: foodOptions.map((f) {
                  return DropdownMenuItem<String>(
                    value: f,
                    child: Text(f),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    foodType = value;
                  });
                },
              ),

            /// PRODUCT CATEGORY
            if(type == "product")
              DropdownButtonFormField<String>(
                hint: const Text("Select Product Category"),
                items: productCategories.map((p) {
                  return DropdownMenuItem<String>(
                    value: p,
                    child: Text(p),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    productCategory = value;
                  });
                },
              ),

            const SizedBox(height: 20),

            /// PRODUCT NAME
            if(type == "product")
              TextField(
                decoration: const InputDecoration(
                  labelText: "Product Name",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  productName = value;
                },
              ),

            const SizedBox(height: 20),

            /// QUANTITY
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Quantity",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                quantity = int.tryParse(value) ?? 1;
              },
            ),

            const SizedBox(height: 15),

            /// UNIT
            DropdownButtonFormField<String>(
              value: unit,
              items: ["members", "packs", "kg"].map((u) {
                return DropdownMenuItem<String>(
                  value: u,
                  child: Text(u),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  unit = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            /// NGO NAME
            TextField(
              controller: ngoNameController,
              decoration: const InputDecoration(
                labelText: "NGO Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            /// LOCATION
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: "Location",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            /// POST BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : postRequirement,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Post Requirement"),
              ),
            )

          ],
        ),
      ),
    );
  }
}