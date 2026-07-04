import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_button.dart';
import '../shared/widgets/custom_text_field.dart';
import '../shared/widgets/status_badge.dart';

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _showAddComplaintSheet(BuildContext context) {
    _titleController.clear();
    _descController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Buat Pengaduan Baru',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Jelaskan masalah koneksi atau tagihan Anda secara detail.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textLight),
                  ),
                  const SizedBox(height: 20),
                  
                  CustomTextField(
                    controller: _titleController,
                    label: 'Judul Pengaduan',
                    hint: 'Contoh: Wifi Lambat / Putus Koneksi',
                    prefixIcon: Icons.title,
                    validator: (val) => val!.isEmpty ? 'Judul pengaduan wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    controller: _descController,
                    label: 'Deskripsi Masalah',
                    hint: 'Jelaskan detail masalah (kejadian sejak kapan, lampu indikator router warna apa, dll)',
                    prefixIcon: Icons.description_outlined,
                    maxLines: 4,
                    validator: (val) => val!.isEmpty ? 'Deskripsi masalah wajib diisi' : null,
                  ),
                  const SizedBox(height: 30),
                  
                  CustomButton(
                    text: 'Kirim Pengaduan',
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;

                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      final customerProvider = Provider.of<CustomerProvider>(context, listen: false);
                      
                      final success = await customerProvider.submitComplaint(
                        authProvider.currentUser!.id!,
                        _titleController.text.trim(),
                        _descController.text.trim(),
                      );

                      if (success && context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Pengaduan berhasil dikirim! Mengarahkan ke WhatsApp Teknisi...'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                        
                        // Nomor WhatsApp teknisi 
                        const technicianPhone = '081324508868';
                        
                        final message = 'Halo Teknisi, saya ingin melaporkan kendala jaringan:\n\n'
                                        '*Judul*: ${_titleController.text.trim()}\n'
                                        '*Deskripsi*: ${_descController.text.trim()}';
                                        
                        final Uri waUrl = Uri.parse('https://wa.me/$technicianPhone?text=${Uri.encodeComponent(message)}');
                        
                        if (await canLaunchUrl(waUrl)) {
                          await launchUrl(waUrl, mode: LaunchMode.externalApplication);
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Tidak dapat membuka WhatsApp. Pastikan aplikasi telah terinstal.'),
                                backgroundColor: AppTheme.primary,
                              ),
                            );
                          }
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
  }

  @override
  Widget build(BuildContext context) {
    final customerProvider = Provider.of<CustomerProvider>(context);
    final complaints = customerProvider.complaints;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Bantuan & Pengaduan'),
        elevation: 0,
      ),
      body: complaints.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Belum ada riwayat pengaduan. Tekan tombol + di bawah untuk membuat aduan baru.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textLight),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: complaints.length,
              itemBuilder: (context, index) {
                final complaint = complaints[index];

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
                        const SizedBox(height: 4),
                        Text(
                          'Dilaporkan pada: ${complaint.createdAt}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
                        ),
                        const Divider(height: 20),
                        const Text(
                          'Deskripsi Laporan:',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textLight),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          complaint.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textDark,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddComplaintSheet(context),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Buat Aduan', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
