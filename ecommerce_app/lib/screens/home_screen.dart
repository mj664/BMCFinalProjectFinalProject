import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/cart_screen.dart';
import 'package:ecommerce_app/screens/order_history_screen.dart';
import 'package:ecommerce_app/screens/profile_screen.dart'; // 1. ADD THIS - Import ProfileScreen
import 'package:ecommerce_app/widgets/notification_icon.dart'; // 2. ADD THIS - Import NotificationIcon
import 'package:ecommerce_app/screens/chat_screen.dart'; // 3. ADD THIS - Import ChatScreen
import 'package:provider/provider.dart';

// Sorting options must be top-level in Dart
enum SortOption { newest, oldest, priceHigh, priceLow }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 1. Add state variable for the role
  String _userRole = 'user'; // Default to 'user'
  // 2. Get the current user
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  SortOption _sortOption = SortOption.newest;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text.trim().toLowerCase();
      });
    });
  }

  Future<void> _fetchUserRole() async {
    if (_currentUser == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          _userRole = doc.data()!['role'] ?? 'user';
        });
      }
    } catch (e) {
      print("Error fetching user role: $e");
    }
  }

  // The _signOut function has been removed
  // Logout functionality is now in ProfileScreen

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        
        // 1. --- THIS IS THE CHANGE ---
        //    DELETE your old title:
        /*
        title: Text(_currentUser != null ? 'Welcome, ${_currentUser!.email}' : 'Home'),
        */

        // 2. ADD this new title:
        //    This displays your app logo in the AppBar
        //    Note: The logo should have a transparent background for best results
        title: Image.asset(
          'asset/image/headerlogo.png', // 3. The path to your logo (matches your pubspec.yaml assets folder)
          height: 50, // 4. Increased height for better visibility
          fit: BoxFit.contain, // Maintain aspect ratio
          // The AppBar background is already black, so transparent logo will blend perfectly
        ),
        // 5. 'centerTitle' is now handled by our global AppBarTheme
        
        // --- END OF CHANGE ---
        actions: [
          // Cart icon with badge
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CartScreen(),
                        ),
                      );
                    },
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          cart.itemCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // 2. --- ADD OUR NEW WIDGET ---
          // This widget shows a bell icon with a badge for unread notifications
          const NotificationIcon(),
          // --- END OF NEW WIDGET ---
          
          // Order History button
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'My Orders',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const OrderHistoryScreen(),
                ),
              );
            },
          ),
          // Admin Panel button (only visible for admins)
          if (_userRole == 'admin')
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Admin Panel',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AdminPanelScreen(),
                  ),
                );
              },
            ),
          // 5. --- THIS IS THE CHANGE ---
          //    DELETE the old "Logout" IconButton
          /*
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _signOut, // We are deleting this
          ),
          */

          // 6. ADD this new "Profile" IconButton
          // This replaces the logout button and navigates to the ProfileScreen
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search + Sort row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                // Search bar
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => _searchController.clear(),
                            ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Sort dropdown
                DropdownButton<SortOption>(
                  value: _sortOption,
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() {
                      _sortOption = val;
                    });
                  },
                  items: const [
                    DropdownMenuItem(
                      value: SortOption.newest,
                      child: Text('Newest → Oldest'),
                    ),
                    DropdownMenuItem(
                      value: SortOption.oldest,
                      child: Text('Oldest → Newest'),
                    ),
                    DropdownMenuItem(
                      value: SortOption.priceHigh,
                      child: Text('Price: High → Low'),
                    ),
                    DropdownMenuItem(
                      value: SortOption.priceLow,
                      child: Text('Price: Low → High'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No products found. Add some in the Admin Panel!'),
            );
          }

          // Client-side filter by name
          final products = snapshot.data!.docs.where((d) {
            if (_query.isEmpty) return true;
            final data = d.data() as Map<String, dynamic>;
            final name = (data['name'] as String? ?? '').toLowerCase();
            return name.contains(_query);
          }).toList();

          // Client-side sorting based on selected option
          products.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;
            final aCreated = (aData['createdAt'] as Timestamp?);
            final bCreated = (bData['createdAt'] as Timestamp?);
            final aCreatedMs = aCreated?.millisecondsSinceEpoch ?? 0;
            final bCreatedMs = bCreated?.millisecondsSinceEpoch ?? 0;
            final aPrice = (aData['price'] as num?)?.toDouble() ?? 0.0;
            final bPrice = (bData['price'] as num?)?.toDouble() ?? 0.0;

            switch (_sortOption) {
              case SortOption.newest:
                return bCreatedMs.compareTo(aCreatedMs); // newest first
              case SortOption.oldest:
                return aCreatedMs.compareTo(bCreatedMs); // oldest first
              case SortOption.priceHigh:
                return bPrice.compareTo(aPrice); // high to low
              case SortOption.priceLow:
                return aPrice.compareTo(bPrice); // low to high
            }
          });

          return GridView.builder(
            padding: const EdgeInsets.all(10.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 3 / 4,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final productDoc = products[index];
              final productData = productDoc.data() as Map<String, dynamic>;

              return ProductCard(
                productName: productData['name'] ?? '',
                price: (productData['price'] as num?)?.toDouble() ?? 0.0,
                imageUrl: productData['imageUrl'] ?? '',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(
                        productData: productData,
                        productId: productDoc.id,
                      ),
                    ),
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
      
      // 1. --- REPLACE YOUR 'floatingActionButton:' ---
      //    This adds a "Contact Admin" button for regular users with an unread message badge
      floatingActionButton: _userRole == 'user'
          ? StreamBuilder<DocumentSnapshot>( // 2. A new StreamBuilder
              // 3. Listen to *this user's* chat document
              //    This stream listens to the user's chat document to get unread count
              stream: _firestore.collection('chats').doc(_currentUser!.uid).snapshots(),
              builder: (context, snapshot) {
                
                int unreadCount = 0;
                // 4. Check if the doc exists and has our count field
                //    Extract the unreadByUserCount from the document
                if (snapshot.hasData && snapshot.data!.exists) {
                  // Ensure data is not null before casting
                  final data = snapshot.data!.data();
                  if (data != null) {
                    unreadCount = (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
                  }
                }
       
                // 5. --- THE FIX for "trailing not defined" ---
                //    We wrap the FAB in the Badge widget
                //    This shows a red badge with the unread count
                return Badge(
                  // 6. Show the count in the badge
                  label: Text('$unreadCount'),
                  // 7. Only show the badge if the count is > 0
                  isLabelVisible: unreadCount > 0,
                  // 8. The FAB is now the *child* of the Badge
                  child: FloatingActionButton.extended(
                    icon: const Icon(Icons.support_agent),
                    label: const Text('Contact Admin'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            chatRoomId: _currentUser!.uid,
                          ),
                        ),
                      );
                    },
                  ),
                );
                // --- END OF FIX ---
              },
            )
          : null, // 9. If admin, don't show the FAB
    );
  }
}
