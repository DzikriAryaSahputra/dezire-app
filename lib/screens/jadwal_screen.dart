import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  late DateTime tanggalTerpilih;
  late List<DateTime> daftarTanggal;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    DateTime hariIni = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    tanggalTerpilih = hariIni;
    daftarTanggal = List.generate(61, (index) => hariIni.subtract(Duration(days: 30 - index)));
    _scrollController = ScrollController(initialScrollOffset: 30 * 77.0);
  }

  String _getNamaBulan(int month) {
    const bulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return bulan[month - 1];
  }

  String _getNamaHariSingkat(int weekday) {
    const hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return hari[weekday - 1];
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case "Fisik": return Icons.fitness_center;
      case "Spiritual": return Icons.menu_book;
      case "Produktivitas": return Icons.computer;
      default: return Icons.task_alt;
    }
  }

  Future<void> _pilihTanggalDariKalender(BuildContext context) async {
    final DateTime? tanggalBaru = await showDatePicker(
      context: context,
      initialDate: tanggalTerpilih,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.teal),
          ),
          child: child!,
        );
      },
    );

    if (tanggalBaru != null && tanggalBaru != tanggalTerpilih) {
      setState(() {
        tanggalTerpilih = tanggalBaru;
        daftarTanggal = List.generate(61, (index) => tanggalBaru.subtract(Duration(days: 30 - index)));
        _scrollController.jumpTo(30 * 77.0);
      });
    }
  }

  // --- FORM TAMBAH JADWAL DIPERBARUI ---
  void _tampilkanFormTambahJadwal() {
    TextEditingController judulController = TextEditingController();
    TimeOfDay waktuTerpilih = TimeOfDay.now();
    String tipeTerpilih = "Produktivitas";
    // Variabel baru untuk menampung tanggal di dalam form
    DateTime tanggalForm = tanggalTerpilih; 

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
                  const Text("Tambah Jadwal Baru", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: judulController,
                    decoration: InputDecoration(
                      labelText: "Nama Kegiatan",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: tipeTerpilih,
                    decoration: InputDecoration(
                      labelText: "Kategori",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: ["Fisik", "Spiritual", "Produktivitas"].map((String value) {
                      return DropdownMenuItem<String>(value: value, child: Text(value));
                    }).toList(),
                    onChanged: (newValue) {
                      setModalState(() => tipeTerpilih = newValue!);
                    },
                  ),
                  const SizedBox(height: 16),

                  // TAMPILAN PILIH TANGGAL (BARU)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Tanggal:", style: TextStyle(fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text("${tanggalForm.day}/${tanggalForm.month}/${tanggalForm.year}"),
                        onPressed: () async {
                          final DateTime? tanggalBaru = await showDatePicker(
                            context: context, 
                            initialDate: tanggalForm,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (tanggalBaru != null) setModalState(() => tanggalForm = tanggalBaru);
                        },
                      ),
                    ],
                  ),
                  
                  // TAMPILAN PILIH JAM
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Jam:", style: TextStyle(fontWeight: FontWeight.bold)),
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
                        if (judulController.text.isEmpty) return;

                        // Menggunakan tanggalForm dari pilihan user, BUKAN tanggal layar
                        String formatTanggal = "${tanggalForm.year}-${tanggalForm.month.toString().padLeft(2, '0')}-${tanggalForm.day.toString().padLeft(2, '0')}";
                        String jam = waktuTerpilih.hour.toString().padLeft(2, '0');
                        String menit = waktuTerpilih.minute.toString().padLeft(2, '0');
                        String formatWaktu = "$jam:$menit";

                        await FirebaseFirestore.instance.collection('schedules').add({
                          "title": judulController.text,
                          "time": formatWaktu,
                          "type": tipeTerpilih,
                          "date": formatTanggal,
                          "isCompleted": false,
                          "createdAt": FieldValue.serverTimestamp(),
                        });

                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text("Simpan Jadwal", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
    String formatTanggalCari = "${tanggalTerpilih.year}-${tanggalTerpilih.month.toString().padLeft(2, '0')}-${tanggalTerpilih.day.toString().padLeft(2, '0')}";

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Jadwal Anda", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
            Text("${_getNamaBulan(tanggalTerpilih.month)} ${tanggalTerpilih.year}", style: const TextStyle(color: Colors.teal, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_month, color: Colors.teal), onPressed: () => _pilihTanggalDariKalender(context)),
          IconButton(icon: const Icon(Icons.add_circle, color: Colors.teal, size: 32), onPressed: _tampilkanFormTambahJadwal),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 85,
            margin: const EdgeInsets.only(top: 10, bottom: 10),
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: daftarTanggal.length,
              itemBuilder: (context, index) {
                final tanggalBulanIni = daftarTanggal[index];
                final isSelected = tanggalBulanIni.year == tanggalTerpilih.year && 
                                   tanggalBulanIni.month == tanggalTerpilih.month && 
                                   tanggalBulanIni.day == tanggalTerpilih.day;
                final isHariIniNyata = tanggalBulanIni.year == DateTime.now().year && 
                                       tanggalBulanIni.month == DateTime.now().month && 
                                       tanggalBulanIni.day == DateTime.now().day;

                return GestureDetector(
                  onTap: () => setState(() => tanggalTerpilih = tanggalBulanIni),
                  child: Container(
                    width: 65,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.teal : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: isHariIniNyata && !isSelected ? Border.all(color: Colors.teal, width: 2) : null,
                      boxShadow: [
                        if (!isSelected) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_getNamaHariSingkat(tanggalBulanIni.weekday), style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey[600], fontWeight: FontWeight.w500, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(tanggalBulanIni.day.toString(), style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 20)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('schedules')
                  .where('date', isEqualTo: formatTanggalCari)
                  // HAPUS .orderBy('time') DISINI! Kita pindahkan logikanya ke bawah.
                  .snapshots(),
              builder: (context, snapshot) {
                // Tambahkan penangkap error agar jika gagal kita tahu sebabnya
                if (snapshot.hasError) {
                  return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.teal));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text("Tidak ada jadwal untuk tanggal ini.\nWaktunya bersantai!", 
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16)),
                  );
                }

                // PENGURUTAN JAM DILAKUKAN DI SINI (Di Aplikasi, bukan di Firebase)
                final jadwalList = snapshot.data!.docs.toList();
                jadwalList.sort((a, b) {
                  return a['time'].toString().compareTo(b['time'].toString());
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: jadwalList.length,
                  itemBuilder: (context, index) {
                    var jadwal = jadwalList[index].data() as Map<String, dynamic>;
                    String jadwalId = jadwalList[index].id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                  child: Icon(_getIconForType(jadwal["type"]), color: Colors.teal),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        jadwal["title"],
                                        style: TextStyle(
                                          fontSize: 18, fontWeight: FontWeight.bold,
                                          decoration: jadwal["isCompleted"] ? TextDecoration.lineThrough : null,
                                          color: jadwal["isCompleted"] ? Colors.grey : Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.access_time, size: 14, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(jadwal["time"], style: const TextStyle(color: Colors.grey)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  onPressed: () {
                                    FirebaseFirestore.instance.collection('schedules').doc(jadwalId).delete();
                                  },
                                )
                              ],
                            ),
                            const SizedBox(height: 16),
                            Divider(color: Colors.grey[200], thickness: 1),
                            const SizedBox(height: 8),

                            jadwal["isCompleted"]
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.check_circle, color: Colors.green),
                                      const SizedBox(width: 8),
                                      const Text("Tugas Selesai", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                    ],
                                  )
                                : SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.teal, side: const BorderSide(color: Colors.teal),
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      icon: const Icon(Icons.camera_alt),
                                      label: const Text("Kirim Bukti Selesai", style: TextStyle(fontWeight: FontWeight.bold)),
                                      onPressed: () async {
                                        await FirebaseFirestore.instance.collection('schedules').doc(jadwalId).update({
                                          "isCompleted": true
                                        });
                                      },
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}