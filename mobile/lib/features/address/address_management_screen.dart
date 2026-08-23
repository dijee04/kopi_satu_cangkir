import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/address_provider.dart';
import '../../core/auth_provider.dart';
import '../../core/constants.dart';
import 'address_form_screen.dart';

class AddressManagementScreen extends StatefulWidget {
  final bool isSelectionMode;

  const AddressManagementScreen({super.key, this.isSelectionMode = false});

  @override
  State<AddressManagementScreen> createState() => _AddressManagementScreenState();
}

class _AddressManagementScreenState extends State<AddressManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final addressProvider = Provider.of<AddressProvider>(context, listen: false);
      addressProvider.fetchAddresses(auth.user?['id'] ?? 1);
    });
  }

  IconData _getLabelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'rumah':
        return Icons.home_rounded;
      case 'kantor':
        return Icons.work_rounded;
      case 'apartemen':
        return Icons.apartment_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressProvider = Provider.of<AddressProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: addressProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : addressProvider.addresses.isEmpty
              ? _buildEmptyState(context)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  itemCount: addressProvider.addresses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final item = addressProvider.addresses[index];
                    final isSelected = addressProvider.selectedAddress?.id == item.id;

                    return Container(
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryLight : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : const Color(0xFFEBE6E1),
                          width: isSelected ? 1.8 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: () {
                          addressProvider.selectAddress(item.id);
                          if (widget.isSelectionMode) {
                            Navigator.pop(context);
                          }
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: isSelected ? AppColors.primary : Colors.grey[200],
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(_getLabelIcon(item.label), size: 14, color: isSelected ? Colors.white : AppColors.textMain),
                                            const SizedBox(width: 4),
                                            Text(
                                              item.label,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: isSelected ? Colors.white : AppColors.textMain,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (item.isPrimary) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.amber.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: Colors.amber[700]!.withOpacity(0.4)),
                                          ),
                                          child: Text(
                                            'Alamat Utama',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                              color: Colors.amber[900],
                                            ),
                                          ),
                                        )
                                      ]
                                    ],
                                  ),
                                  if (isSelected)
                                    const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 22)
                                  else
                                    const Icon(Icons.radio_button_unchecked_rounded, color: Colors.grey, size: 22),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Recipient Name & Phone
                              Text(
                                '${item.recipientName} • ${item.phone}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textMain),
                              ),
                              const SizedBox(height: 4),

                              // Full Address
                              Text(
                                '${item.fullAddress}, ${item.cityDistrict} ${item.postalCode}',
                                style: const TextStyle(fontSize: 13, color: AppColors.textMain, height: 1.35),
                              ),

                              if (item.benchmarkNote.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.bookmark_border_rounded, size: 14, color: AppColors.textGrey),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        'Patokan: ${item.benchmarkNote}',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textGrey, fontStyle: FontStyle.italic),
                                      ),
                                    ),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 12),
                              const Divider(height: 1, color: Color(0xFFF0EBE6)),
                              const SizedBox(height: 8),

                              // Action Row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  if (!item.isPrimary)
                                    TextButton.icon(
                                      onPressed: () {
                                        addressProvider.setPrimaryAddress(item.id, auth.user?['id'] ?? 1);
                                      },
                                      icon: const Icon(Icons.star_outline_rounded, size: 16, color: AppColors.primary),
                                      label: const Text('Jadikan Utama', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                                    )
                                  else
                                    const SizedBox.shrink(),

                                  Row(
                                    children: [
                                      TextButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => AddressFormScreen(initialAddress: item),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.primary),
                                        label: const Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: Size.zero),
                                      ),
                                      const SizedBox(width: 8),
                                      TextButton.icon(
                                        onPressed: () {
                                          _confirmDelete(context, addressProvider, item.id);
                                        },
                                        icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                                        label: const Text('Hapus', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                                        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                                      ),
                                    ],
                                  )
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddressFormScreen()),
            );
          },
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text('+ Tambah Alamat Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            elevation: 4,
            shadowColor: AppColors.primary.withOpacity(0.4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.location_off_rounded, size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum Ada Alamat Tersimpan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textMain),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan alamat rumah atau kantor Anda agar memudahkan pengiriman pesanan kopi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AddressProvider provider, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Alamat?'),
        content: const Text('Apakah Anda yakin ingin menghapus alamat ini dari daftar alamat Anda?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.textGrey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.deleteAddress(id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Alamat berhasil dihapus')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
