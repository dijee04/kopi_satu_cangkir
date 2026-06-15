import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/api_service.dart';
import '../../core/cart_provider.dart';
import '../../core/constants.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isDineIn = true;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    
    // Fee calculation logic
    int total = cart.total;
    int deliveryFee = _isDineIn ? 0 : 10000;
    int grandTotal = total + deliveryFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: cart.items.isEmpty 
        ? const Center(child: Text('You have no order')) 
        : Column(
          children: [
            // Toggle
            Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isDineIn = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isDineIn ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text('Dine In', style: TextStyle(color: _isDineIn ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isDineIn = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isDineIn ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text('Take Away', style: TextStyle(color: !_isDineIn ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Address (Mock)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Outlet Satu Cangkir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 4),
                  Text('Jl. Cornelia Street', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Bendungan Hilir No. 010, Jakarta Pusat', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            const Divider(height: 32, indent: 24, endIndent: 24),

            // Items List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: cart.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(item.product['image'] ?? '', width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(width: 60, height: 60, color: Colors.grey)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.product['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('Size: ${item.size}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                            onPressed: () => cart.decrementQty(index),
                          ),
                          Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: Colors.grey),
                            onPressed: () => cart.incrementQty(index),
                          ),
                        ],
                      )
                    ],
                  );
                },
              ),
            ),

            // Payment Summary
            Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Price', style: TextStyle(fontSize: 16)),
                      Text(currencyFormatter.format(total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                   const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_isDineIn ? 'No Service Fee' : 'Delivery Fee', style: const TextStyle(fontSize: 16)),
                      Text(currencyFormatter.format(deliveryFee), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Payment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(currencyFormatter.format(grandTotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : () async {
                        setState(() => _isProcessing = true);
                        
                        final api = ApiService();
                        // Flatten items for backend
                        List<Map<String, dynamic>> orderItems = cart.items.map((e) => {
                           'productId': e.product['id'],
                           'name': e.product['name'],
                           'qty': e.quantity,
                           'price': e.totalPrice
                        }).toList();

                        final success = await api.placeOrder(orderItems, grandTotal);
                        
                        setState(() => _isProcessing = false);

                        if (success) {
                           if (mounted) {
                             Provider.of<CartProvider>(context, listen: false).clearCart();
                             showDialog(context: context, builder: (_) => AlertDialog(
                               title: const Text('Success'),
                               content: const Text('Order placed successfully!'),
                               actions: [
                                 TextButton(onPressed: () {
                                   Navigator.pop(context);
                                   Navigator.pop(context); // Back to home
                                 }, child: const Text('OK'))
                               ]
                             ));
                           }
                        } else {
                           if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to place order.')));
                           }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _isProcessing 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : const Text('Order Now', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
    );
  }
}
