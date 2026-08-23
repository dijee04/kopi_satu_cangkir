import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/address_provider.dart';
import '../../core/api_service.dart';
import '../../core/constants.dart';

class OrderTrackingScreen extends StatefulWidget {
  final int orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  Timer? _pollingTimer;
  late AnimationController _animationController;

  Map<String, dynamic>? _trackingData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _fetchStatus();
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) => _fetchStatus());
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _fetchStatus() async {
    try {
      final status = await _apiService.getOrderTrackingStatus(widget.orderId);
      if (mounted) {
        setState(() {
          _trackingData = status;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  num _parseNum(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val;
    return num.tryParse(val.toString()) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final orderType = _trackingData?['orderType'] ?? 'Dine In';
    final isDelivery = (_trackingData?['isDelivery'] == true) || (orderType == 'Take Away' || orderType == 'Pengiriman Online');
    final currentStep = _trackingData?['currentStep'] ?? 1;
    final progress = (_trackingData?['progress'] as num?)?.toDouble() ?? (currentStep / (isDelivery ? 5 : 3));

    final addressProvider = Provider.of<AddressProvider>(context);
    final selectedAddress = addressProvider.selectedAddress;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isDelivery ? 'Pelacakan Pengiriman #${widget.orderId}' : 'Pelacakan Pesanan #${widget.orderId}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. INTERACTIVE LIVE MAP & DRIVER HEADER CARD
                  if (isDelivery)
                    _buildDeliveryMapHeader(currentStep, progress)
                  else
                    _buildDineInHeader(currentStep),

                  const SizedBox(height: 24),

                  // 2. LIVE COURIER PROFILE CARD (For Delivery)
                  if (isDelivery) ...[
                    _buildCourierProfileCard(context),
                    const SizedBox(height: 24),
                  ],

                  // 3. DESTINATION ADDRESS CARD (For Delivery)
                  if (isDelivery) ...[
                    _buildDeliveryAddressCard(selectedAddress),
                    const SizedBox(height: 24),
                  ],

                  // 4. TIMELINE STEPPER
                  Text(
                    isDelivery ? 'Status Perjalanan Pengiriman' : 'Status Pemrosesan Barista',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain),
                  ),
                  const SizedBox(height: 16),

                  if (isDelivery) ...[
                    _buildTimelineTile(
                      stepNumber: 1,
                      title: 'Pesanan Diterima Barista',
                      desc: 'Barista telah mengonfirmasi dan mencetak rincian racikan kopi Anda.',
                      icon: Icons.receipt_long_rounded,
                      isActive: currentStep >= 1,
                      isCompleted: currentStep > 1,
                    ),
                    _buildTimelineTile(
                      stepNumber: 2,
                      title: 'Sedang Diseduh & Dikemas',
                      desc: 'Espresso diekstrak segar dan makanan dikemas dengan termal rapat.',
                      icon: Icons.coffee_rounded,
                      isActive: currentStep >= 2,
                      isCompleted: currentStep > 2,
                    ),
                    _buildTimelineTile(
                      stepNumber: 3,
                      title: 'Kurir Mengambil Pesanan',
                      desc: 'Kurir spesialis kopi tiba di outlet & melakukan pencocokan nomor order.',
                      icon: Icons.two_wheeler_rounded,
                      isActive: currentStep >= 3,
                      isCompleted: currentStep > 3,
                    ),
                    _buildTimelineTile(
                      stepNumber: 4,
                      title: 'Kurir Dalam Perjalanan',
                      desc: 'Kurir sedang meluncur ke alamat Anda membawa pesanan kopi hangat.',
                      icon: Icons.local_shipping_rounded,
                      isActive: currentStep >= 4,
                      isCompleted: currentStep > 4,
                    ),
                    _buildTimelineTile(
                      stepNumber: 5,
                      title: 'Pesanan Tiba & Diterima',
                      desc: 'Pesanan kopi telah sampai di tangan Anda. Selamat menikmati!',
                      icon: Icons.check_circle_rounded,
                      isActive: currentStep >= 5,
                      isCompleted: currentStep >= 5,
                      isLast: true,
                    ),
                  ] else ...[
                    _buildTimelineTile(
                      stepNumber: 1,
                      title: 'Pesanan Diterima',
                      desc: 'Sistem dan Barista telah menerima rincian pesanan Anda.',
                      icon: Icons.receipt_long_rounded,
                      isActive: currentStep >= 1,
                      isCompleted: currentStep > 1,
                    ),
                    _buildTimelineTile(
                      stepNumber: 2,
                      title: 'Sedang Diseduh Barista',
                      desc: 'Espresso diekstrak & racikan varian disiapkan secara higienis.',
                      icon: Icons.coffee_rounded,
                      isActive: currentStep >= 2,
                      isCompleted: currentStep > 2,
                    ),
                    _buildTimelineTile(
                      stepNumber: 3,
                      title: 'Siap Diambil di Konter',
                      desc: 'Kopi Anda siap dinikmati! Silakan tunjukkan nomor order ke konter.',
                      icon: Icons.check_circle_outline_rounded,
                      isActive: currentStep >= 3,
                      isCompleted: currentStep >= 3,
                      isLast: true,
                    ),
                  ],

                  const SizedBox(height: 24),

                  // 5. TRANSACTION DETAILS SUMMARY
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFEBE6E1)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Rincian Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Order #${widget.orderId}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tipe Pesanan', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                            Text(isDelivery ? 'Take Away (Pengiriman Online)' : 'Dine In (Makan di Tempat)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Metode Pembayaran', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                            Text(_trackingData?['paymentMethod'] ?? 'QRIS', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Lokasi Outlet', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                            Text(_trackingData?['outletName'] ?? 'Outlet Bendungan Hilir', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1, color: Color(0xFFF0EBE6)),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Pembayaran', style: TextStyle(color: AppColors.textMain, fontSize: 14, fontWeight: FontWeight.bold)),
                            Text(
                              currencyFormatter.format(_parseNum(_trackingData?['total'])),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.primaryDark),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // Live Map Simulation Card for Delivery
  Widget _buildDeliveryMapHeader(int currentStep, double progress) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header ETA bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ESTIMASI PESANAN TIBA', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    const SizedBox(height: 2),
                    Text(
                      currentStep >= 5 ? 'PESANAN TIBA!' : '${_trackingData?['estimatedMinutes'] ?? 15} Menit Lagi',
                      style: TextStyle(
                        color: currentStep >= 5 ? Colors.greenAccent : AppColors.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      ScaleTransition(
                        scale: Tween(begin: 0.8, end: 1.2).animate(_animationController),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.greenAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('LIVE MAP', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )
              ],
            ),
          ),

          // Map Simulation Visual Area
          Container(
            height: 130,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: Stack(
              children: [
                // Simulated Grid Lines / Map Background Pattern
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MapPatternPainter(),
                  ),
                ),

                // Outlet Pin (Left Start)
                const Positioned(
                  left: 20,
                  top: 45,
                  child: Column(
                    children: [
                      Icon(Icons.storefront_rounded, color: AppColors.primary, size: 26),
                      SizedBox(height: 2),
                      Text('Outlet', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                // Destination Pin (Right End)
                const Positioned(
                  right: 20,
                  top: 45,
                  child: Column(
                    children: [
                      Icon(Icons.location_on_rounded, color: Colors.redAccent, size: 26),
                      SizedBox(height: 2),
                      Text('Tujuan', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                // Moving Driver Avatar & Route Line
                Positioned(
                  left: 50,
                  right: 50,
                  top: 55,
                  child: Column(
                    children: [
                      // Progress Line
                      Stack(
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: progress.clamp(0.05, 1.0),
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [AppColors.primary, Colors.greenAccent]),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Animated Driver Icon along progress
                Positioned(
                  left: 40 + (progress * 180).clamp(0.0, 180.0),
                  top: 32,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            )
                          ],
                        ),
                        child: const Icon(Icons.two_wheeler_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Kurir', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Header Card for Dine In
  Widget _buildDineInHeader(int currentStep) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1E1E), Color(0xFF383838)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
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
                  const Text('ESTIMASI KONTIR SELESAI', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    _trackingData?['estimatedMinutes'] == 0 ? 'SIAP DIAMBIL!' : '${_trackingData?['estimatedMinutes'] ?? 10} Menit',
                    style: const TextStyle(color: AppColors.primary, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.coffee_maker_rounded, color: AppColors.primary, size: 32),
              )
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 8),
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _trackingData?['baristaName'] ?? 'Barista Budi & Team',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    Text(
                      _trackingData?['outletName'] ?? 'Outlet Bendungan Hilir',
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // Live Courier Profile Card
  Widget _buildCourierProfileCard(BuildContext context) {
    final courier = _trackingData?['courierInfo'] ?? {};

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEBE6E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(
                  courier['avatar'] ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=300&auto=format&fit=crop',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          courier['name'] ?? 'Budi Santoso',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textMain),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 12, color: Colors.amber),
                              const SizedBox(width: 2),
                              Text('${courier['rating'] ?? 4.9}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.brown)),
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${courier['vehicle'] ?? 'Honda Vario'} • ${courier['plateNumber'] ?? 'B 4891 SAK'}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Menghubungi ${courier['name'] ?? 'Kurir'} (${courier['phone'] ?? '081234567890'})...')),
                    );
                  },
                  icon: const Icon(Icons.phone_in_talk_rounded, size: 16, color: AppColors.primary),
                  label: const Text('Hubungi Kurir', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Membuka percakapan bantuan pesanan...')),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16, color: Colors.white),
                  label: const Text('Chat Live', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // Delivery Address Summary Card
  Widget _buildDeliveryAddressCard(AddressModel? selectedAddress) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEBE6E1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Alamat Tujuan Pengiriman', style: TextStyle(color: AppColors.textGrey, fontSize: 11, fontWeight: FontWeight.w600)),
                    if (selectedAddress != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          selectedAddress.label,
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      )
                    ]
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  selectedAddress != null
                      ? '${selectedAddress.recipientName} (${selectedAddress.phone})\n${selectedAddress.fullAddress}, ${selectedAddress.cityDistrict}'
                      : 'Jl. Sudirman No. 123, RT 02/RW 05, Jakarta Pusat, Tanah Abang 10210',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textMain, height: 1.35),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTimelineTile({
    required int stepNumber,
    required String title,
    required String desc,
    required IconData icon,
    required bool isActive,
    required bool isCompleted,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : Colors.grey[300],
                shape: BoxShape.circle,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: Icon(icon, color: isActive ? Colors.white : Colors.grey[600], size: 20),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 48,
                color: isCompleted ? AppColors.primary : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isActive ? AppColors.textMain : AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(color: AppColors.textGrey, fontSize: 12, height: 1.35),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1.0;

    for (double i = 0; i < size.width; i += 20) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 20) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
