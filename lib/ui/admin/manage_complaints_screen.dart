import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/admin_provider.dart';
import '../../data/models/user_model.dart';
import '../shared/theme.dart';
import '../shared/widgets/status_badge.dart';

class ManageComplaintsScreen extends StatefulWidget {
  const ManageComplaintsScreen({super.key});

  @override
  State<ManageComplaintsScreen> createState() => _ManageComplaintsScreenState();
}

class _ManageComplaintsScreenState extends State<ManageComplaintsScreen> {
  final Set<int> _selectedIds = {};

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _toggleSelectAll(bool selectAll, List<int> allIds) {
    setState(() {
      if (selectAll) {
        _selectedIds.addAll(allIds);
      } else {
        _selectedIds.clear();
      }
    });
  }

  void _deleteSelected() {
    if (_selectedIds.isEmpty) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pengaduan'),
        content: Text('Yakin ingin menghapus ${_selectedIds.length} pengaduan yang dipilih?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              final adminProvider = Provider.of<AdminProvider>(context, listen: false);
              final messenger = ScaffoldMessenger.of(context);
              final successCount = await adminProvider.deleteMultipleComplaints(_selectedIds.toList());

              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(
                  content: Text('$successCount pengaduan berhasil dihapus'),
                  backgroundColor: AppTheme.success,
                ),
              );
              setState(() {
                _selectedIds.clear();
              });
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final complaints = adminProvider.complaints;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Pengaduan'),
        elevation: 0,
        actions: [
          if (_selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete, color: AppTheme.primary),
              onPressed: _deleteSelected,
              tooltip: 'Hapus yang dipilih',
            ),
        ],
      ),
      body: complaints.isEmpty
          ? const Center(
              child: Text(
                'Belum ada keluhan masuk dari pelanggan.',
                style: TextStyle(color: AppTheme.textLight),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _selectedIds.length == complaints.length,
                        activeColor: AppTheme.primary,
                        onChanged: (val) {
                          if (val != null) {
                            _toggleSelectAll(val, complaints.map((c) => c.id!).toList());
                          }
                        },
                      ),
                      const Text(
                        'Pilih Semua',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text('${_selectedIds.length} dipilih'),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: complaints.length,
                    itemBuilder: (context, index) {
                final complaint = complaints[index];

                // Find user details
                final UserModel user = adminProvider.customers.firstWhere(
                  (c) => c.id == complaint.userId,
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
                            Checkbox(
                              value: _selectedIds.contains(complaint.id),
                              activeColor: AppTheme.primary,
                              onChanged: (val) => _toggleSelection(complaint.id!),
                            ),
                            Expanded(
                              child: Text(
                                complaint.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ),
                            StatusBadge(status: complaint.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Pelanggan: ${user.name}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tanggal Masuk: ${complaint.createdAt}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Text(
                            complaint.description,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textDark,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  _buildContactInfo(Icons.phone_iphone, user.phone),
                                  _buildContactInfo(Icons.home_outlined, user.address),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _openWhatsApp(user.phone),
                              icon: const Icon(Icons.wechat), // Using generic chat icon or can use whatsapp if available
                              color: Colors.green,
                              tooltip: 'Hubungi via WhatsApp',
                            ),
                          ],
                        ),
                        
                        if (complaint.status != 'resolved') ...[
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (complaint.status == 'pending')
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.accent,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: const Icon(Icons.play_arrow, size: 16),
                                  label: const Text('Tindak Lanjuti', style: TextStyle(fontSize: 12)),
                                  onPressed: () => _updateStatus(complaint.id!, 'processing'),
                                ),
                              if (complaint.status == 'processing')
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.success,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: const Icon(Icons.done_all, size: 16),
                                  label: const Text('Tandai Selesai', style: TextStyle(fontSize: 12)),
                                  onPressed: () => _updateStatus(complaint.id!, 'resolved'),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppTheme.textLight),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openWhatsApp(String phone) async {
    if (phone.isEmpty) return;

    // Bersihkan nomor dari spasi atau karakter non-digit
    String cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    
    // Ubah awalan 0 menjadi 62 (kode negara Indonesia)
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '62${cleanPhone.substring(1)}';
    }

    final Uri waUrl = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(waUrl)) {
      await launchUrl(waUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka WhatsApp. Pastikan aplikasi telah terinstal.'),
            backgroundColor: AppTheme.primary,
          ),
        );
      }
    }
  }

  void _updateStatus(int id, String newStatus) async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final success = await adminProvider.updateComplaintStatus(id, newStatus);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newStatus == 'processing'
              ? 'Keluhan sedang ditindaklanjuti'
              : 'Keluhan telah ditandai selesai'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }
}



