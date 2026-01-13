import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ================== HALAMAN PENGATURAN =====================
class HalamanPengaturan extends StatefulWidget {
  const HalamanPengaturan({super.key});

  @override
  State<HalamanPengaturan> createState() => _HalamanPengaturanState();
}

class _HalamanPengaturanState extends State<HalamanPengaturan> {
  bool _notifikasiStokRendah = true;
  bool _notifikasiTransaksi = false;
  bool _modeGelap = false;
  String _bahasa = 'Indonesia';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pengaturan"),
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
            'Notifikasi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Peringatan Stok Rendah'),
                  subtitle: const Text('Notifikasi saat stok barang ≤ 10'),
                  value: _notifikasiStokRendah,
                  activeColor: Colors.orange[700]!,
                  onChanged: (value) {
                    setState(() {
                      _notifikasiStokRendah = value;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          value
                              ? 'Notifikasi stok rendah diaktifkan'
                              : 'Notifikasi stok rendah dinonaktifkan',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Notifikasi Transaksi'),
                  subtitle: const Text('Notifikasi setiap ada transaksi baru'),
                  value: _notifikasiTransaksi,
                  activeColor: Colors.orange[700]!,
                  onChanged: (value) {
                    setState(() {
                      _notifikasiTransaksi = value;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          value
                              ? 'Notifikasi transaksi diaktifkan'
                              : 'Notifikasi transaksi dinonaktifkan',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Tampilan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Aktifkan tema gelap'),
                  value: _modeGelap,
                  activeColor: Colors.orange[700]!,
                  onChanged: (value) {
                    setState(() {
                      _modeGelap = value;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Fitur mode gelap akan datang di versi berikutnya',
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.language, color: Colors.orange[700]!),
                  title: const Text('Bahasa'),
                  subtitle: Text(_bahasa),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Pilih Bahasa'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RadioListTile<String>(
                              title: const Text('Indonesia'),
                              value: 'Indonesia',
                              groupValue: _bahasa,
                              activeColor: Colors.orange[700]!,
                              onChanged: (value) {
                                setState(() {
                                  _bahasa = value!;
                                });
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Bahasa diubah ke Indonesia'),
                                  ),
                                );
                              },
                            ),
                            RadioListTile<String>(
                              title: const Text('English'),
                              value: 'English',
                              groupValue: _bahasa,
                              activeColor: Colors.orange[700]!,
                              onChanged: (value) {
                                setState(() {
                                  _bahasa = value!;
                                });
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Language feature coming soon',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Data',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.backup, color: Colors.orange[700]!),
                  title: const Text('Backup Data'),
                  subtitle: const Text('Cadangkan data ke penyimpanan'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Backup Data'),
                        content: const Text(
                          'Fitur backup akan tersedia di versi premium',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.restore, color: Colors.orange[700]!),
                  title: const Text('Restore Data'),
                  subtitle: const Text('Pulihkan data dari backup'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Restore Data'),
                        content: const Text(
                          'Fitur restore akan tersedia di versi premium',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text(
                    'Hapus Semua Data',
                    style: TextStyle(color: Colors.red),
                  ),
                  subtitle: const Text('Menghapus semua data secara permanen'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Konfirmasi Hapus'),
                        content: const Text(
                          'Apakah Anda yakin ingin menghapus SEMUA data?\n\nData yang dihapus tidak dapat dikembalikan!',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Batal'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text(
                              'Hapus Semua',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true && context.mounted) {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Semua data berhasil dihapus'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
