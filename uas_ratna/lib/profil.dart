import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:latihan/pengaturan.dart';
import 'package:latihan/main.dart';

class HalamanProfil extends StatelessWidget {
  const HalamanProfil({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', false);
      await prefs.remove('username');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil"),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange, Colors.deepOrange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.orange[100]!,
              child: Icon(Icons.person, size: 80, color: Colors.orange[700]!),
            ),
            const SizedBox(height: 20),
            const Text(
              'Admin Gudang',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'admin@stockbarang.com',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]!),
            ),
            const SizedBox(height: 30),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[100]!,
                      child: Icon(Icons.phone, color: Colors.green[700]!),
                    ),
                    title: const Text('Telepon'),
                    subtitle: const Text('+62 812-3456-7890'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _launchURL('tel:+6281234567890'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[100]!,
                      child: Icon(Icons.message, color: Colors.green[700]!),
                    ),
                    title: const Text('WhatsApp'),
                    subtitle: const Text('Chat via WhatsApp'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _launchURL(
                      'https://wa.me/6281234567890?text=Halo, saya ingin bertanya tentang stock barang',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue[100]!,
                      child: Icon(Icons.email, color: Colors.blue[700]!),
                    ),
                    title: const Text('Email'),
                    subtitle: const Text('admin@stockbarang.com'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _launchURL(
                      'mailto:admin@stockbarang.com?subject=Pertanyaan Stock Barang',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.settings, color: Colors.orange[700]!),
                    title: const Text('Pengaturan'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HalamanPengaturan(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.help, color: Colors.orange[700]!),
                    title: const Text('Bantuan'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HalamanBantuan(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.info, color: Colors.orange[700]!),
                    title: const Text('Tentang Aplikasi'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Tentang Aplikasi'),
                          content: const Text(
                            'Stock Barang v1.0.0\n\n'
                            'Aplikasi manajemen inventori untuk mengelola stok barang dengan mudah dan efisien.\n\n'
                            '© 2025 Stock Management System',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================== HALAMAN BANTUAN =====================
class HalamanBantuan extends StatelessWidget {
  const HalamanBantuan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bantuan"),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange, Colors.deepOrange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Panduan Penggunaan',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          _buildHelpCard(
            context,
            'Cara Menambah Barang',
            Icons.add_box,
            Colors.green,
            [
              '1. Tekan tombol + (Tambah) di halaman Stock',
              '2. Isi semua informasi barang',
              '3. Tekan tombol Simpan',
            ],
          ),

          _buildHelpCard(
            context,
            'Cara Edit & Hapus Barang',
            Icons.edit,
            Colors.blue,
            [
              '1. Tap pada barang yang ingin diedit/hapus',
              '2. Dialog detail akan muncul',
              '3. Pilih tombol Edit atau Hapus',
            ],
          ),

          _buildHelpCard(
            context,
            'Melihat Statistik',
            Icons.bar_chart,
            Colors.purple,
            [
              '1. Buka tab Statistik di bottom navbar',
              '2. Lihat ringkasan inventori',
              '3. Tekan refresh untuk update data',
            ],
          ),

          const SizedBox(height: 24),

          Card(
            elevation: 4,
            color: Colors.orange[50]!,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.help_outline,
                    size: 50,
                    color: Colors.orange[700]!,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Butuh Bantuan Lebih Lanjut?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Hubungi tim support kami',
                    style: TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCard(
    BuildContext context,
    String title,
    IconData icon,
    MaterialColor color,
    List<String> steps,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color[100]!,
          child: Icon(icon, color: color[700]!),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: steps
                  .map(
                    (step) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(step, style: const TextStyle(fontSize: 14)),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
