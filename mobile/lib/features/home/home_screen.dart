import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/api_service.dart';
import '../../core/auth_provider.dart';
import '../../core/cart_provider.dart';
import '../../core/outlet_provider.dart';
import '../../core/constants.dart';
import 'widgets/product_card.dart';
import 'widgets/outlet_picker_modal.dart';
import '../detail/detail_screen.dart';
import '../cart/cart_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  List<dynamic> _categories = [];
  List<dynamic> _products = [];
  String _selectedCategory = 'Favorit Semua Orang';
  String? _selectedCategoryId;
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    try {
      final cats = await _apiService.getCategories();
      if (mounted) {
        setState(() {
          _categories = cats.map((c) {
            if (c['name'] == 'All Coffee' || c['id'] == 1) {
              return {'id': c['id'], 'name': 'Favorit Semua Orang'};
            }
            return c;
          }).toList();

          if (_categories.isEmpty) {
            _categories = [
              {'id': 1, 'name': 'Favorit Semua Orang'},
              {'id': 2, 'name': 'Machiato'},
              {'id': 3, 'name': 'Latte'},
              {'id': 4, 'name': 'Americano'},
              {'id': 5, 'name': 'Non-Coffee'},
              {'id': 6, 'name': 'Pastry & Bakery'}
            ];
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    }
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final prods = await _apiService.getProducts(
        categoryId: _selectedCategoryId,
        search: _searchController.text,
      );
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

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _fetchProducts();
    });
  }

  void _onCategorySelected(dynamic category) {
    setState(() {
      _selectedCategory = category['name'];
      _selectedCategoryId = category['id'].toString();
    });
    _fetchProducts();
  }

  final List<Map<String, dynamic>> _specialBundles = [
    {
      'id': 201,
      'name': 'Paket Kemerdekaan 1: Coffee & Croissant',
      'tag': 'Promo Kemerdekaan 🇮🇩',
      'tagColor': const Color(0xFFD32F2F),
      'price': 29000,
      'originalPrice': 38000,
      'image': 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=600&auto=format&fit=crop',
      'description': '1 Cangkir Kopi Espresso Pilihan + 1 French Butter Croissant Renyah',
      'category': 'Bundling'
    },
    {
      'id': 202,
      'name': 'Paket Kemerdekaan 2: Caramel Latte + Donut',
      'tag': 'Hemat 25% 🏷️',
      'tagColor': const Color(0xFFE65100),
      'price': 32000,
      'originalPrice': 43000,
      'image': 'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?q=80&w=600&auto=format&fit=crop',
      'description': '1 Iced Caramel Macchiato + 1 Classic Cheese Donut Empuk',
      'category': 'Bundling'
    },
    {
      'id': 203,
      'name': 'Combo Pastry: 2 Americano + Danish',
      'tag': 'Best Seller 🔥',
      'tagColor': const Color(0xFFC67C4E),
      'price': 45000,
      'originalPrice': 60000,
      'image': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=600&auto=format&fit=crop',
      'description': '2 Iced Americano Segar + 1 Almond Cinnamon Danish',
      'category': 'Bundling'
    },
  ];

  Widget _buildBundlingCard(Map<String, dynamic> item, NumberFormat currencyFormatter) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFEAC7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              item['image'] as String,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 64, height: 64, color: AppColors.primaryLight),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: item['tagColor'] as Color? ?? AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item['tag'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textMain),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      currencyFormatter.format(item['price']),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.primaryDark),
                    ),
                    const SizedBox(width: 6),
                    if (item['originalPrice'] != null)
                      Text(
                        currencyFormatter.format(item['originalPrice']),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(product: item)),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('+ Tambah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final outletProvider = Provider.of<OutletProvider>(context);
    final currentOutlet = outletProvider.selectedOutlet;
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Modern Hero Header Section
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.darkHeaderStart, AppColors.darkHeaderEnd],
                      ),
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 16,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => const OutletPickerModal(),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Lokasi Kedai Kopi',
                                    style: TextStyle(color: Color(0xFFA29E9A), fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.2),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Text(
                                        currentOutlet?['name'] ?? 'Outlet Bendungan Hilir',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: -0.2),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary, size: 18)
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  children: [
                                    const Icon(Icons.stars_rounded, color: AppColors.star, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      auth.isLoggedIn ? '${auth.userPoints} Poin' : 'Masuk',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: -0.1),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Interactive Modern Search Bar
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF26211E),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFF3B332E)),
                                ),
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: _onSearchChanged,
                                  style: const TextStyle(color: Colors.white, fontSize: 14),
                                  decoration: InputDecoration(
                                    hintText: 'Cari kopi favorit Anda...',
                                    hintStyle: const TextStyle(color: Color(0xFF8A8480), fontSize: 13.5),
                                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                                    suffixIcon: _searchController.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.clear_rounded, color: Colors.grey, size: 18),
                                            onPressed: () {
                                              _searchController.clear();
                                              _fetchProducts();
                                            },
                                          )
                                        : null,
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                            )
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Modern Promo Banner
                        Container(
                          width: double.infinity,
                          height: 128,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            image: const DecorationImage(
                              image: NetworkImage('https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&q=80'),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Colors.black.withOpacity(0.85),
                                  Colors.black.withOpacity(0.2),
                                ],
                              ),
                            ),
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.badgeRed,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Promo Spesial',
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Beli 1 Gratis 1\nKopi Pilihan Hari Ini',
                                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, height: 1.2, letterSpacing: -0.3),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 🔥 Paket Bundling & Promo Spesial Section
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Text('🔥 ', style: TextStyle(fontSize: 16)),
                            Text(
                              'Paket Bundling & Promo Spesial',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textMain, letterSpacing: -0.3),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Nikmati promo kemerdekaan & paket bundling hemat kopi + camilan favorit',
                          style: TextStyle(fontSize: 12, color: AppColors.textGrey, letterSpacing: -0.1),
                        ),
                        const SizedBox(height: 14),
                        ..._specialBundles.map((item) => _buildBundlingCard(item, currencyFormatter)),
                      ],
                    ),
                  ),

                  // Horizontal Categories Selector Bar
                  Container(
                    height: 46,
                    margin: const EdgeInsets.only(top: 24, bottom: 16),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSelected = cat['name'] == _selectedCategory;
                        return GestureDetector(
                          onTap: () => _onCategorySelected(cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : const Color(0xFFECE7E2),
                                width: 1,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary.withOpacity(0.22),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      )
                                    ]
                                  : [],
                            ),
                            child: Center(
                              child: Text(
                                cat['name'],
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppColors.textMain,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  fontSize: 12.5,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Product Grid List with KOPI & PASTRY Sections
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<String>('grid-$_selectedCategory-$_isLoading'),
                      child: _isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(40),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : _products.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.all(40),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.search_off, size: 48, color: AppColors.textGrey),
                                        SizedBox(height: 12),
                                        Text('Produk tidak ditemukan', style: TextStyle(color: AppColors.textGrey)),
                                      ],
                                    ),
                                  ),
                                )
                              : Builder(
                                  builder: (context) {
                                    final isAllSelected = _selectedCategory == 'Favorit Semua Orang' || _selectedCategoryId == '1' || _selectedCategoryId == null;
                                    final coffeeProducts = _products.where((p) {
                                      final catId = p['categoryId']?.toString();
                                      return catId != '6' && p['type'] != 'Fresh Baked';
                                    }).toList();

                                    final pastryProducts = _products.where((p) {
                                      final catId = p['categoryId']?.toString();
                                      return catId == '6' || p['type'] == 'Fresh Baked';
                                    }).toList();

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      child: LayoutBuilder(
                                        builder: (context, constraints) {
                                          int crossAxisCount = constraints.maxWidth > 900
                                              ? 4
                                              : constraints.maxWidth > 580
                                                  ? 3
                                                  : 2;
                                          double childAspectRatio = constraints.maxWidth > 900
                                              ? 0.88
                                              : constraints.maxWidth > 580
                                                  ? 0.82
                                                  : 0.78;

                                          if (isAllSelected) {
                                            return Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                // Section 1: KOPI
                                                if (coffeeProducts.isNotEmpty) ...[
                                                  Row(
                                                    children: const [
                                                      Icon(Icons.local_cafe_rounded, color: AppColors.primary, size: 18),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'Kopi Pilihan Barista',
                                                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: AppColors.textMain, letterSpacing: -0.3),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  const Text(
                                                    'Aneka racikan kopi kaya rasa dengan biji kopi pilihan kualitas terbaik.',
                                                    style: TextStyle(fontSize: 11.5, color: AppColors.textGrey, letterSpacing: -0.1),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  GridView.builder(
                                                    shrinkWrap: true,
                                                    physics: const NeverScrollableScrollPhysics(),
                                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount: crossAxisCount,
                                                      childAspectRatio: childAspectRatio,
                                                      mainAxisSpacing: 14,
                                                      crossAxisSpacing: 14,
                                                    ),
                                                    itemCount: coffeeProducts.length,
                                                    itemBuilder: (context, index) {
                                                      return ProductCard(product: coffeeProducts[index]);
                                                    },
                                                  ),
                                                  const SizedBox(height: 24),
                                                ],

                                                // Section 2: PASTRY
                                                if (pastryProducts.isNotEmpty) ...[
                                                  Row(
                                                    children: const [
                                                      Icon(Icons.bakery_dining_rounded, color: AppColors.primary, size: 20),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'Pastry & Bakery Lezat',
                                                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: AppColors.textMain, letterSpacing: -0.3),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  const Text(
                                                    'Teman sempurna yang paling pas dinikmati bersama secangkir kopi favorit Anda.',
                                                    style: TextStyle(fontSize: 11.5, color: AppColors.textGrey, letterSpacing: -0.1),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  GridView.builder(
                                                    shrinkWrap: true,
                                                    physics: const NeverScrollableScrollPhysics(),
                                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount: crossAxisCount,
                                                      childAspectRatio: childAspectRatio,
                                                      mainAxisSpacing: 14,
                                                      crossAxisSpacing: 14,
                                                    ),
                                                    itemCount: pastryProducts.length,
                                                    itemBuilder: (context, index) {
                                                      return ProductCard(product: pastryProducts[index]);
                                                    },
                                                  ),
                                                ],
                                              ],
                                            );
                                          }

                                          // Specific Category Filter Grid
                                          return GridView.builder(
                                            shrinkWrap: true,
                                            physics: const NeverScrollableScrollPhysics(),
                                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: crossAxisCount,
                                              childAspectRatio: childAspectRatio,
                                              mainAxisSpacing: 14,
                                              crossAxisSpacing: 14,
                                            ),
                                            itemCount: _products.length,
                                            itemBuilder: (context, index) {
                                              return ProductCard(product: _products[index]);
                                            },
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_bag_outlined),
                if (cart.totalItemCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '${cart.totalItemCount}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
              ],
            ),
            label: 'Keranjang',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), label: 'Pesanan'),
          const BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersScreen()));
          } else if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
          }
        },
      ),
    );
  }
}
