import 'package:flutter/material.dart';
import 'hafalan_screen.dart'; // Tambahkan baris ini
import 'jadwal_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Ini adalah daftar halaman sementara untuk masing-masing tab
  static const List<Widget> _widgetOptions = <Widget>[
    JadwalScreen(), // <--- Ubah bagian ini
    Center(child: Text('Halaman Tracker Kalori', style: TextStyle(fontSize: 24))),
    HafalanScreen(), // <--- Ubah bagian ini
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DeZire', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: 'Jadwal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: 'Kalori',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            label: 'Hafalan',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        onTap: _onItemTapped,
      ),
    );
  }
}