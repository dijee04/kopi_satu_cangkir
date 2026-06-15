import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../../core/constants.dart';
import 'widgets/product_card.dart';
import '../cart/cart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _categories = [];
  List<dynamic> _products = [];
  String _selectedCategory = 'All Coffee'; // Default
  String? _selectedCategoryId; // ID for API
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final cats = await _apiService.getCategories();
      if (mounted) {
          setState(() {
            _categories = cats;
            // Set default if exists, or manually mock
            if (_categories.isEmpty) {
                // Fallback if DB empty or fetch failed
                _categories = [{'id': 1, 'name': 'All Coffee'}, {'id': 2, 'name': 'Machiato'}, {'id': 3, 'name': 'Latte'}]; 
            }
          });
      }
      _fetchProducts();
    } catch (e) {
      print(e);
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchProducts() async {
     setState(() => _isLoading = true);
    try {
      // Logic: if 'All Coffee' or id=1, maybe fetch all?
      // For now, let's just pass categoryId if it's not the "All" one
      final prods = await _apiService.getProducts(categoryId: _selectedCategoryId); // Pass null for all
      if (mounted) {
        setState(() {
          _products = prods;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onCategorySelected(dynamic category) {
    setState(() {
      _selectedCategory = category['name'];
      _selectedCategoryId = category['name'] == 'All Coffee' ? '1' : category['id'].toString(); // Simplified logic
      // In a real app we'd likely just use ID. The UI has 'All Coffee' as a tab.
    });
    _fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            // Header Section with Gradient/Dark background
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF131313), Color(0xFF313131)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Location', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          Row(
                            children: const [
                              Text('Jakarta, Indonesia', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 16)
                            ],
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(Icons.notifications, color: Colors.white, size: 20),
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Search Bar
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF313131),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.search, color: Colors.white, size: 20),
                              SizedBox(width: 12),
                              Text('Search coffee', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.tune, color: Colors.white),
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Promo Banner
                  Container(
                    width: double.infinity,
                    height: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      image: const DecorationImage(
                        image: NetworkImage('https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&q=80'), // Placeholder
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(colors: [Colors.black.withOpacity(0.6), Colors.transparent])),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
                            child: const Text('Promo', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 8),
                          const Text('Buy one get\none FREE', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 1.1)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Categories
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat['name'] == _selectedCategory;
                  return GestureDetector(
                    onTap: () => _onCategorySelected(cat),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        cat['name'],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Product Grid
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                      padding: const EdgeInsets.all(24),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.7,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                      ),
                      itemCount: _products.length,
                      itemBuilder: (context, index) {
                        return ProductCard(product: _products[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home, color: AppColors.primary), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favorite'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: 'Notif'),
        ],
        onTap: (index) {
          if (index == 2) {
             Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
          }
        },
      ),
    );
  }
}
