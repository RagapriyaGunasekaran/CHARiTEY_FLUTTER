import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'donor_listing_screen.dart';
import 'ngo_dashboard.dart';
import 'volunteer_dashboard.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'create_listing_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final Color duskyRose = const Color(0xFFD08A8A);

  @override
  Widget build(BuildContext context) {

    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUserModel;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    /// HOME SCREEN BASED ON ROLE
    Widget homeScreen;

    if (user.role == 'user') {
      homeScreen = const DonorListingScreen();
    } else if (user.role == 'ngo') {
      homeScreen = const NgoDashboard();
    } else {
      homeScreen = const VolunteerDashboard();
    }

    /// SCREENS
    List<Widget> screens;

    if (user.role == 'ngo') {
      screens = [
        homeScreen,
        const Center(child: Text("Activity")),
        const CreateListingScreen(),
        const ChatListScreen(),
        const ProfileScreen(),
      ];
    } else {
      screens = [
        homeScreen,
        const Center(child: Text("Explore NGOs")),
        const DonorListingScreen(),
        const ChatListScreen(),
        const ProfileScreen(),
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHARITEY'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
              if (!mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          )
        ],
      ),

      body: screens[_currentIndex],

      /// BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: duskyRose,
        unselectedItemColor: Colors.grey,

        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },

        items: user.role == 'ngo'
            ? [
                const BottomNavigationBarItem(
                    icon: Icon(Icons.home), label: 'Home'),

                const BottomNavigationBarItem(
                    icon: Icon(Icons.list_alt), label: 'Activity'),

                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: duskyRose,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                  label: 'Post',
                ),

                const BottomNavigationBarItem(
                    icon: Icon(Icons.chat), label: 'Chats'),

                const BottomNavigationBarItem(
                    icon: Icon(Icons.person), label: 'Profile'),
              ]
            : [
                const BottomNavigationBarItem(
                    icon: Icon(Icons.home), label: 'Home'),

                const BottomNavigationBarItem(
                    icon: Icon(Icons.search), label: 'Explore'),

                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: duskyRose,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite, color: Colors.white),
                  ),
                  label: 'Donate',
                ),

                const BottomNavigationBarItem(
                    icon: Icon(Icons.chat), label: 'Chats'),

                const BottomNavigationBarItem(
                    icon: Icon(Icons.person), label: 'Profile'),
              ],
      ),
    );
  }
}

/// Chat Placeholder
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Chats List'));
  }
}