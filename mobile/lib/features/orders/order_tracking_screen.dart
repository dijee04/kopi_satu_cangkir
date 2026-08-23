import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api_service.dart';
import '../../core/constants.dart';

class OrderTrackingScreen extends StatefulWidget {
  final int orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final ApiService _apiService = ApiService();
  Timer? _pollingTimer;

  Map<String, dynamic>? _trackingData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStatus();
    // Auto-refresh every 5 seconds to simulate live WebSocket updates
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchStatus());
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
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
    final currentStep = _trackingData?['currentStep'] ?? 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('Pelacakan Pesanan #${widget.orderId}', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live Barista Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E1E1E), Color(0xFF383838)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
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
                                const Text('ESTIMASI SELESAI', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(
                                  _trackingData?['estimatedMinutes'] == 0
                                      ? 'SIAP DIAMBIL!'
                                      : '${_trackingData?['estimatedMinutes'] ?? 10} Menit',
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
                              child: const Icon(Icons.coffee_maker, color: AppColors.primary, size: 32),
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
                            IconButton(
                              icon: const Icon(Icons.phone_in_talk, color: Colors.greenAccent),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Menghubungi konter Barista Outlet...')),
                                );
                              },
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Order Timeline Stepper
                  const Text('Status Pemrosesan Barista', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  // Step 1: Diterima
                  _buildTimelineTile(
                    stepNumber: 1,
                    title: 'Pesanan Diterima',
                    desc: 'Sistem dan Barista telah menerima rincian pesanan Anda.',
                    icon: Icons.receipt_long,
                    isActive: currentStep >= 1,
                    isCompleted: currentStep > 1,
                  ),

                  // Step 2: Diseduh Barista
                  _buildTimelineTile(
                    stepNumber: 2,
                    title: 'Sedang Diseduh Barista',
                    desc: 'Espresso diekstrak & racikan varian disiapkan secara higienis.',
                    icon: Icons.coffee,
                    isActive: currentStep >= 2,
                    isCompleted: currentStep > 2,
                  ),

                  // Step 3: Siap Diambil
                  _buildTimelineTile(
                    stepNumber: 3,
                    title: 'Siap Diambil di Konter',
                    desc: 'Kopi Anda siap dinikmati! Silakan tunjukkan nomor order ke konter.',
                    icon: Icons.check_circle_outline,
                    isActive: currentStep >= 3,
                    isCompleted: currentStep >= 3,
                    isLast: true,
                  ),

                  const SizedBox(height: 28),

                  // Order Summary Info Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Informasi Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Mode Pesanan', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                            Text(_trackingData?['orderType'] ?? 'Dine In', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Metode Pembayaran', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                            Text(_trackingData?['paymentMethod'] ?? 'QRIS', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Pembayaran', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                            Text(
                              currencyFormatter.format(_parseNum(_trackingData?['total'])),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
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
              ),
              child: Icon(icon, color: isActive ? Colors.white : Colors.grey[600], size: 20),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 45,
                color: isCompleted ? AppColors.primary : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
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
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(color: AppColors.textGrey, fontSize: 12, height: 1.3),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
