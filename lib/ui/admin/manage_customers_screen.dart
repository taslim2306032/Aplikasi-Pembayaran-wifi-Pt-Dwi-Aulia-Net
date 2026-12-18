import 'package:dwi_aulia_net/data/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../data/models/user_model.dart';
import '../../data/models/package_model.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_button.dart';
import '../shared/widgets/custom_text_field.dart';

class ManageCustomersScreen extends StatefulWidget {
  const ManageCustomersScreen({super.key});

  @override
  State<ManageCustomersScreen> createState() => _ManageCustomersScreenState();
}

class _ManageCustomersScreenState extends State<ManageCustomersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    // Filter customers based on search query
    final filteredCustomers = adminProvider.customers.where((customer) {
      final query = _searchQuery.toLowerCase();
      return customer.name.toLowerCase().contains(query) ||
          (customer.customerNumber?.toLowerCase().contains(query) ?? false);
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Kelola Pelanggan'), elevation: 0),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari nama atau no. pelanggan...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.primary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = "";
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: filteredCustomers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _searchQuery.isEmpty
                              ? Icons.people_outline
                              : Icons.search_off,
                          size: 64,
                          color: AppTheme.textLight.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Belum ada pelanggan terdaftar.'
                              : 'Pelanggan tidak ditemukan.',
                          style: const TextStyle(color: AppTheme.textLight),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: filteredCustomers.length,
                    itemBuilder: (context, index) {
                      final customer = filteredCustomers[index];

                      // Find package name
                      final PackageModel? package = adminProvider.packages
                          .cast<PackageModel?>()
                          .firstWhere(
                            (p) => p?.id == customer.packageId,
                            orElse: () => null,
                          );

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    customer.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          color: AppTheme.info,
                                        ),
                                        onPressed: () => _showCustomerForm(
                                          customer: customer,
                                        ),
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                      ),
                                      const SizedBox(width: 14),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: AppTheme.primary,
                                        ),
                                        onPressed: () => _confirmDelete(
                                          customer.id!,
                                          customer.name,
                                        ),
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              _buildInfoRow(
                                Icons.pin,
                                'No. Pelanggan',
                                customer.customerNumber ?? '-',
                              ),
                              _buildInfoRow(
                                Icons.wifi,
                                'Paket Aktif',
                                package?.name ?? 'Tidak Ada Paket',
                              ),
                              _buildInfoRow(
                                Icons.phone_iphone,
                                'No. HP',
                                customer.phone,
                              ),
                              _buildInfoRow(
                                Icons.home_outlined,
                                'Alamat',
                                customer.address,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCustomerForm(),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.textLight),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textLight,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, color: AppTheme.textDark),
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomerForm({UserModel? customer}) {
    final bool isEdit = customer != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: customer?.name ?? '');
    final usernameController = TextEditingController(
      text: customer?.username ?? '',
    );
    final passwordController = TextEditingController();
    final phoneController = TextEditingController(text: customer?.phone ?? '');
    final addressController = TextEditingController(
      text: customer?.address ?? '',
    );

    int? selectedPackageId = customer?.packageId;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final adminProvider = Provider.of<AdminProvider>(context);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEdit
                            ? 'Edit Data Pelanggan'
                            : 'Tambah Pelanggan Baru',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      CustomTextField(
                        controller: nameController,
                        label: 'Nama Lengkap',
                        hint: 'Nama pelanggan',
                        prefixIcon: Icons.badge_outlined,
                        validator: (value) =>
                            value!.isEmpty ? 'Nama wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: usernameController,
                        label: 'Username',
                        hint: 'Username untuk login',
                        prefixIcon: Icons.person_outline,
                        // Jika mau username tidak bisa diganti saat edit, bisa uncomment di widget
                        // tapi karena CustomTextField tidak ada readOnly, kita biarkan bisa diedit atau kita handle.
                        validator: (value) =>
                            value!.isEmpty ? 'Username wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: passwordController,
                        label: 'Password',
                        hint: 'Password minimal 6 karakter',
                        prefixIcon: Icons.lock_outline,
                        isPassword: true, // tambahkan hide password
                        validator: (value) {
                          if (isEdit && value!.isEmpty) return null;
                          if (value!.length < 6) {
                            return 'Password minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: phoneController,
                        label: 'Nomor HP',
                        hint: 'Nomor telepon aktif',
                        prefixIcon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        validator: (value) =>
                            value!.isEmpty ? 'Nomor telepon wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: addressController,
                        label: 'Alamat',
                        hint: 'Alamat lengkap rumah',
                        prefixIcon: Icons.home_outlined,
                        maxLines: 2,
                        validator: (value) =>
                            value!.isEmpty ? 'Alamat wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      // Package Dropdown selection
                      const Text(
                        'Pilih Paket Internet',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        initialValue: selectedPackageId,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.wifi,
                            color: AppTheme.textLight,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        hint: const Text('Pilih paket internet pelanggan'),
                        items: adminProvider.packages.map((pkg) {
                          return DropdownMenuItem<int>(
                            value: pkg.id,
                            child: Text('${pkg.name} (${pkg.speed} Mbps)'),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setModalState(() {
                            selectedPackageId = val;
                          });
                        },
                      ),
                      const SizedBox(height: 30),

                      CustomButton(
                        text: isEdit ? 'Simpan Perubahan' : 'Tambah Pelanggan',
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;

                          bool success;
                          if (isEdit) {
                            final updatedUser = customer.copyWith(
                              username: usernameController.text.trim(),
                              password: passwordController.text.isNotEmpty 
                                  ? DatabaseHelper.instance.hashPassword(passwordController.text) 
                                  : customer.password,
                              name: nameController.text.trim(),
                              phone: phoneController.text.trim(),
                              address: addressController.text.trim(),
                              packageId: selectedPackageId,
                            );
                            success = await adminProvider.editCustomer(
                              updatedUser,
                            );
                          } else {
                            success = await adminProvider.addCustomer(
                              username: usernameController.text.trim(),
                              password: passwordController.text,
                              name: nameController.text.trim(),
                              phone: phoneController.text.trim(),
                              address: addressController.text.trim(),
                              packageId: selectedPackageId,
                            );
                          }

                          if (success && context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit
                                      ? 'Data pelanggan berhasil diperbarui'
                                      : 'Pelanggan baru berhasil ditambahkan',
                                ),
                                backgroundColor: AppTheme.success,
                              ),
                            );
                          } else if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit
                                      ? 'Gagal memperbarui data pelanggan'
                                      : 'Gagal menambahkan pelanggan. Username mungkin sudah terpakai.',
                                ),
                                backgroundColor: AppTheme.primaryDark,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(int id, String name) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Pelanggan'),
          content: Text(
            'Apakah Anda yakin ingin menghapus pelanggan "$name"? Semua data tagihan dan pengaduan pelanggan ini juga akan terhapus.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final adminProvider = Provider.of<AdminProvider>(
                  context,
                  listen: false,
                );
                final success = await adminProvider.deleteCustomer(id);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pelanggan berhasil dihapus'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              },
              child: const Text(
                'Hapus',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
