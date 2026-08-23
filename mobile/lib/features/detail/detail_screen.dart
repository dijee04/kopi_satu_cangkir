import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/api_service.dart';
import '../../core/cart_provider.dart';
import '../../core/constants.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final int? editCartIndex;
  final CartItem? initialCartItem;

  const DetailScreen({
    super.key,
    required this.product,
    this.editCartIndex,
    this.initialCartItem,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _aiRecommendations = [];
  bool _isLoadingRecommendations = true;

  late String _selectedSize;
  late String _selectedSugar;
  late String _selectedIce;

  final List<String> _sizes = ['S', 'M', 'L'];
  final List<String> _sugarLevels = ['0%', '50%', '100%', '120%'];
  final List<String> _iceLevels = ['No Ice', 'Less Ice', 'Normal Ice', 'Extra Ice'];

  final Map<String, bool> _addOns = {
    'Extra Espresso': false,
    'Oat Milk': false,
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialCartItem != null) {
      _selectedSize = widget.initialCartItem!.size;
      _selectedSugar = widget.initialCartItem!.sugarLevel;
      _selectedIce = widget.initialCartItem!.iceLevel;
      for (var addon in widget.initialCartItem!.addOns) {
        if (_addOns.containsKey(addon)) {
          _addOns[addon] = true;
        }
      }
    } else {
      _selectedSize = 'M';
      _selectedSugar = '100%';
      _selectedIce = 'Normal Ice';
    }
    _fetchAIRecommendations();
  }

  Future<void> _fetchAIRecommendations() async {
    try {
      final recs = await _apiService.getRecommendations(widget.product['id'] ?? 1);
      if (mounted) {
        setState(() {
          _aiRecommendations = recs;
          _isLoadingRecommendations = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingRecommendations = false);
    }
  }

  int get _calculatedPrice {
    int base = (widget.product['price'] as num).toInt();
    int sizePrice = 0;
    if (_selectedSize == 'M') sizePrice = 3000;
    if (_selectedSize == 'L') sizePrice = 6000;

    int addOnPrice = _addOns.values.where((selected) => selected).length * 5000;
    return base + sizePrice + addOnPrice;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kustomisasi Kopi', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {},
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 1.5,
                  child: Image.network(
                    widget.product['image'] ?? '',
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.coffee, size: 64, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title & Rating
              Text(
                widget.product['name'] ?? '',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textMain),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.product['type'] ?? 'Coffee',
                    style: const TextStyle(color: AppColors.textGrey, fontSize: 14),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star, color: AppColors.star, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.product['rating'] ?? 4.8}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        ' (${widget.product['reviews'] ?? 100})',
                        style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 32),

              // Description
              const Text('Deskripsi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                widget.product['description'] ?? 'Kopi nikmat kualitas terbaik disajikan untuk menyegarkan hari Anda.',
                style: const TextStyle(color: AppColors.textGrey, height: 1.5),
              ),
              const SizedBox(height: 24),

              // Size Options
              const Text('Pilih Ukuran (Size)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: _sizes.map((size) {
                  final isSelected = size == _selectedSize;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedSize = size),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.secondary.withOpacity(0.4) : Colors.white,
                          border: Border.all(
                            color: isSelected ? AppColors.primary : Colors.grey[300]!,
                            width: isSelected ? 1.5 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          size,
                          style: TextStyle(
                            color: isSelected ? AppColors.primary : AppColors.textMain,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Sugar Level Options
              const Text('Tingkat Kemanisan (Sugar Level)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _sugarLevels.map((sugar) {
                    final isSelected = sugar == _selectedSugar;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedSugar = sugar),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          sugar,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textMain,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Ice Level Options
              const Text('Tingkat Es (Ice Level)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _iceLevels.map((ice) {
                    final isSelected = ice == _selectedIce;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIce = ice),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          ice,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textMain,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Add-ons
              const Text('Ekstra Tambahan (+Rp 5.000)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._addOns.keys.map((addon) {
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(addon, style: const TextStyle(fontWeight: FontWeight.w500)),
                  value: _addOns[addon],
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    setState(() {
                      _addOns[addon] = val ?? false;
                    });
                  },
                );
              }),
              const SizedBox(height: 24),

              // AI Barista Recommendation Section
              Row(
                children: const [
                  Icon(Icons.auto_awesome, color: Colors.amber, size: 20),
                  SizedBox(width: 8),
                  Text('Rekomendasi Barista AI (Pastry Pairing)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Pasangan pastry lezat yang paling cocok dinikmati bersama kopi ini',
                style: TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
              const SizedBox(height: 12),

              _isLoadingRecommendations
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      children: _aiRecommendations.map((pastry) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.05),
                            border: Border.all(color: Colors.amber.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  pastry['image'] ?? '',
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(width: 60, height: 60, color: Colors.grey[200]),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.amber,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '${pastry['matchScore'] ?? 95}% Match AI',
                                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      pastry['name'],
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    Text(
                                      currencyFormatter.format(pastry['price']),
                                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  final cart = Provider.of<CartProvider>(context, listen: false);
                                  cart.addToCart(CartItem(
                                    product: {
                                      'id': pastry['id'],
                                      'name': pastry['name'],
                                      'price': pastry['price'],
                                      'image': pastry['image'],
                                    },
                                    size: 'M',
                                    addOns: [],
                                  ));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('${pastry['name']} berhasil ditambahkan ke keranjang!')),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('+ Tambah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            )
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Harga', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
                  Text(
                    currencyFormatter.format(_calculatedPrice),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final selectedAddons = _addOns.entries
                        .where((e) => e.value)
                        .map((e) => e.key)
                        .toList();

                    final cart = Provider.of<CartProvider>(context, listen: false);
                    final newItem = CartItem(
                      product: widget.product,
                      size: _selectedSize,
                      sugarLevel: _selectedSugar,
                      iceLevel: _selectedIce,
                      addOns: selectedAddons,
                      quantity: widget.initialCartItem?.quantity ?? 1,
                    );

                    if (widget.editCartIndex != null) {
                      cart.updateCartItem(widget.editCartIndex!, newItem);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Kustomisasi ${widget.product['name']} berhasil diperbarui!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else {
                      cart.addToCart(newItem);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${widget.product['name']} (Sugar: $_selectedSugar, Ice: $_selectedIce) ditambahkan ke keranjang!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    widget.editCartIndex != null ? 'Simpan Perubahan' : 'Tambah ke Keranjang',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
