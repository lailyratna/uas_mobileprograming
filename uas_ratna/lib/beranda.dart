import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Halaman_Utama extends StatefulWidget {
  const Halaman_Utama({super.key});

  @override
  State<Halaman_Utama> createState() => _Halaman_UtamaState();
}

class _Halaman_UtamaState extends State<Halaman_Utama> {
  final TextEditingController _kodeBarangController = TextEditingController();
  final TextEditingController _namaBarangController = TextEditingController();
  final TextEditingController _hargaBeliController = TextEditingController();
  final TextEditingController _hargaJualController = TextEditingController();
  final TextEditingController _stokController = TextEditingController();

  final List<String> _kategoriList = [
    'Elektronik',
    'Makanan',
    'Minuman',
    'Pakaian',
    'Alat Tulis',
    'Lainnya',
  ];
  final List<String> _satuanList = ['Pcs', 'Box', 'Kg', 'Liter', 'Lusin'];

  String? _selectedKategori;
  String? _selectedSatuan;
  String _kondisi = 'Stock Baru';

  List<Map<String, dynamic>> _items = [];
  static const String _prefsKey = 'stock_barang_data';

  bool _isGridView = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _kodeBarangController.dispose();
    _namaBarangController.dispose();
    _hargaBeliController.dispose();
    _hargaJualController.dispose();
    _stokController.dispose();
    super.dispose();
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

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      _items.map((m) => jsonEncode(m)).toList(),
    );
  }

  // Fungsi untuk generate kode barang otomatis
  String _generateKodeBarang() {
    final now = DateTime.now();
    final prefix = 'BRG';
    final year = now.year.toString().substring(2); // 2 digit terakhir tahun
    final month = now.month.toString().padLeft(2, '0');
    final sequence = (_items.length + 1).toString().padLeft(4, '0');
    return '$prefix$year$month-$sequence'; // Format: BRG2501-0001
  }

  // Fungsi untuk format tampilan rupiah
  String _formatRupiahDisplay(String angka) {
    if (angka.isEmpty || angka == '0') return 'Rp 0';
    try {
      int nilai = int.parse(angka);
      return 'Rp ${nilai.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    } catch (e) {
      return 'Rp 0';
    }
  }

  // Fungsi untuk clear all data (tambahan untuk emergency)
  Future<void> _clearAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Data'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus semua data barang?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Hapus Semua',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
      setState(() {
        _items.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua data berhasil dihapus')),
        );
      }
    }
  }

  void _showAddDialog() {
    _kodeBarangController.clear();
    _namaBarangController.clear();
    _hargaBeliController.clear();
    _hargaJualController.clear();
    _stokController.clear();
    _selectedKategori = null;
    _selectedSatuan = null;
    _kondisi = 'Stock Baru';

    // Set kode barang otomatis
    _kodeBarangController.text = _generateKodeBarang();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.add_box, color: Colors.orange[700]!),
              const SizedBox(width: 8),
              const Text('Tambah Barang'),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Kode Barang - readonly, auto generate
                  TextField(
                    controller: _kodeBarangController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: "Kode Barang (Otomatis)",
                      prefixIcon: const Icon(Icons.qr_code),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _namaBarangController,
                    decoration: InputDecoration(
                      labelText: "Nama Barang",
                      prefixIcon: const Icon(Icons.shopping_bag),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _hargaBeliController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Harga Beli",
                      prefixIcon: const Icon(Icons.payments),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _hargaJualController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Harga Jual",
                      prefixIcon: const Icon(Icons.sell),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _stokController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Stok",
                            prefixIcon: const Icon(Icons.inventory),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: "Satuan",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          value: _selectedSatuan,
                          items: _satuanList
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setDialogState(() => _selectedSatuan = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: "Kategori",
                      prefixIcon: const Icon(Icons.category),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    value: _selectedKategori,
                    items: _kategoriList
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) =>
                        setDialogState(() => _selectedKategori = v),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text("Kondisi: "),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text("Stock Baru"),
                        selected: _kondisi == "Stock Baru",
                        selectedColor: Colors.green[200]!,
                        onSelected: (_) =>
                            setDialogState(() => _kondisi = "Stock Baru"),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text("Stock Lama"),
                        selected: _kondisi == "Stock Lama",
                        selectedColor: Colors.orange[200]!,
                        onSelected: (_) =>
                            setDialogState(() => _kondisi = "Stock Lama"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                _addItem();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text(
                'Simpan',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addItem() {
    if (_kodeBarangController.text.isEmpty ||
        _namaBarangController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kode Barang dan Nama Barang wajib diisi'),
        ),
      );
      return;
    }

    // Simpan angka murni tanpa format
    final item = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'kodeBarang': _kodeBarangController.text,
      'namaBarang': _namaBarangController.text,
      'hargaBeli': _hargaBeliController.text.isEmpty
          ? '0'
          : _hargaBeliController.text.replaceAll(RegExp(r'[^0-9]'), ''),
      'hargaJual': _hargaJualController.text.isEmpty
          ? '0'
          : _hargaJualController.text.replaceAll(RegExp(r'[^0-9]'), ''),
      'stok': _stokController.text.isEmpty
          ? '0'
          : _stokController.text.replaceAll(RegExp(r'[^0-9]'), ''),
      'kategori': _selectedKategori ?? '-',
      'satuan': _selectedSatuan ?? '-',
      'kondisi': _kondisi,
      'createdAt': DateTime.now().toIso8601String(),
    };

    setState(() {
      _items.insert(0, item);
    });

    _saveAll();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Barang berhasil ditambahkan')),
    );
  }

  Future<void> _removeItem(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus barang ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _items.removeAt(index));
      await _saveAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Barang berhasil dihapus')),
        );
      }
    }
  }

  void _editItem(Map<String, dynamic> item, int index) {
    final kodeBarang = TextEditingController(text: item['kodeBarang']);
    final namaBarang = TextEditingController(text: item['namaBarang']);
    final hargaBeli = TextEditingController(text: item['hargaBeli']);
    final hargaJual = TextEditingController(text: item['hargaJual']);
    final stok = TextEditingController(text: item['stok']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Edit Barang"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: kodeBarang,
                decoration: const InputDecoration(
                  labelText: "Kode Barang",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: namaBarang,
                decoration: const InputDecoration(
                  labelText: "Nama Barang",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hargaBeli,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Harga Beli",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hargaJual,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Harga Jual",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stok,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Stok",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              setState(() {
                _items[index]['kodeBarang'] = kodeBarang.text;
                _items[index]['namaBarang'] = namaBarang.text;
                _items[index]['hargaBeli'] = hargaBeli.text.replaceAll(
                  RegExp(r'[^0-9]'),
                  '',
                );
                _items[index]['hargaJual'] = hargaJual.text.replaceAll(
                  RegExp(r'[^0-9]'),
                  '',
                );
                _items[index]['stok'] = stok.text.replaceAll(
                  RegExp(r'[^0-9]'),
                  '',
                );
              });

              await _saveAll();
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Barang berhasil diupdate')),
              );
            },
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDetail(Map<String, dynamic> item) {
    final index = _items.indexOf(item);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.inventory_2, color: Colors.orange[700]!),
            const SizedBox(width: 8),
            const Text('Detail Barang'),
          ],
        ),
        contentPadding: const EdgeInsets.all(20),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow("Kode Barang", item['kodeBarang']),
              const Divider(),
              _detailRow("Nama Barang", item['namaBarang']),
              const Divider(),
              _detailRow("Kategori", item['kategori']),
              const Divider(),
              _detailRow("Harga Beli", _formatRupiahDisplay(item['hargaBeli'])),
              const Divider(),
              _detailRow("Harga Jual", _formatRupiahDisplay(item['hargaJual'])),
              const Divider(),
              _detailRow("Stok", "${item['stok']} ${item['satuan']}"),
              const Divider(),
              _detailRow("Kondisi", item['kondisi']),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: int.parse(item['stok']) > 10
                      ? Colors.green[50]!
                      : Colors.red[50]!,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: int.parse(item['stok']) > 10
                        ? Colors.green[200]!
                        : Colors.red[200]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      int.parse(item['stok']) > 10
                          ? Icons.check_circle
                          : Icons.warning,
                      color: int.parse(item['stok']) > 10
                          ? Colors.green[700]!
                          : Colors.red[700]!,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        int.parse(item['stok']) > 10
                            ? "Stok Aman"
                            : "Stok Menipis!",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: int.parse(item['stok']) > 10
                              ? Colors.green[700]!
                              : Colors.red[700]!,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _editItem(item, index);
            },
            icon: const Icon(Icons.edit, color: Colors.blue),
            label: const Text("Edit", style: TextStyle(color: Colors.blue)),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _removeItem(index);
            },
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(": "),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final stok = int.parse(item['stok']);
        final isStokRendah = stok <= 10;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(
              color: isStokRendah ? Colors.red[200]! : Colors.transparent,
              width: 2,
            ),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isStokRendah
                  ? Colors.red[100]!
                  : Colors.orange[100]!,
              child: Icon(
                Icons.inventory_2,
                color: isStokRendah ? Colors.red[700]! : Colors.orange[700]!,
              ),
            ),
            title: Text(
              item['namaBarang'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${item['kodeBarang']} • ${item['kategori']}"),
                const SizedBox(height: 2),
                Text(
                  "Stok: ${item['stok']} ${item['satuan']}",
                  style: TextStyle(
                    color: isStokRendah ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatRupiahDisplay(item['hargaJual']),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700]!,
                    fontSize: 14,
                  ),
                ),
                if (isStokRendah)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      "LOW",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            onTap: () => _showDetail(item),
          ),
        );
      },
    );
  }

  Widget _buildGridView() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final stok = int.parse(item['stok']);
        final isStokRendah = stok <= 10;

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(
              color: isStokRendah ? Colors.red[200]! : Colors.transparent,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: () => _showDetail(item),
            borderRadius: BorderRadius.circular(15),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        backgroundColor: isStokRendah
                            ? Colors.red[100]!
                            : Colors.orange[100]!,
                        child: Icon(
                          Icons.inventory_2,
                          color: isStokRendah
                              ? Colors.red[700]!
                              : Colors.orange[700]!,
                          size: 20,
                        ),
                      ),
                      if (isStokRendah)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "LOW",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item['namaBarang'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['kodeBarang'],
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]!),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50]!,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item['kategori'],
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blue[700]!,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Stok: ${item['stok']}",
                        style: TextStyle(
                          fontSize: 12,
                          color: isStokRendah ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatRupiahDisplay(item['hargaJual']),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[700]!,
                      fontSize: 16,
                    ),
                  ),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Barang"),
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
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
            tooltip: _isGridView ? 'List View' : 'Grid View',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear') {
                _clearAllData();
              } else if (value == 'refresh') {
                _loadSaved();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh, size: 20),
                    SizedBox(width: 8),
                    Text('Refresh'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Hapus Semua', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 100,
                        color: Colors.grey[400]!,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Belum ada data barang",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600]!,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Tekan tombol + untuk menambah",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[400]!,
                        ),
                      ),
                    ],
                  ),
                )
              : _isGridView
              ? _buildGridView()
              : _buildListView(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: Colors.orange[600]!,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Tambah',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
