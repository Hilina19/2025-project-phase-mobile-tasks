import 'package:flutter/material.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/view_all_products.dart';
// THIS IS THE CORRECTED IMPORT PATH
import 'widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  final ViewAllProductsUseCase viewAllProductsUseCase;
  const SearchScreen({super.key, required this.viewAllProductsUseCase});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _allProducts = [];
  List<Product> _displayedProducts = [];

  @override
  void initState() {
    super.initState();
    // Load all products once when the screen is first opened
    widget.viewAllProductsUseCase.call().then((products) {
      setState(() {
        _allProducts = products;
        _displayedProducts = products; // Initially, display all products
      });
    });

    // Add a listener to the search controller to filter as the user types
    _searchController.addListener(_filterProducts);
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      // If the query is empty, show all products. Otherwise, filter by name.
      _displayedProducts = _allProducts.where((product) {
        return product.name.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterProducts);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Match the design's background
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildSearchBar(),
              const SizedBox(height: 24),
              // Display search results
              Expanded(
                child: _displayedProducts.isEmpty
                    ? const Center(child: Text('No products found.'))
                    : ListView.builder(
                        itemCount: _displayedProducts.length,
                        itemBuilder: (ctx, i) =>
                            ProductCard(product: _displayedProducts[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header widget
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black),
          ),
        ),
        const SizedBox(width: 16),
        const Text('Search Product',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black)),
      ],
    );
  }

  // Search bar widget
  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search for products...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Filter button
        GestureDetector(
          onTap: () {
            // In a real app, this would open a filter dialog or screen
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Filter functionality coming soon!')),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: const Color(0xFF4A55A7), // Indigo color
                borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.filter_list, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
