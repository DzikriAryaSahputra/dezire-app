import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HafalanScreen extends StatefulWidget {
  const HafalanScreen({super.key});

  @override
  State<HafalanScreen> createState() => _HafalanScreenState();
}

class _HafalanScreenState extends State<HafalanScreen> {
  // Master data Surah Juz 30 (Saya masukkan 10 surah pertama sebagai contoh)
  // Anda bisa menambahkan sisanya nanti sampai An-Nas!
  final List<Map<String, dynamic>> masterSurah = [
    {"no": 78, "name": "An-Naba'", "ayat": 40},
    {"no": 79, "name": "An-Nazi'at", "ayat": 46},
    {"no": 80, "name": "'Abasa", "ayat": 42},
    {"no": 81, "name": "At-Takwir", "ayat": 29},
    {"no": 82, "name": "Al-Infitar", "ayat": 19},
    {"no": 83, "name": "Al-Mutaffifin", "ayat": 36},
    {"no": 84, "name": "Al-Insyiqaq", "ayat": 25},
    {"no": 85, "name": "Al-Buruj", "ayat": 22},
    {"no": 86, "name": "At-Tariq", "ayat": 17},
    {"no": 87, "name": "Al-A'la", "ayat": 19},
  ];

  // --- POP-UP JADWAL YANG TERHUBUNG KE FIRESTORE ---
  void _tampilkanPopUpJadwal(BuildContext context, String namaSurah) {
    DateTime tanggalForm = DateTime.now();
    TimeOfDay waktuTerpilih = TimeOfDay.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24, right: 24, top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Jadwalkan Hafalan\nSurah $namaSurah", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // PILIH TANGGAL (Diubah agar formatnya persis dengan Halaman Jadwal)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Pilih Tanggal:", style: TextStyle(fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text("${tanggalForm.day}/${tanggalForm.month}/${tanggalForm.year}"),
                        onPressed: () async {
                          final DateTime? tanggalBaru = await showDatePicker(
                            context: context,
                            initialDate: tanggalForm,
                            firstDate: DateTime.now(), // Tidak bisa jadwalkan di masa lalu
                            lastDate: DateTime(2030),
                          );
                          if (tanggalBaru != null) setModalState(() => tanggalForm = tanggalBaru);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // PILIH JAM
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Pilih Jam:", style: TextStyle(fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.access_time, size: 18),
                        label: Text(waktuTerpilih.format(context)),
                        onPressed: () async {
                          final TimeOfDay? waktuBaru = await showTimePicker(
                            context: context, initialTime: waktuTerpilih,
                          );
                          if (waktuBaru != null) setModalState(() => waktuTerpilih = waktuBaru);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // TOMBOL SIMPAN KE KOLEKSI 'schedules'
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        // Format data agar terbaca oleh Halaman Jadwal
                        String formatTanggal = "${tanggalForm.year}-${tanggalForm.month.toString().padLeft(2, '0')}-${tanggalForm.day.toString().padLeft(2, '0')}";
                        String jam = waktuTerpilih.hour.toString().padLeft(2, '0');
                        String menit = waktuTerpilih.minute.toString().padLeft(2, '0');
                        String formatWaktu = "$jam:$menit";

                        // Mengirim ke Firebase!
                        await FirebaseFirestore.instance.collection('schedules').add({
                          "title": "Hafalan Surah $namaSurah",
                          "time": formatWaktu,
                          "type": "Spiritual", // Ikon buku akan otomatis muncul
                          "date": formatTanggal,
                          "isCompleted": false,
                          "createdAt": FieldValue.serverTimestamp(),
                        });

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Jadwal $namaSurah berhasil ditambahkan!")),
                          );
                        }
                      },
                      child: const Text("Simpan ke Jadwal", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Hafalan Juz 30", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
            Text("Pantau progres hafalanmu", style: TextStyle(color: Colors.grey, fontSize: 14)),
          ],
        ),
      ),
      // MENGGUNAKAN STREAM BUILDER UNTUK SINKRONISASI FIRESTORE
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('hafalan_juz30').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.teal));
          }

          // Membuat map (kamus) untuk mengecek status per surah dari Firebase
          // Contoh isi map: { 78: true, 79: false }
          Map<int, bool> statusHafalan = {};
          if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
            for (var doc in snapshot.data!.docs) {
              var data = doc.data() as Map<String, dynamic>;
              statusHafalan[data['no']] = data['isCompleted'] ?? false;
            }
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: masterSurah.length,
            itemBuilder: (context, index) {
              final surah = masterSurah[index];
              int nomorSurah = surah["no"];
              
              // Cek apakah surah ini sudah selesai di database, jika belum ada anggap false
              bool isCompleted = statusHafalan[nomorSurah] ?? false;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    width: 45, height: 45,
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.green.withOpacity(0.2) : Colors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        nomorSurah.toString(),
                        style: TextStyle(
                          color: isCompleted ? Colors.green : Colors.teal,
                          fontWeight: FontWeight.bold, fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    surah["name"],
                    style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                      color: isCompleted ? Colors.grey : Colors.black87,
                    ),
                  ),
                  subtitle: Text("${surah["ayat"]} Ayat", style: TextStyle(color: Colors.grey[600])),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // TOMBOL JADWALKAN
                      IconButton(
                        icon: const Icon(Icons.calendar_month_outlined, color: Colors.teal),
                        tooltip: "Jadwalkan Hafalan",
                        onPressed: () => _tampilkanPopUpJadwal(context, surah["name"]),
                      ),
                      // CHECKBOX SINKRON KE FIRESTORE
                      Checkbox(
                        value: isCompleted,
                        activeColor: Colors.green,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        onChanged: (bool? value) async {
                          // Menyimpan/mengubah data langsung ke Firebase
                          await FirebaseFirestore.instance
                              .collection('hafalan_juz30')
                              .doc('surah_$nomorSurah') // ID Dokumen dibuat rapi: "surah_78"
                              .set({
                                "no": nomorSurah,
                                "name": surah["name"],
                                "isCompleted": value,
                              }, SetOptions(merge: true)); // merge: true agar data ditimpa
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}