import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/address_provider.dart';
import '../../core/api_service.dart';
import '../../core/auth_provider.dart';
import '../../core/cart_provider.dart';
import '../../core/outlet_provider.dart';
import '../../core/constants.dart';
import '../address/address_management_screen.dart';
import '../detail/detail_screen.dart';
import '../home/widgets/outlet_picker_modal.dart';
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

  final List<Map<String, dynamic>> _paymentOptions = [
    {'name': 'QRIS', 'icon': Icons.qr_code_scanner_rounded, 'desc': 'Scan QR BCA, Mandiri, GoPay, OVO, ShopeePay'},
    {'name': 'E-Wallet (GoPay/OVO)', 'icon': Icons.account_balance_wallet_rounded, 'desc': 'Pembayaran langsung aplikasi e-wallet'},
    {'name': 'Tunai / Cash', 'icon': Icons.payments_rounded, 'desc': 'Bayar langsung di kasir konter'},
    {'name': 'Transfer Bank', 'icon': Icons.account_balance_rounded, 'desc': 'Transfer Virtual Account (VA)'},
  ];

  void _showPaymentMethodPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Pilih Metode Pembayaran',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.textMain),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._paymentOptions.map((opt) {
                    final isSelected = opt['name'] == _paymentMethod;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryLight : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : const Color(0xFFECE7E2),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.grey[100],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(opt['icon'] as IconData, color: isSelected ? Colors.white : AppColors.primary, size: 20),
                        ),
                        title: Text(
                          opt['name'] as String,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            fontSize: 14,
                            color: isSelected ? AppColors.primaryDark : AppColors.textMain,
                          ),
                        ),
                        subtitle: Text(
                          opt['desc'] as String,
                          style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 22)
                            : const Icon(Icons.radio_button_unchecked_rounded, color: Colors.grey, size: 22),
                        onTap: () {
                          setState(() => _paymentMethod = opt['name'] as String);
                          Navigator.pop(ctx);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final outletProvider = Provider.of<OutletProvider>(context);
    final currentOutlet = outletProvider.selectedOutlet;
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    int total = cart.total;
    int deliveryFee = _isDineIn ? 0 : 10000;
    int grandTotal = total + deliveryFee;

    return Scaffold(
      backgroundColor: AppColors.background,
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
                // Dine In / Take Away Segmented Control
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFECE8),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isDineIn = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: _isDineIn ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: _isDineIn
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary.withOpacity(0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : [],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Dine In (Makan di Tempat)',
                              style: TextStyle(
                                color: _isDineIn ? Colors.white : AppColors.textMain,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isDineIn = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: !_isDineIn ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: !_isDineIn
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary.withOpacity(0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : [],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Take Away (Bawa Pulang)',
                              style: TextStyle(
                                color: !_isDineIn ? Colors.white : AppColors.textMain,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Interactive Outlet Selector Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF0EBE6)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text('Lokasi Penyiapan', style: TextStyle(color: AppColors.textGrey, fontSize: 11)),
                                if (auth.isLoggedIn) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '+${(grandTotal / 10000).floor()} Poin',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.brown),
                                    ),
                                  )
                                ]
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currentOutlet?['name'] ?? 'Outlet Bendungan Hilir',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textMain),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const OutletPickerModal(),
                          );
                        },
                        icon: const Icon(Icons.swap_horiz_rounded, size: 16, color: AppColors.primary),
                        label: const Text('Ganti', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ),

                // Delivery Address Card (Shown when Take Away / Delivery is active)
                if (!_isDineIn) ...[
                  Consumer<AddressProvider>(
                    builder: (context, addrProvider, _) {
                      final selectedAddr = addrProvider.selectedAddress;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text('Alamat Pengiriman', style: TextStyle(color: AppColors.textGrey, fontSize: 11)),
                                      if (selectedAddr != null) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            selectedAddr.label,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 9, color: Colors.white),
                                          ),
                                        )
                                      ]
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    selectedAddr != null
                                        ? '${selectedAddr.recipientName} (${selectedAddr.phone})\n${selectedAddr.fullAddress}, ${selectedAddr.cityDistrict}'
                                        : 'Belum ada alamat dipilih. Klik atur alamat.',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textMain, height: 1.3),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AddressManagementScreen(isSelectionMode: true),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.edit_location_alt_rounded, size: 16, color: AppColors.primary),
                              label: const Text('Atur', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 10),

                // Items List
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      final addOnsText = item.addOns.isNotEmpty ? ', ${item.addOns.join(', ')}' : '';
                      final customText = 'Size: ${item.size} • Sugar: ${item.sugarLevel} • Ice: ${item.iceLevel}$addOnsText';

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF0EBE6)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.network(
                                item.product['image'] ?? '',
                                width: 68,
                                height: 68,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(width: 68, height: 68, color: AppColors.primaryLight),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.product['name'] ?? '',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textMain),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      // Action Buttons: Edit & Delete
                                      Row(
                                        children: [
                                          // CTA Edit Button
                                          GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => DetailScreen(
                                                    product: item.product,
                                                    editCartIndex: index,
                                                    initialCartItem: item,
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryLight,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(Icons.edit_note_rounded, color: AppColors.primary, size: 18),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          // CTA Delete Button
                                          GestureDetector(
                                            onTap: () {
                                              cart.removeFromCart(index);
                                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('${item.product['name']} telah dihapus dari keranjang'),
                                                  duration: const Duration(seconds: 2),
                                                  behavior: SnackBarBehavior.floating,
                                                ),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                color: Colors.red[50],
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    customText,
                                    style: const TextStyle(color: AppColors.textGrey, fontSize: 11, height: 1.3),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        currencyFormatter.format(item.totalPrice),
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.primaryDark),
                                      ),
                                      // Quantity selector
                                      Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF7F6F4),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            InkWell(
                                              onTap: () => cart.decrementQty(index),
                                              borderRadius: BorderRadius.circular(10),
                                              child: const Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Icon(Icons.remove_rounded, color: AppColors.primary, size: 18),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                              child: Text(
                                                '${item.quantity}',
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () => cart.incrementQty(index),
                                              borderRadius: BorderRadius.circular(10),
                                              child: const Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Icon(Icons.add_rounded, color: AppColors.primary, size: 18),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Payment Options & Summary Container Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, -6),
                      )
                    ],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Modern Payment Method Tile (Triggers Pop-up)
                      GestureDetector(
                        onTap: () => _showPaymentMethodPicker(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F8F6),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFEFECE8)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary, size: 20),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Metode Pembayaran', style: TextStyle(fontSize: 10, color: AppColors.textGrey, fontWeight: FontWeight.w500)),
                                      const SizedBox(height: 2),
                                      Text(_paymentMethod, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textMain)),
                                    ],
                                  ),
                                ],
                              ),
                              Row(
                                children: const [
                                  Text('Ganti', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                                  SizedBox(width: 4),
                                  Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 20),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Order Price Details Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF9F8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Subtotal Harga Produk', style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
                                Text(currencyFormatter.format(total), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_isDineIn ? 'Biaya Layanan (Gratis)' : 'Biaya Pengiriman', style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
                                Text(
                                  deliveryFee == 0 ? 'Rp 0 (Gratis)' : currencyFormatter.format(deliveryFee),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    color: deliveryFee == 0 ? Colors.green : AppColors.textMain,
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Divider(height: 1),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                Text(
                                  currencyFormatter.format(grandTotal),
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.primaryDark),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // CTA Checkout Button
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
                                    final String? snapRedirectUrl = result['snapRedirectUrl'];
                                    cartProvider.clearCart();
                                    authProvider.refreshProfile();

                                    // Open Midtrans Snap payment URL if available
                                    if (snapRedirectUrl != null && snapRedirectUrl.isNotEmpty) {
                                      try {
                                        final uri = Uri.parse(snapRedirectUrl);
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                                        }
                                      } catch (e) {
                                        debugPrint('Error launching Midtrans URL: $e');
                                      }
                                    }

                                    if (mounted) {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                          title: const Row(
                                            children: [
                                              Icon(Icons.payment_rounded, color: AppColors.primary),
                                              SizedBox(width: 8),
                                              Text('Pembayaran Midtrans', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                authProvider.isLoggedIn
                                                    ? 'Pesanan #${orderId} telah dibuat! Anda mendapatkan +${(grandTotal / 10000).floor()} Poin Cangkir.'
                                                    : 'Pesanan #${orderId} telah dibuat.',
                                                style: const TextStyle(fontSize: 14),
                                              ),
                                              const SizedBox(height: 10),
                                              const Text(
                                                'Silakan selesaikan pembayaran melalui portal Midtrans (QRIS / E-Wallet / Virtual Account).',
                                                style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                                              ),
                                            ],
                                          ),
                                          actions: [
                                            if (snapRedirectUrl != null && snapRedirectUrl.isNotEmpty)
                                              OutlinedButton.icon(
                                                onPressed: () async {
                                                  final uri = Uri.parse(snapRedirectUrl);
                                                  if (await canLaunchUrl(uri)) {
                                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                                  }
                                                },
                                                icon: const Icon(Icons.open_in_new_rounded, size: 16, color: AppColors.primary),
                                                label: const Text('Buka Midtrans', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                              ),
                                            ElevatedButton(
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
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.primary,
                                                foregroundColor: Colors.white,
                                              ),
                                              child: const Text('Lacak Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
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
                            elevation: 3,
                            shadowColor: AppColors.primary.withOpacity(0.4),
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
