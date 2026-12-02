
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color primaryGreen = Color(0xFF147D55);
const Color darkGreen = Color(0xFF0B4934);
const Color bgColor = Color(0xFFF5F8F6);

// ==========================================
// FUNGSI FORMAT RUPIAH
// ==========================================

String formatRupiah(double value) {
  final number = value.round().toString();
  final formatted = number.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return 'Rp $formatted';
}

// ==========================================
// PENYIMPANAN RIWAYAT
// ==========================================

class RiwayatStorage {
  static const String storageKey = 'riwayat_zakat';

  static Future<void> simpanRiwayat({
    required String jenis,
    required String hasil,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList(storageKey) ?? [];

    final riwayatBaru = {
      'jenis': jenis,
      'hasil': hasil,
      'tanggal': DateTime.now().toIso8601String(),
    };

    data.insert(0, jsonEncode(riwayatBaru));

    await prefs.setStringList(storageKey, data);
  }

  static Future<List<Map<String, dynamic>>> ambilRiwayat() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList(storageKey) ?? [];

    return data.map((item) {
      return Map<String, dynamic>.from(jsonDecode(item));
    }).toList();
  }

  static Future<void> hapusRiwayat(int index) async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList(storageKey) ?? [];

    if (index >= 0 && index < data.length) {
      data.removeAt(index);
      await prefs.setStringList(storageKey, data);
    }
  }

  static Future<void> hapusSemua() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}

// ==========================================
// HALAMAN PILIH JENIS ZAKAT
// ==========================================

class ZakatPage extends StatelessWidget {
  final Function(String)? onSelectZakat;

  const ZakatPage({
    super.key,
    this.onSelectZakat,
  });

  @override
  Widget build(BuildContext context) {
    final zakatList = [
      {
        'title': 'Zakat Penghasilan',
        'description': 'Hitung zakat dari penghasilan bulanan.',
        'icon': Icons.account_balance_wallet_rounded,
        'tag': '2,5%',
      },
      {
        'title': 'Zakat Emas',
        'description': 'Hitung zakat dari emas yang kamu miliki.',
        'icon': Icons.diamond_rounded,
        'tag': 'Nisab 85 gram',
      },
      {
        'title': 'Fidyah',
        'description': 'Hitung fidyah berdasarkan jumlah hari puasa.',
        'icon': Icons.volunteer_activism_rounded,
        'tag': 'Per hari',
      },
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: const Text(
          'Jenis Zakat',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.history_rounded,
              color: darkGreen,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RiwayatPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text(
            'Pilih Perhitungan',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih jenis zakat yang ingin kamu hitung '
            'untuk mengetahui estimasi kewajiban zakat.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 25),

          ...zakatList.map((item) {
            final title = item['title'] as String;

            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {
                    if (onSelectZakat != null) {
                      onSelectZakat!(title);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ZakatCalculatorPage(
                            jenis: title,
                          ),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFFE6EEE8),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5F3EA),
                                borderRadius: BorderRadius.circular(17),
                              ),
                              child: Icon(
                                item['icon'] as IconData,
                                color: primaryGreen,
                                size: 27,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF5EE),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item['tag'] as String,
                                style: const TextStyle(
                                  color: primaryGreen,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 17),
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['description'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'Mulai Hitung',
                              style: TextStyle(
                                color: primaryGreen,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 7),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: primaryGreen,
                              size: 17,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ==========================================
// HALAMAN KALKULATOR ZAKAT
// ==========================================

class ZakatCalculatorPage extends StatefulWidget {
  final String jenis;

  const ZakatCalculatorPage({
    super.key,
    required this.jenis,
  });

  @override
  State<ZakatCalculatorPage> createState() =>
      _ZakatCalculatorPageState();
}

class _ZakatCalculatorPageState
    extends State<ZakatCalculatorPage> {
  final TextEditingController penghasilanController =
      TextEditingController();

  final TextEditingController beratEmasController =
      TextEditingController();

  final TextEditingController hargaEmasController =
      TextEditingController();

  final TextEditingController hariFidyahController =
      TextEditingController();

  final TextEditingController tarifFidyahController =
      TextEditingController();

  bool sudahHaul = false;
  bool sudahHitung = false;
  bool isSaving = false;

  double hasilZakat = 0;
  String pesanHasil = '';

  double parseAngka(String value) {
    return double.tryParse(
          value.trim().replaceAll('.', '').replaceAll(',', '.'),
        ) ??
        0;
  }

  Future<void> hitungZakat() async {
    if (isSaving) return;

    double hasil = 0;
    String pesan = '';

    if (widget.jenis == 'Zakat Penghasilan') {
      final penghasilan = parseAngka(
        penghasilanController.text,
      );

      if (penghasilan <= 0) {
        tampilkanPesan('Masukkan penghasilan yang valid.');
        return;
      }

      // Estimasi zakat penghasilan sebesar 2,5%.
      hasil = penghasilan * 0.025;
      pesan = 'Estimasi zakat penghasilan 2,5%.';
    }

    else if (widget.jenis == 'Zakat Emas') {
      final berat = parseAngka(beratEmasController.text);
      final harga = parseAngka(hargaEmasController.text);

      if (berat <= 0 || harga <= 0) {
        tampilkanPesan('Masukkan berat dan harga emas.');
        return;
      }

      if (berat < 85) {
        tampilkanPesan(
          'Emas belum mencapai nisab 85 gram.',
        );
        return;
      }

      if (!sudahHaul) {
        tampilkanPesan(
          'Pastikan emas sudah dimiliki selama satu tahun hijriah.',
        );
        return;
      }

      hasil = berat * harga * 0.025;
      pesan = 'Zakat emas sebesar 2,5%.';
    }

    else if (widget.jenis == 'Fidyah') {
      final hari = parseAngka(hariFidyahController.text);
      final tarif = parseAngka(tarifFidyahController.text);

      if (hari <= 0 || tarif <= 0) {
        tampilkanPesan(
          'Masukkan jumlah hari dan tarif fidyah.',
        );
        return;
      }

      hasil = hari * tarif;
      pesan = 'Total fidyah untuk $hari hari.';
    }

    setState(() {
      hasilZakat = hasil;
      pesanHasil = pesan;
      sudahHitung = true;
      isSaving = true;
    });

    try {
      // SIMPAN HASIL OTOMATIS KE RIWAYAT
      await RiwayatStorage.simpanRiwayat(
        jenis: widget.jenis,
        hasil: formatRupiah(hasil),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hasil berhasil disimpan ke riwayat!'),
          backgroundColor: primaryGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan riwayat: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            onChanged: (_) {
              if (sudahHitung) {
                setState(() {
                  sudahHitung = false;
                });
              }
            },
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFE6EEE8),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFE6EEE8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    penghasilanController.dispose();
    beratEmasController.dispose();
    hargaEmasController.dispose();
    hariFidyahController.dispose();
    tarifFidyahController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: Text(
          widget.jenis,
          style: const TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.history_rounded,
              color: darkGreen,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RiwayatPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          if (widget.jenis == 'Zakat Penghasilan') ...[
            inputField(
              label: 'Penghasilan Bulanan (Rp)',
              hint: 'Contoh: 5000000',
              controller: penghasilanController,
            ),
            const Text(
              'Perhitungan menggunakan estimasi tarif 2,5%. '
              'Pastikan penghasilan memenuhi ketentuan nisab.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],

          if (widget.jenis == 'Zakat Emas') ...[
            inputField(
              label: 'Berat Emas (Gram)',
              hint: 'Contoh: 100',
              controller: beratEmasController,
            ),
            inputField(
              label: 'Harga Emas per Gram (Rp)',
              hint: 'Contoh: 1500000',
              controller: hargaEmasController,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: primaryGreen,
              value: sudahHaul,
              onChanged: (value) {
                setState(() {
                  sudahHaul = value ?? false;
                });
              },
              title: const Text(
                'Emas sudah dimiliki selama satu tahun hijriah',
                style: TextStyle(fontSize: 12),
              ),
            ),
            const Text(
              'Perhitungan menggunakan nisab 85 gram dan tarif 2,5%.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],

          if (widget.jenis == 'Fidyah') ...[
            inputField(
              label: 'Jumlah Hari Puasa',
              hint: 'Contoh: 5',
              controller: hariFidyahController,
            ),
            inputField(
              label: 'Tarif Fidyah per Hari (Rp)',
              hint: 'Contoh: 30000',
              controller: tarifFidyahController,
            ),
            const Text(
              'Masukkan tarif fidyah sesuai ketentuan setempat.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 25),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: isSaving ? null : hitungZakat,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: isSaving
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text(
                      'Hitung Zakat',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),

          if (sudahHitung) ...[
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE6EEE8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hasil Perhitungan',
                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    formatRupiah(hasilZakat),
                    style: const TextStyle(
                      color: primaryGreen,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pesanHasil,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: primaryGreen,
                        size: 17,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'Tersimpan ke riwayat',
                        style: TextStyle(
                          color: primaryGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ==========================================
// HALAMAN RIWAYAT ZAKAT
// ==========================================

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<Map<String, dynamic>> riwayat = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRiwayat();
  }

  Future<void> loadRiwayat() async {
    final data = await RiwayatStorage.ambilRiwayat();

    if (!mounted) return;

    setState(() {
      riwayat = data;
      loading = false;
    });
  }

  String formatTanggal(String tanggal) {
    final date = DateTime.tryParse(tanggal)?.toLocal();

    if (date == null) return '-';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> hapusItem(int index) async {
    await RiwayatStorage.hapusRiwayat(index);
    await loadRiwayat();
  }

  Future<void> konfirmasiHapusSemua() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Riwayat?'),
        content: const Text(
          'Semua data riwayat perhitungan akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await RiwayatStorage.hapusSemua();
      await loadRiwayat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: const Text(
          'Riwayat Zakat',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (riwayat.isNotEmpty)
            IconButton(
              onPressed: konfirmasiHapusSemua,
              icon: const Icon(
                Icons.delete_sweep_rounded,
                color: Colors.red,
              ),
            ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryGreen,
              ),
            )
          : riwayat.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 65,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum Ada Riwayat',
                        style: TextStyle(
                          color: darkGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Hasil perhitunganmu akan muncul di sini.',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: primaryGreen,
                  onRefresh: loadRiwayat,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: riwayat.length,
                    itemBuilder: (context, index) {
                      final item = riwayat[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFE6EEE8),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5F3EA),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.receipt_long_rounded,
                                color: primaryGreen,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['jenis'] ?? '-',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: darkGreen,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    formatTanggal(
                                      item['tanggal'] ?? '',
                                    ),
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    item['hasil'] ?? '-',
                                    style: const TextStyle(
                                      color: primaryGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => hapusItem(index),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
