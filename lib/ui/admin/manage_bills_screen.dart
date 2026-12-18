import 'package:flutter/material.dart';
import 'package:dwi_aulia_net/data/models/package_model.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/admin_provider.dart';
import '../../data/models/user_model.dart';
import '../../data/models/bill_model.dart';
import '../../services/print_service.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_button.dart';
import '../shared/widgets/custom_text_field.dart';
import '../shared/widgets/status_badge.dart';
import '../shared/widgets/full_image_screen.dart';

class ManageBillsScreen extends StatefulWidget {
  const ManageBillsScreen({super.key});

  @override
  State<ManageBillsScreen> createState() => _ManageBillsScreenState();
}

class _ManageBillsScreenState extends State<ManageBillsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _formatRupiah(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    // Filter bills based on search query
    final allBills = adminProvider.bills.where((bill) {
      final user = adminProvider.customers.firstWhere(
        (c) => c.id == bill.userId,
        orElse: () => UserModel(
          name: '',
          username: '',
          password: '',
          role: '',
          address: '',
          phone: '',
        ),
      );
      final searchLower = _searchQuery.toLowerCase();
      return user.name.toLowerCase().contains(searchLower) ||
          bill.month.toLowerCase().contains(searchLower);
    }).toList();

    final pendingBills = allBills.where((b) => b.status == 'pending').toList();
    final unpaidBills = allBills.where((b) => b.status == 'unpaid').toList();
    final paidBills = allBills.where((b) => b.status == 'paid').toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Tagihan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: AppTheme.primary),
            tooltip: 'Hapus Semua Tagihan',
            onPressed: () => _confirmDeleteAll(context, adminProvider),
          ),
          IconButton(
            icon: const Icon(Icons.group_add, color: AppTheme.primary),
            tooltip: 'Tagihan Masal',
            onPressed: () => _showMassBillingForm(),
          ),
        ],
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau bulan...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              TabBar(
                controller: _tabController,
                labelColor: AppTheme.primary,
                unselectedLabelColor: Colors.grey,
                indicatorColor: AppTheme.primary,
                tabs: [
                  const Tab(text: 'Semua'),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Validasi'),
                        if (pendingBills.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(left: 4),
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${pendingBills.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Tab(text: 'Belum Bayar'),
                  const Tab(text: 'Sudah Bayar'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => adminProvider.fetchAllData(),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildBillList(allBills, adminProvider),
            _buildBillList(
              pendingBills,
              adminProvider,
              isVerificationTab: true,
            ),
            _buildBillList(unpaidBills, adminProvider),
            _buildBillList(paidBills, adminProvider),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showGenerateBillForm(),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Buat Tagihan',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildBillList(
    List<BillModel> bills,
    AdminProvider adminProvider, {
    bool isVerificationTab = false,
  }) {
    if (bills.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada tagihan ditemukan.',
          style: TextStyle(color: AppTheme.textLight),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: bills.length,
      itemBuilder: (context, index) {
        final bill = bills[index];
        final UserModel user = adminProvider.customers.firstWhere(
          (c) => c.id == bill.userId,
          orElse: () => UserModel(
            username: '',
            password: '',
            name: 'Pelanggan Terhapus',
            phone: '',
            address: '',
            role: 'pelanggan',
          ),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    StatusBadge(status: bill.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Periode: ${bill.month}',
                  style: const TextStyle(fontSize: 13),
                ),
                Text(
                  'Total: ${_formatRupiah(bill.amount)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                if (bill.status == 'paid') ...[
                  const SizedBox(height: 6),
                  Text(
                    'Lunas: ${bill.paymentDate} (${bill.paymentMethod})',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.success,
                    ),
                  ),
                ],

                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (bill.status == 'pending') ...[
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.visibility, size: 16),
                        label: const Text(
                          'Cek Bukti',
                          style: TextStyle(fontSize: 12),
                        ),
                        onPressed: () => _showVerificationDialog(bill, user),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (bill.status == 'unpaid') ...[
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.success,
                          side: const BorderSide(color: AppTheme.success),
                        ),
                        icon: const Icon(Icons.check, size: 16),
                        label: const Text(
                          'Tandai Lunas',
                          style: TextStyle(fontSize: 12),
                        ),
                        onPressed: () =>
                            _confirmMarkAsPaid(bill.id!, user.name),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (bill.status == 'paid') ...[
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue,
                          side: const BorderSide(color: Colors.blue),
                        ),
                        icon: const Icon(Icons.print, size: 16),
                        label: const Text(
                          'Print Struk',
                          style: TextStyle(fontSize: 12),
                        ),
                        onPressed: () => PrintService.printBillReceipt(context, bill, user),
                      ),
                      const SizedBox(width: 8),
                    ],
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.primary),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text(
                        'Hapus',
                        style: TextStyle(fontSize: 12),
                      ),
                      onPressed: () => _confirmDelete(bill.id!),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showVerificationDialog(BillModel bill, UserModel user) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Verifikasi Pembayaran'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Bukti transfer pelanggan:',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              if (bill.receiptUrl != null)
                Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FullImageScreen(
                              imageUrl: bill.receiptUrl!,
                              title: 'Bukti: ${user.name}',
                            ),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Hero(
                          tag: bill.receiptUrl!,
                          child: Image.network(
                            bill.receiptUrl!,
                            height: 250,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const SizedBox(
                                height: 250,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                const Text('Gagal memuat gambar bukti.'),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FullImageScreen(
                              imageUrl: bill.receiptUrl!,
                              title: 'Bukti: ${user.name}',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.fullscreen, size: 18),
                      label: const Text(
                        'Lihat & Download Gambar',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                )
              else
                const Text('Tidak ada foto bukti.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close verification dialog
                _showRejectionReasonDialog(bill.id!); // Open reason dialog
              },
              child: const Text(
                'Tolak',
                style: TextStyle(color: AppTheme.primary),
              ),
            ),
            ElevatedButton(
              onPressed: () => _processVerification(bill.id!, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.success,
                foregroundColor: Colors.white,
              ),
              child: const Text('Setujui & Lunaskan'),
            ),
          ],
        );
      },
    );
  }

  void _showRejectionReasonDialog(int billId) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Alasan Penolakan'),
          content: TextField(
            controller: reasonController,
            decoration: const InputDecoration(
              hintText: 'Misal: Nominal kurang Rp 20.000',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (reasonController.text.trim().isEmpty) return;
                Navigator.pop(context);
                _processVerification(
                  billId,
                  false,
                  reason: reasonController.text.trim(),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
              ),
              child: const Text('Kirim Penolakan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _processVerification(
    int billId,
    bool isApproved, {
    String? reason,
  }) async {
    if (isApproved == true && Navigator.canPop(context)) {
      Navigator.pop(context);
    }

    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final _ = await adminProvider.verifyPayment(
      billId,
      isApproved,
      adminNote: reason,
    );

    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          isApproved ? 'Pembayaran Berhasil Disetujui' : 'Pembayaran Ditolak',
        ),
        backgroundColor: isApproved ? AppTheme.success : AppTheme.primary,
      ),
    );
  }

  void _showGenerateBillForm() {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    final now = DateTime.now();
    final months = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember",
    ];
    final defaultMonth = "${months[now.month - 1]} ${now.year}";
    final monthController = TextEditingController(text: defaultMonth);
    final dueDateController = TextEditingController(
      text: '25 ${months[now.month - 1]} ${now.year}',
    );
    int? selectedUserId;
    bool isSaving = false;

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
                    children: [
                      const Text(
                        'Penerbitan Tagihan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<int>(
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        hint: const Text('Pilih pelanggan'),
                        items: adminProvider.customers
                            .map(
                              (user) => DropdownMenuItem<int>(
                                value: user.id,
                                child: Text(user.name),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          setModalState(() {
                            selectedUserId = val;
                            if (val != null) {
                              final u = adminProvider.customers.firstWhere(
                                (c) => c.id == val,
                              );
                              if (u.packageId != null) {
                                final pkg = adminProvider.packages
                                    .cast<PackageModel?>()
                                    .firstWhere(
                                      (p) => p?.id == u.packageId,
                                      orElse: () => null,
                                    );
                                if (pkg != null) {
                                  amountController.text = pkg.price
                                      .toStringAsFixed(0);
                                }
                              }
                            }
                          });
                        },
                        validator: (value) =>
                            value == null ? 'Wajib dipilih' : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: monthController,
                        label: 'Periode',
                        hint: 'Juni 2026',
                        prefixIcon: Icons.calendar_month,
                        validator: (value) =>
                            value!.isEmpty ? 'Periode wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: amountController,
                        label: 'Jumlah (Rp)',
                        hint: 'Masukkan nominal',
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.monetization_on,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nominal wajib diisi';
                          }
                          final cleanValue = value.replaceAll('.', '');
                          if (double.tryParse(cleanValue) == null) {
                            return 'Format angka tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: dueDateController,
                        label: 'Jatuh Tempo',
                        hint: '25 Juni 2026',
                        prefixIcon: Icons.date_range,
                        validator: (value) =>
                            value!.isEmpty ? 'Jatuh tempo wajib diisi' : null,
                      ),
                      const SizedBox(height: 30),
                      CustomButton(
                        text: 'Terbitkan Tagihan',
                        isLoading: isSaving,
                        onPressed: () async {
                          if (!formKey.currentState!.validate() ||
                              selectedUserId == null) {
                            return;
                          }

                          setModalState(() => isSaving = true);

                          try {
                            final double amount = double.parse(
                              amountController.text.replaceAll('.', ''),
                            );

                            final success = await adminProvider
                                .generateBillForUser(
                                  selectedUserId!,
                                  monthController.text,
                                  amount,
                                  dueDateController.text,
                                );

                            if (context.mounted) {
                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Tagihan berhasil diterbitkan',
                                    ),
                                    backgroundColor: AppTheme.success,
                                  ),
                                );
                              } else {
                                setModalState(() => isSaving = false);
                              }
                            }
                          } catch (e) {
                            setModalState(() => isSaving = false);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal: ${e.toString()}'),
                                  backgroundColor: AppTheme.primary,
                                  duration: const Duration(seconds: 8),
                                ),
                              );
                            }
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

  void _showMassBillingForm() {
    final now = DateTime.now();
    final months = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember",
    ];
    final defaultMonth = "${months[now.month - 1]} ${now.year}";
    final monthController = TextEditingController(text: defaultMonth);
    final dueDateController = TextEditingController(
      text: '25 ${months[now.month - 1]} ${now.year}',
    );

    List<int> selectedUserIds = [];
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final adminProvider = Provider.of<AdminProvider>(context);
            final customers = adminProvider.customers;

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'Penerbitan Tagihan Masal',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: monthController,
                          label: 'Periode Bulan',
                          hint: 'Juli 2026',
                          prefixIcon: Icons.calendar_today,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: dueDateController,
                          label: 'Jatuh Tempo',
                          hint: '25 Juli 2026',
                          prefixIcon: Icons.event,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pilih Pelanggan (${selectedUserIds.length})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            if (selectedUserIds.length == customers.length) {
                              selectedUserIds.clear();
                            } else {
                              selectedUserIds = customers
                                  .map((u) => u.id!)
                                  .toList();
                            }
                          });
                        },
                        child: Text(
                          selectedUserIds.length == customers.length
                              ? 'Batal Semua'
                              : 'Pilih Semua',
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.builder(
                        itemCount: customers.length,
                        itemBuilder: (context, index) {
                          final user = customers[index];
                          final isSelected = selectedUserIds.contains(user.id);
                          final package = adminProvider.packages
                              .cast<PackageModel?>()
                              .firstWhere(
                                (p) => p?.id == user.packageId,
                                orElse: () => null,
                              );

                          return CheckboxListTile(
                            value: isSelected,
                            title: Text(
                              user.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              package != null
                                  ? '${package.name} - ${_formatRupiah(package.price)}'
                                  : 'Tanpa Paket',
                            ),
                            activeColor: AppTheme.primary,
                            onChanged: (val) {
                              setModalState(() {
                                if (val == true) {
                                  selectedUserIds.add(user.id!);
                                } else {
                                  selectedUserIds.remove(user.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    text: 'Terbitkan untuk ${selectedUserIds.length} Pelanggan',
                    isLoading: isSaving,
                    onPressed: selectedUserIds.isEmpty
                        ? null
                        : () async {
                            setModalState(() => isSaving = true);
                            final count = await adminProvider.generateMassBills(
                              selectedUserIds,
                              monthController.text,
                              dueDateController.text,
                            );

                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Berhasil menerbitkan $count tagihan baru',
                                  ),
                                  backgroundColor: AppTheme.success,
                                ),
                              );
                            }
                          },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmMarkAsPaid(int billId, String userName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: Text('Tandai tagihan "$userName" sebagai LUNAS manual?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final adminProvider = Provider.of<AdminProvider>(
                  context,
                  listen: false,
                );
                await adminProvider.verifyPayment(billId, true);
              },
              child: const Text(
                'Ya, Lunas',
                style: TextStyle(
                  color: AppTheme.success,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(int billId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Tagihan'),
          content: const Text('Hapus catatan tagihan ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final adminProvider = Provider.of<AdminProvider>(
                  context,
                  listen: false,
                );
                await adminProvider.deleteBill(billId);
              },
              child: const Text(
                'Hapus',
                style: TextStyle(color: AppTheme.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteAll(BuildContext context, AdminProvider adminProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Semua Tagihan'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus SEMUA catatan tagihan? Tindakan ini tidak dapat dibatalkan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final success = await adminProvider.deleteAllBills();
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Semua tagihan berhasil dihapus'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              },
              child: const Text(
                'Hapus Semua',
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



