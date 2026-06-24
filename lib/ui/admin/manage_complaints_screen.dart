import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final complaints = adminProvider.complaints;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Pengaduan'),
        elevation: 0,
      ),
      body: complaints.isEmpty
          ? const Center(
              child: Text(
                'Belum ada keluhan masuk dari pelanggan.',
                style: TextStyle(color: AppTheme.textLight),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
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
                        _buildContactInfo(Icons.phone_iphone, user.phone),
                        _buildContactInfo(Icons.home_outlined, user.address),
                        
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
