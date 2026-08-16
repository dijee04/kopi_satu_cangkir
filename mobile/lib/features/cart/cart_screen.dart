import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/api_service.dart';
import '../../core/auth_provider.dart';
import '../../core/cart_provider.dart';
import '../../core/constants.dart';
import '../orders/order_tracking_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isDineIn = true;
  String _paymentMethod = 'QRIS';
  bool _isProcessing = false;

  final List<String> _paymentOptions = ['QRIS', 'Tunai / Cash', 'E-Wallet (GoPay/OVO)', 'Transfer Bank'];

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    int total = cart.total;
    int deliveryFee = _isDineIn ? 0 : 10000;
    int grandTotal = total + deliveryFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.textGrey),
                  SizedBox(height: 16),
                  Text('Keranjang belanja Anda masih kosong', style: TextStyle(color: AppColors.textGrey, fontSize: 16)),
                ],
              ),
            )
          : Column(
              children: [
                // Dine In / Take Away Toggle
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
                            child: Text(
                              'Dine In',
                              style: TextStyle(color: _isDineIn ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                            ),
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
                            child: Text(
                              'Take Away',
                              style: TextStyle(color: !_isDineIn ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Outlet Location & User Status
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Outlet Satu Cangkir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          SizedBox(height: 2),
                          Text('Jl. Bendungan Hilir No. 10, Jakarta Pusat', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
                        ],
                      ),
                      if (auth.isLoggedIn)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.stars, color: Colors.amber, size: 14),
                              const SizedBox(width: 4),
                              Text('+${(grandTotal / 10000).floor()} Poin', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.brown)),
                            ],
                          ),
                        )
                    ],
                  ),
                ),
                const Divider(height: 24, indent: 24, endIndent: 24),

                // Items List
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      final addOnsText = item.addOns.isNotEmpty ? ', ${item.addOns.join(', ')}' : '';
                      final customText = 'Size: ${item.size} • Sugar: ${item.sugarLevel} • Ice: ${item.iceLevel}$addOnsText';

                      return Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              item.product['image'] ?? '',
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
                                Text(
                                  item.product['name'],
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  customText,
                                  style: const TextStyle(color: AppColors.textGrey, fontSize: 11),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  currencyFormatter.format(item.totalPrice),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: AppColors.primary, size: 22),
                                onPressed: () => cart.decrementQty(index),
                              ),
                              Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 22),
                                onPressed: () => cart.incrementQty(index),
                              ),
                            ],
                          )
                        ],
                      );
                    },
                  ),
                ),

                // Payment Options & Summary Container
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      )
                    ],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Payment Method Selector
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          DropdownButton<String>(
                            value: _paymentMethod,
                            underline: const SizedBox(),
                            icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
                            items: _paymentOptions.map((opt) {
                              return DropdownMenuItem(
                                value: opt,
                                child: Text(opt, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _paymentMethod = val);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal Harga', style: TextStyle(fontSize: 14, color: AppColors.textGrey)),
                          Text(currencyFormatter.format(total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_isDineIn ? 'Biaya Layanan (Gratis)' : 'Biaya Pengiriman', style: const TextStyle(fontSize: 14, color: AppColors.textGrey)),
                          Text(currencyFormatter.format(deliveryFee), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(
                            currencyFormatter.format(grandTotal),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isProcessing
                              ? null
                              : () async {
                                  setState(() => _isProcessing = true);

                                  final api = ApiService();
                                  List<Map<String, dynamic>> orderItems = cart.items
                                      .map((e) => {
                                            'productId': e.product['id'],
                                            'name': e.product['name'],
                                            'size': e.size,
                                            'sugarLevel': e.sugarLevel,
                                            'iceLevel': e.iceLevel,
                                            'addOns': e.addOns,
                                            'qty': e.quantity,
                                            'price': e.totalPrice
                                          })
                                      .toList();

                                  final cartProvider = Provider.of<CartProvider>(context, listen: false);
                                  final authProvider = Provider.of<AuthProvider>(context, listen: false);
                                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                                  final nav = Navigator.of(context);

                                  final result = await api.placeOrder(
                                    userId: authProvider.user?['id'],
                                    items: orderItems,
                                    total: grandTotal,
                                    orderType: _isDineIn ? 'Dine In' : 'Take Away',
                                    paymentMethod: _paymentMethod,
                                  );

                                  if (mounted) setState(() => _isProcessing = false);

                                  if (result['success'] == true) {
                                    final int orderId = result['orderId'] ?? 0;
                                    cartProvider.clearCart();
                                    authProvider.refreshProfile();

                                    if (mounted) {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title: const Text('Pesanan Berhasil!'),
                                          content: Text(
                                            authProvider.isLoggedIn
                                                ? 'Pesanan #${orderId} diterima! Anda mendapatkan +${(grandTotal / 10000).floor()} Poin Cangkir.'
                                                : 'Pesanan #${orderId} telah diterima dan sedang diproses.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                nav.pop();
                                                if (orderId > 0) {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) => OrderTrackingScreen(orderId: orderId),
                                                    ),
                                                  );
                                                }
                                              },
                                              child: const Text('Lacak Pesanan Live'),
                                            )
                                          ],
                                        ),
                                      );
                                    }
                                  } else {
                                    scaffoldMessenger.showSnackBar(
                                      SnackBar(content: Text(result['message'] ?? 'Gagal membuat pesanan, silakan coba lagi.')),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: _isProcessing
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Pesan Sekarang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
