import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/address_provider.dart';
import '../../core/auth_provider.dart';
import '../../core/constants.dart';

class AddressFormScreen extends StatefulWidget {
  final AddressModel? initialAddress;

  const AddressFormScreen({super.key, this.initialAddress});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedLabel;
  late TextEditingController _recipientController;
  late TextEditingController _phoneController;
  late TextEditingController _fullAddressController;
  late TextEditingController _benchmarkController;
  late TextEditingController _cityDistrictController;
  late TextEditingController _postalCodeController;
  late bool _isPrimary;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _labelOptions = [
    {'name': 'Rumah', 'icon': Icons.home_rounded},
    {'name': 'Kantor', 'icon': Icons.work_rounded},
    {'name': 'Apartemen', 'icon': Icons.apartment_rounded},
    {'name': 'Lainnya', 'icon': Icons.location_on_rounded},
  ];

  @override
  void initState() {
    super.initState();
    final addr = widget.initialAddress;
    _selectedLabel = addr?.label ?? 'Rumah';
    _recipientController = TextEditingController(text: addr?.recipientName ?? '');
    _phoneController = TextEditingController(text: addr?.phone ?? '');
    _fullAddressController = TextEditingController(text: addr?.fullAddress ?? '');
    _benchmarkController = TextEditingController(text: addr?.benchmarkNote ?? '');
    _cityDistrictController = TextEditingController(text: addr?.cityDistrict ?? '');
    _postalCodeController = TextEditingController(text: addr?.postalCode ?? '');
    _isPrimary = addr?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _phoneController.dispose();
    _fullAddressController.dispose();
    _benchmarkController.dispose();
    _cityDistrictController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final addressProvider = Provider.of<AddressProvider>(context, listen: false);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final addressData = {
      'userId': auth.user?['id'] ?? 1,
      'label': _selectedLabel,
      'recipientName': _recipientController.text.trim(),
      'phone': _phoneController.text.trim(),
      'fullAddress': _fullAddressController.text.trim(),
      'benchmarkNote': _benchmarkController.text.trim(),
      'cityDistrict': _cityDistrictController.text.trim(),
      'postalCode': _postalCodeController.text.trim(),
      'isPrimary': _isPrimary ? 1 : 0,
    };

    bool success = false;
    if (widget.initialAddress != null) {
      success = await addressProvider.updateAddress(widget.initialAddress!.id, addressData);
    } else {
      success = await addressProvider.addAddress(addressData);
    }

    if (mounted) setState(() => _isSaving = false);

    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.initialAddress != null ? 'Alamat berhasil diperbarui!' : 'Alamat baru berhasil disimpan!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
        ),
      );
      nav.pop();
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan alamat. Silakan periksa kembali formulir Anda.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialAddress != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Alamat' : 'Tambah Alamat Baru',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card Info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.pin_drop_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Alamat Pengiriman Kopi',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryDark),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Isi informasi alamat lengkap untuk pengiriman pesanan kopi hangat Anda.',
                            style: TextStyle(fontSize: 11, color: AppColors.textGrey, height: 1.3),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 1. Label Alamat Chips
              const Text('Label Alamat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textMain)),
              const SizedBox(height: 10),
              Row(
                children: _labelOptions.map((opt) {
                  final name = opt['name'] as String;
                  final icon = opt['icon'] as IconData;
                  final isSelected = name == _selectedLabel;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedLabel = name),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFEBE6E1)),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : [],
                        ),
                        child: Column(
                          children: [
                            Icon(icon, size: 18, color: isSelected ? Colors.white : AppColors.textGrey),
                            const SizedBox(height: 4),
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? Colors.white : AppColors.textMain,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // 2. Nama Penerima
              _buildTextField(
                controller: _recipientController,
                label: 'Nama Penerima',
                hint: 'Contoh: Pelanggan Setia / Budi',
                icon: Icons.person_outline_rounded,
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama penerima wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // 3. Nomor Telepon
              _buildTextField(
                controller: _phoneController,
                label: 'Nomor Telepon / WhatsApp',
                hint: 'Contoh: 081234567890',
                icon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Nomor telepon wajib diisi';
                  if (val.trim().length < 8) return 'Nomor telepon terlalu pendek';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 4. Alamat Lengkap (Multiline)
              _buildTextField(
                controller: _fullAddressController,
                label: 'Alamat Lengkap',
                hint: 'Nama jalan, Nomor rumah, RT/RW, Gedung, atau Nomor Unit',
                icon: Icons.map_outlined,
                maxLines: 3,
                validator: (val) => val == null || val.trim().isEmpty ? 'Alamat lengkap wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // 5. Patokan / Catatan Khusus
              _buildTextField(
                controller: _benchmarkController,
                label: 'Catatan Patokan (Opsional)',
                hint: 'Contoh: Pagar warna hijau, Samping Alfamart, Depan Pos Satpam',
                icon: Icons.bookmark_border_rounded,
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // 6. Kota & Kecamatan & 7. Kode Pos
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildTextField(
                      controller: _cityDistrictController,
                      label: 'Kota & Kecamatan',
                      hint: 'Jakarta Pusat, Tanah Abang',
                      icon: Icons.location_city_rounded,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: _buildTextField(
                      controller: _postalCodeController,
                      label: 'Kode Pos',
                      hint: '10210',
                      icon: Icons.markunread_mailbox_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 8. Switch Alamat Utama
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEBE6E1)),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  activeColor: AppColors.primary,
                  title: const Text('Jadikan Alamat Utama', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Alamat ini akan otomatis dipilih saat checkout pesanan.', style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
                  value: _isPrimary,
                  onChanged: (val) => setState(() => _isPrimary = val),
                ),
              ),
              const SizedBox(height: 28),

              // CTA Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _submitForm,
                  icon: _isSaving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.check_rounded, color: Colors.white),
                  label: Text(
                    _isSaving ? 'Menyimpan...' : (isEdit ? 'Simpan Perubahan' : 'Simpan Alamat Baru'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 3,
                    shadowColor: AppColors.primary.withOpacity(0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textMain)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: AppColors.textMain),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFAAA59F), fontSize: 13),
            prefixIcon: Padding(
              padding: EdgeInsets.only(bottom: maxLines > 1 ? (maxLines * 16.0) : 0),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFEBE6E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
