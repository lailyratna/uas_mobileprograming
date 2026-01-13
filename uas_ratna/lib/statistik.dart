import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HalamanStatistik extends StatefulWidget {
  const HalamanStatistik({super.key});

  @override
  State<HalamanStatistik> createState() => _HalamanStatistikState();
}

class _HalamanStatistikState extends State<HalamanStatistik> {
  List<Map<String, dynamic>> _items = [];
  static const String _prefsKey = 'stock_barang_data';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey);
    if (raw != null) {
      setState(() {
        _items = raw.map((s) => jsonDecode(s) as Map<String, dynamic>).toList();
      });
    }
  }

  String _formatRupiah(int angka) {
    return 'Rp ${angka.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  int _hitungTotalBarang() => _items.length;

  int _hitungTotalStok() {
    int total = 0;
    for (var item in _items) {
      total += int.parse(item['stok']);
    }
    return total;
  }

  int _hitungNilaiInventori() {
    int total = 0;
    for (var item in _items) {
      int hargaBeli = int.parse(item['hargaBeli']);
      int stok = int.parse(item['stok']);
      total += (hargaBeli * stok);
    }
    return total;
  }

  int _hitungPotensiKeuntungan() {
    int total = 0;
    for (var item in _items) {
      int hargaBeli = int.parse(item['hargaBeli']);
      int hargaJual = int.parse(item['hargaJual']);
      int stok = int.parse(item['stok']);
      total += ((hargaJual - hargaBeli) * stok);
    }
    return total;
  }

  int _hitungStokRendah() {
    int count = 0;
    for (var item in _items) {
      if (int.parse(item['stok']) <= 10) {
        count++;
      }
    }
    return count;
  }

  Map<String, int> _hitungPerKategori() {
    Map<String, int> kategori = {};
    for (var item in _items) {
      String kat = item['kategori'];
      if (kategori.containsKey(kat)) {
        kategori[kat] = kategori[kat]! + 1;
      } else {
        kategori[kat] = 1;
      }
    }
    return kategori;
  }

  @override
  Widget build(BuildContext context) {
    final totalBarang = _hitungTotalBarang();
    final totalStok = _hitungTotalStok();
    final nilaiInventori = _hitungNilaiInventori();
    final potensiKeuntungan = _hitungPotensiKeuntungan();
    final stokRendah = _hitungStokRendah();
    final perKategori = _hitungPerKategori();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Statistik"),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange, Colors.deepOrange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadSaved),
        ],
      ),
      body: _items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, size: 100, color: Colors.grey[300]!),
                  const SizedBox(height: 20),
                  Text(
                    'Belum ada data statistik',
                    style: TextStyle(fontSize: 20, color: Colors.grey[600]!),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tambahkan barang terlebih dahulu',
                    style: TextStyle(fontSize: 14, color: Colors.grey[400]!),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Ringkasan Inventori",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildStatCard(
                    "Total Jenis Barang",
                    "$totalBarang Items",
                    Icons.inventory_2,
                    Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _buildStatCard(
                    "Total Stok",
                    "$totalStok Unit",
                    Icons.shopping_cart,
                    Colors.green,
                  ),
                  const SizedBox(height: 12),
                  _buildStatCard(
                    "Nilai Inventori",
                    _formatRupiah(nilaiInventori),
                    Icons.account_balance_wallet,
                    Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildStatCard(
                    "Potensi Keuntungan",
                    _formatRupiah(potensiKeuntungan),
                    Icons.trending_up,
                    Colors.purple,
                  ),
                  const SizedBox(height: 12),
                  _buildStatCard(
                    "Barang Stok Rendah",
                    "$stokRendah Items",
                    Icons.warning,
                    Colors.red,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Distribusi per Kategori",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  perKategori.isEmpty
                      ? const Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: Text("Belum ada data kategori"),
                            ),
                          ),
                        )
                      : Column(
                          children: perKategori.entries.map((entry) {
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.orange[100]!,
                                  child: Icon(
                                    Icons.category,
                                    color: Colors.orange[700]!,
                                  ),
                                ),
                                title: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange[100]!,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    "${entry.value} items",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange[700]!,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    MaterialColor color,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [color[50]!, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color[100]!,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 30, color: color[700]!),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]!),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color[700]!,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
