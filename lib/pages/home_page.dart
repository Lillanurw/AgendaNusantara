import 'dart:io';

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import 'add_task_page.dart';
import 'login_page.dart';
import 'setting_page.dart';
import 'task_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() =>
      _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int doneCount = 0;
  int undoneCount = 0;

  String username = 'User';
  File? profileImage;

  List<int> weeklyData = [
    0,
    0,
    0,
    0,
    0,
    0,
    0,
  ];

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    final done =
        await DatabaseHelper.instance.countDoneTasks();

    final undone =
        await DatabaseHelper.instance.countUndoneTasks();

    final weekly =
        await DatabaseHelper.instance.getCompletedTasksThisWeek();

    final savedUsername =
        await DatabaseHelper.instance.getUsername();

    final photoPath =
        await DatabaseHelper.instance.getPhotoPath();

    File? savedPhoto;

    if (photoPath != null && photoPath.isNotEmpty) {
      final file = File(photoPath);

      if (await file.exists()) {
        savedPhoto = file;
      }
    }

    if (!mounted) return; //memberhentikan kode ketika halaman berubah atau tidak aktif, agar tidak terjadi error ketika melakukan setState pada halaman yang sudah tidak aktif

    setState(() { //fungsi dari stateful widget untuk memberitahu flutter bahwa ada perubahan data yang memerlukan pembaruan tampilan UI
      doneCount = done;
      undoneCount = undone;
      weeklyData = weekly;
      username = savedUsername;
      profileImage = savedPhoto;
    });
  }

  String todayText() {
    final now = DateTime.now();

    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  Widget statisticCard({
    required String title,
    required int value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Tugas',
              style: TextStyle(
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget quickMenu({
    required IconData icon,
    required Color color,
    required String label,
    required Widget page,
  }) {
    return InkWell( // widget yang memberikan efek sentuhan ketika di tap, digunakan untuk membuat elemen yang bisa di klik
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute( // untuk berpindah halaman dengan animasi default dari flutter
            builder: (_) => page,
          ),
        );

        loadDashboard();    // memuat ulang data dashboard ketika kembali dari halaman yang dituju, agar data yang ditampilkan selalu terbaru setelah melakukan perubahan pada halaman tersebut
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.045),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.14),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget chartBar({
    required int value,
    required String label,
    required int maxValue,
    required bool isToday,
  }) {
    final double barHeight = value == 0
        ? 8 // tinggi minimum untuk nilai 0 agar tetap terlihat
        : 24 + ((value / maxValue) * 82);     // menghitung tinggi bar berdasarkan nilai, dengan tambahan 8 untuk memberikan tinggi minimum pada nilai 0, dan maksimum 110 untuk nilai yang sama dengan maxValue

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Tooltip(
          message: '$value tugas selesai',
          child: Container(
            width: 24,
            height: barHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isToday
                    ? const [
                        Color(0xFF36D4AA),
                        Color(0xFF078D7F),
                      ]
                    : const [
                        Color(0xFF45C9A7),
                        Color(0xFF139B8A),
                      ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                if (isToday)
                  BoxShadow(
                    color: const Color(0xFF0C9C8A).withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
            color: isToday
                ? const Color(0xFF0C9C8A)
                : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  Widget progressChart() {
    final labels = [
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Min',
    ];

    int maxValue = 1;

    for (final value in weeklyData) {
      if (value > maxValue) {
        maxValue = value;
      }
    }

    final todayIndex = DateTime.now().weekday - 1;
    final middleValue = (maxValue / 2).ceil();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Expanded(
                child: Text(
                  'Tugas Selesai / Hari',
                  style: TextStyle(
                    color: Color(0xFF334155),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                'Minggu ini',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(
                              height: 1,
                              color: const Color(0xFFE5E7EB),
                            ),
                            Container(
                              height: 1,
                              color: const Color(0xFFE5E7EB),
                            ),
                            Container(
                              height: 1,
                              color: const Color(0xFFE5E7EB),
                            ),
                          ],
                        ),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(
                          7,
                          (index) {
                            return chartBar(
                              value: weeklyData[index],
                              label: labels[index],
                              maxValue: maxValue,
                              isToday: index == todayIndex,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                SizedBox(
                  height: 132,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$maxValue',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '$middleValue',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                      const Text(
                        '0',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Grafik dihitung dari tugas yang dicentang selesai.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FA),
        elevation: 0,
        title: const Text(
          'Beranda',
          style: TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginPage(),
                ),
              );
            },
            icon: const Icon(
              Icons.logout,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, $username! 👋',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          todayText(),
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),

                  CircleAvatar(
                    radius: 30,
                    backgroundColor:
                        const Color(0xFF4DD4B0),
                    backgroundImage: profileImage != null
                        ? FileImage(profileImage!)
                        : null,
                    child: profileImage == null
                        ? const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 32,
                          )
                        : null,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  statisticCard(
                    title: 'Tugas Selesai',
                    value: doneCount,
                    color: const Color(0xFF0C9C8A),
                  ),
                  const SizedBox(width: 14),
                  statisticCard(
                    title: 'Belum Selesai',
                    value: undoneCount,
                    color: const Color(0xFFFF5A4E),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              progressChart(),

              const SizedBox(height: 28),

              const Text(
                'Aksi Cepat',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),

              const SizedBox(height: 16),

              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.72,
                children: [
                  quickMenu(
                    icon: Icons.priority_high,
                    color: const Color(0xFFFF5A4E),
                    label: 'Tambah\nPenting',
                    page: const AddTaskPage(
                      category: 'penting',
                    ),
                  ),
                  quickMenu(
                    icon: Icons.add,
                    color: const Color(0xFF16A86F),
                    label: 'Tambah\nBiasa',
                    page: const AddTaskPage(
                      category: 'biasa',
                    ),
                  ),
                  quickMenu(
                    icon: Icons.list,
                    color: const Color(0xFF0C9C8A),
                    label: 'Daftar\nTugas',
                    page: const TaskListPage(),
                  ),
                  quickMenu(
                    icon: Icons.settings,
                    color: Colors.blueGrey,
                    label: 'Pengaturan',
                    page: const SettingsPage(),
                  ),
                ],
              ),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}