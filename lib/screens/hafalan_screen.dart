import 'package:flutter/material.dart';

class HafalanScreen extends StatefulWidget {
  const HafalanScreen({super.key});

  @override
  State<HafalanScreen> createState() => _HafalanScreenState();
}

class _HafalanScreenState extends State<HafalanScreen> {
  // Data sementara
  List<Map<String, dynamic>> surahJuz30 = [
    {"no": 78, "name": "An-Naba'", "ayat": 40, "isCompleted": false},
    {"no": 79, "name": "An-Nazi'at", "ayat": 46, "isCompleted": false},
    {"no": 80, "name": "'Abasa", "ayat": 42, "isCompleted": false},
    {"no": 81, "name": "At-Takwir", "ayat": 29, "isCompleted": false},
    {"no": 82, "name": "Al-Infitar", "ayat": 19, "isCompleted": false},
  ];

  // Fungsi untuk memunculkan Pop-Up Jadwal
  void _tampilkanPopUpJadwal(BuildContext context, String namaSurah) {
    String hariTerpilih = "Senin";
    TimeOfDay waktuTerpilih = TimeOfDay.now();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Jadwalkan Hafalan\nSurah $namaSurah",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  const Text("Pilih Hari:", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  // Pilihan Hari
                  Wrap(
                    spacing: 8.0,
                    children: ["Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu"]
                        .map((hari) => ChoiceChip(
                              label: Text(hari),
                              selected: hariTerpilih == hari,
                              selectedColor: Colors.teal.withOpacity(0.3),
                              onSelected: (selected) {
                                setModalState(() {
                                  hariTerpilih = hari;
                                });
                              },
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  // Pilihan Waktu
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Pilih Jam:", style: TextStyle(fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.access_time),
                        label: Text(waktuTerpilih.format(context)),
                        onPressed: () async {
                          final TimeOfDay? waktuBaru = await showTimePicker(
                            context: context,
                            initialTime: waktuTerpilih,
                          );
                          if (waktuBaru != null) {
                            setModalState(() {
                              waktuTerpilih = waktuBaru;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Tombol Simpan
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        // TODO: Nanti kita masukkan kode simpan ke Firebase (Koleksi Schedules) di sini
                        Navigator.pop(context); // Tutup pop-up
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Jadwal $namaSurah diatur untuk $hariTerpilih jam ${waktuTerpilih.format(context)}")),
                        );
                      },
                      child: const Text("Simpan ke Jadwal", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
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
      backgroundColor: Colors.grey[100], // Latar belakang abu-abu terang agar kartu menonjol
      body: ListView.builder(
        padding: const EdgeInsets.all(16), // Jarak dari tepi layar
        itemCount: surahJuz30.length,
        itemBuilder: (context, index) {
          final surah = surahJuz30[index];
          
          return Container(
            margin: const EdgeInsets.only(bottom: 16), // Jarak antar kartu
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16), // Sudut membulat modern
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05), // Bayangan sangat halus
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: surah["isCompleted"] ? Colors.green.withOpacity(0.2) : Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    surah["no"].toString(),
                    style: TextStyle(
                      color: surah["isCompleted"] ? Colors.green : Colors.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              title: Text(
                surah["name"],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  decoration: surah["isCompleted"] ? TextDecoration.lineThrough : null,
                  color: surah["isCompleted"] ? Colors.grey : Colors.black87,
                ),
              ),
              subtitle: Text("${surah["ayat"]} Ayat", style: TextStyle(color: Colors.grey[600])),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tombol Jadwalkan (Kalender)
                  IconButton(
                    icon: const Icon(Icons.calendar_month_outlined, color: Colors.teal),
                    tooltip: "Jadwalkan Hafalan",
                    onPressed: () {
                      _tampilkanPopUpJadwal(context, surah["name"]);
                    },
                  ),
                  // Checkbox Selesai
                  Checkbox(
                    value: surah["isCompleted"],
                    activeColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), // Checkbox kotak modern
                    onChanged: (bool? value) {
                      setState(() {
                        surah["isCompleted"] = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}