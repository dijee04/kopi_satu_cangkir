import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/cart_provider.dart';
import '../../core/constants.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const DetailScreen({super.key, required this.product});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  String _selectedSize = 'M';
  final List<String> _sizes = ['S', 'M', 'L'];
  final Map<String, bool> _addOns = {
    'Extra Espresso': false,
    'Oat Milk': false,
    'Almond Milk': false,
  }; // Mock options

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    // Calculate total price based on selection
    int totalPrice = widget.product['price'];
    // Add logic for size price if needed
    // Add logic for add-ons
    int addOnPrice = _addOns.values.where((e) => e).length * 5000;
    totalPrice += addOnPrice;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border))
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                widget.product['image'] ?? 'https://via.placeholder.com/300',
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 24),
            // Title & Rating
            Text(widget.product['name'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, color: AppColors.star, size: 20),
                const SizedBox(width: 4),
                Text('${widget.product['rating']} (${widget.product['reviews']})', style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                const Icon(Icons.coffee, color: AppColors.primary),
                const SizedBox(width: 4),
                const Text('Bean'),
                const SizedBox(width: 16),
                const Icon(Icons.local_shipping, color: AppColors.primary),
                const SizedBox(width: 4),
                const Text('Milk'),
              ],
            ),
            const Divider(height: 32),
            // Description
            const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(widget.product['description'] ?? 'No description.', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            // Size
            const Text('Size', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _sizes.map((size) {
                final isSelected = size == _selectedSize;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedSize = size),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.secondary.withOpacity(0.3) : Colors.white,
                        border: Border.all(color: isSelected ? AppColors.primary : Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(size, style: TextStyle(
                        color: isSelected ? AppColors.primary : Colors.black,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                      )),
                    ),
                  ),
                );
              }).toList(),
            ),
             const SizedBox(height: 24),
             // Add Ons (Simple Checkbox list)
             const Text('Add-ons', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
             ..._addOns.keys.map((key) {
               return CheckboxListTile(
                 title: Text(key),
                 subtitle: const Text('+ Rp 5.000'),
                 value: _addOns[key],
                 onChanged: (val) {
                   setState(() {
                     _addOns[key] = val!;
                   });
                 },
                 activeColor: AppColors.primary,
                 contentPadding: EdgeInsets.zero,
                 controlAffinity: ListTileControlAffinity.leading,
               );
             }).toList(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Price', style: TextStyle(color: Colors.grey)),
                Text(currencyFormatter.format(totalPrice), style: const TextStyle(color: AppColors.primary, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final cartItem = CartItem(
                    product: widget.product,
                    size: _selectedSize,
                    addOns: _addOns.entries.where((e) => e.value).map((e) => e.key).toList(),
                    quantity: 1,
                  );
                  Provider.of<CartProvider>(context, listen: false).addToCart(cartItem);
                  Navigator.pop(context); // Go back home
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to Cart!')));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Add to Cart', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
