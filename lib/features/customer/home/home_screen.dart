// lib/features/customer/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/features/shared/presentation/providers/auth_provider.dart';
import 'package:myapp/features/shared/presentation/providers/location_provider.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedCategory = 'All';
  String _selectedFilter = 'All';
  RangeValues _priceRange = const RangeValues(0, 5000);
  String _searchQuery = '';

  final List<String> _categories = [
    'All',
    'Burger',
    'Pizza',
    'Desi',
    'BBQ',
    'Biryani',
    'Chinese',
    'Desserts',
    'Drinks',
  ];

  final List<String> _filters = [
    'All',
    'Best Seller',
    'Top Rated',
    'Free Delivery',
    'Under Rs 500',
    'New',
  ];

  final List<Map<String, dynamic>> _posts = [
    {
      'id': '1',
      'name': 'Classic Smash Burger',
      'restaurant': 'Burger Planet',
      'city': 'Islamabad',
      'price': 750,
      'rating': 4.8,
      'totalRatings': 240,
      'category': 'Burger',
      'tag': 'Best Seller',
      'freeDelivery': true,
      'deliveryTime': '20-30',
      'bgColor': 0xFFFFF0EB,
      'accentColor': 0xFFE8430A,
      'description':
          'Juicy smash patty, cheddar, special Deli sauce, toasted brioche bun.',
    },
    {
      'id': '2',
      'name': 'Chicken Tikka Karahi',
      'restaurant': 'Desi Kitchen',
      'city': 'Islamabad',
      'price': 1200,
      'rating': 4.9,
      'totalRatings': 380,
      'category': 'Desi',
      'tag': 'Top Rated',
      'freeDelivery': true,
      'deliveryTime': '30-45',
      'bgColor': 0xFFE1F5EE,
      'accentColor': 0xFF0F6E56,
      'description':
          'Authentic chicken tikka karahi, desi spices, fresh naan included.',
    },
    {
      'id': '3',
      'name': 'Margherita Pizza',
      'restaurant': 'Pizza Hub',
      'city': 'Lahore',
      'price': 950,
      'rating': 4.6,
      'totalRatings': 180,
      'category': 'Pizza',
      'tag': 'New',
      'freeDelivery': false,
      'deliveryTime': '25-40',
      'bgColor': 0xFFEEEDFE,
      'accentColor': 0xFF534AB7,
      'description':
          'Fresh mozzarella, basil, San Marzano tomatoes on crispy base.',
    },
  ];

  List<Map<String, dynamic>> get _filteredPosts {
    return _posts.where((p) {
      final catOk =
          _selectedCategory == 'All' || p['category'] == _selectedCategory;
      final searchOk = _searchQuery.isEmpty ||
          p['name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          p['restaurant']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      final tagOk = _selectedFilter == 'All' ||
          (_selectedFilter == 'Free Delivery' && p['freeDelivery'] == true) ||
          (_selectedFilter == 'Under Rs 500' && p['price'] <= 500) ||
          p['tag'] == _selectedFilter;
      final priceOk =
          p['price'] >= _priceRange.start && p['price'] <= _priceRange.end;
      return catOk && searchOk && tagOk && priceOk;
    }).toList();
  }

  // Build method
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final locProv = context.watch<LocationProvider>(); // Watch location updates
    final filtered = _filteredPosts;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgLight,
      drawer: _buildDrawer(auth),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(auth, locProv), // Provider pass kiya gaya
            _buildSearchBar(),
            _buildCategoryRow(),
            _buildFilterRow(),
            Expanded(
              child: filtered.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => _buildPostCard(filtered[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Updated TOP BAR
  Widget _buildTopBar(AuthProvider auth, LocationProvider locProv) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: AppColors.bgLight,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.grey200),
              ),
              child: const Icon(Icons.menu_rounded,
                  color: AppColors.black, size: 22),
            ),
          ),
          const SizedBox(width: 10),

          // Location Pill - Tap karne par picker khulega
          Expanded(
            child: GestureDetector(
              onTap: () => context.push(AppRoutes.locationPicker),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: locProv.locationSelected
                        ? AppColors.primary.withValues(alpha: 0.35)
                        : AppColors.grey200,
                    width: locProv.locationSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: locProv.isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 1.8, color: AppColors.primary))
                          : Icon(
                              locProv.locationSelected
                                  ? Icons.location_on_rounded
                                  : Icons.location_searching_rounded,
                              color: locProv.locationSelected
                                  ? AppColors.primary
                                  : AppColors.grey400,
                              size: 16,
                            ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                              locProv.locationSelected
                                  ? 'Deliver to'
                                  : 'Location set karo',
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.grey400,
                                  fontWeight: FontWeight.w500)),
                          Text(
                            locProv.isLoading
                                ? 'Dhoond rahe hain...'
                                : locProv.currentAddress,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: locProv.locationSelected
                                    ? AppColors.black
                                    : AppColors.grey600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        color: locProv.locationSelected
                            ? AppColors.primary
                            : AppColors.grey400,
                        size: 18),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Cart Icon
          _buildCartIcon(auth),
        ],
      ),
    );
  }

  // Baki widgets (Search, Categories, etc.) tumhare original code jaise hi hain
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.grey200)),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.search, color: AppColors.grey400, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: const InputDecoration(
                          hintText: 'Search...',
                          border: InputBorder.none,
                          isDense: true),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _showFilterSheet,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(13)),
              child:
                  const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = _categories[i];
          final sel = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: sel ? AppColors.primary : AppColors.grey200),
              ),
              child: Text(cat,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: sel ? Colors.white : AppColors.grey600)),
            ),
          );
        },
      ),
    );
  }

  // Cart Icon Widget
  Widget _buildCartIcon(AuthProvider auth) {
    bool active = auth.status == AuthStatus.customerAuthenticated;
    return Stack(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: active ? AppColors.primaryLight : AppColors.grey100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: active
                    ? AppColors.primary.withValues(alpha: 0.3)
                    : AppColors.grey200),
          ),
          child: Icon(
              active
                  ? Icons.shopping_cart_rounded
                  : Icons.shopping_cart_outlined,
              color: active ? AppColors.primary : AppColors.grey400,
              size: 20),
        ),
        if (active)
          Positioned(
              top: 0,
              right: 0,
              child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle),
                  child: const Center(
                      child: Text('0',
                          style: TextStyle(
                              fontSize: 8,
                              color: Colors.white,
                              fontWeight: FontWeight.w700))))),
      ],
    );
  }

  // ... Baki methods (_buildFilterRow, _buildPostCard, _buildDrawer, etc.) wahi rahenge jo tumne diye hain ...
  Widget _buildFilterRow() {
    return const SizedBox();
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    return const SizedBox();
  }

  Widget _buildDrawer(AuthProvider auth) {
    return const Drawer();
  }

  Widget _buildEmpty() {
    return const Center(child: Text("Empty"));
  }

  void _showFilterSheet() {}
}
