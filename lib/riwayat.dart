
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mengambil semua riwayat perhitungan
Future<List<Map<String, dynamic>>> getRiwayat() async {
  final prefs = await SharedPreferences.getInstance();

  final data = prefs.getStringList('riwayat_zakat') ?? [];

  return data.map((item) {
    return Map<String, dynamic>.from(jsonDecode(item));
  }).toList();
}

// Menyimpan riwayat secara otomatis
Future<void> simpanRiwayat({
  required String jenis,
  required String hasil,
}) async {
  final prefs = await SharedPreferences.getInstance();

  final data = prefs.getStringList('riwayat_zakat') ?? [];

  final riwayatBaru = {
    'jenis': jenis,
    'hasil': hasil,
    'tanggal': DateTime.now().toIso8601String(),
  };

  data.insert(0, jsonEncode(riwayatBaru));

  await prefs.setStringList('riwayat_zakat', data);
}

// Menghapus satu riwayat
Future<void> hapusRiwayat(int index) async {
  final prefs = await SharedPreferences.getInstance();

  final data = prefs.getStringList('riwayat_zakat') ?? [];

  if (index >= 0 && index < data.length) {
    data.removeAt(index);
    await prefs.setStringList('riwayat_zakat', data);
  }
}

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
    loadData();
  }

  Future<void> loadData() async {
    final data = await getRiwayat();

    if (!mounted) return;

    setState(() {
      riwayat = data;
      loading = false;
    });
  }

  String formatTanggal(String tanggal) {
    final date = DateTime.parse(tanggal);

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> hapusItem(int index) async {
    await hapusRiwayat(index);
    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: const Text(
          'Riwayat',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF174D38),
          ),
        ),
        backgroundColor: const Color(0xFFF7F9F7),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFF174D38),
        ),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF198754),
              ),
            )
          : riwayat.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 65,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum Ada Riwayat',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF174D38),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Hasil perhitungan zakat akan muncul di sini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: riwayat.length,
                    itemBuilder: (context, index) {
                      final item = riwayat[index];

                      return Card(
                        color: Colors.white,
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5F3EB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.calculate_outlined,
                              color: Color(0xFF198754),
                            ),
                          ),
                          title: Text(
                            item['jenis'] ?? 'Perhitungan Zakat',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF174D38),
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Hasil: ${item['hasil']}'),
                                const SizedBox(height: 4),
                                Text(
                                  formatTanggal(item['tanggal']),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () => hapusItem(index),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
