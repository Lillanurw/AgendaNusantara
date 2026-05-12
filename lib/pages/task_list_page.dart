import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/task.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  List<Task> tasks = [];

  String selectedFilter = 'semua';

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    final result = await DatabaseHelper.instance.getAllTasks();

    setState(() {
      tasks = result;
    });
  }

  Future<void> toggleTask(Task task) async {
    final newStatus = task.isDone == 1 ? 0 : 1;

    await DatabaseHelper.instance.updateTaskStatus( 
      task.id!,
      newStatus,
    );

    await loadTasks();
  }

  List<Task> get filteredTasks {
    if (selectedFilter == 'penting') {
      return tasks.where((task) => task.category == 'penting').toList();
    }

    if (selectedFilter == 'biasa') {
      return tasks.where((task) => task.category == 'biasa').toList();
    }

    if (selectedFilter == 'selesai') {
      return tasks.where((task) => task.isDone == 1).toList();
    }

    return tasks;
  }

  bool isTodayOrPast(Task task) {
    final dueDate = DateTime.parse(task.dueDate);
    final today = DateTime.now();

    final taskDate = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    );

    final currentDate = DateTime(
      today.year,
      today.month,
      today.day,
    );

    return taskDate.isAtSameMomentAs(currentDate) ||
        taskDate.isBefore(currentDate);
  }

  String formatDate(String isoDate) {
    final date = DateTime.parse(isoDate);

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    final year = date.year;

    return '$day $month $year';
  }

  Widget filterButton({
    required String value,
    required String label,
    Color? dotColor,
  }) {
    final isActive = selectedFilter == value;

    return InkWell(
      onTap: () {
        setState(() {
          selectedFilter = value;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE4FAF5) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isActive ? const Color(0xFF0C9C8A) : Colors.blueGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget taskCard(Task task) {
    final isImportant = task.category == 'penting'; // menentukan apakah tugas termasuk kategori penting atau tidak berdasarkan nilai category pada objek task
    final isDone = task.isDone == 1;

    final mainColor = isImportant
        ? const Color(0xFFFF5A4E)
        : const Color(0xFF16A86F); // ternary operator untuk menentukan warna utama berdasarkan kategori tugas, jika penting maka warna merah, jika biasa maka warna hijau

    final softColor = isImportant
        ? const Color(0xFFFFEFED)  // warna latar belakang yang lebih lembut untuk kategori penting
        : const Color(0xFFEAF8F0);

    final categoryText = isImportant ? 'Penting' : 'Biasa';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          toggleTask(task);
        },
        borderRadius: BorderRadius.circular(18),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Checkbox(
                value: isDone,
                activeColor: const Color(0xFF0C9C8A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: (_) {
                  toggleTask(task);
                },
              ),
            ),

            const SizedBox(width: 8),

            Expanded( // widget yang mengambil sisa ruang yang tersedia dalam arah utama (horizontal) pada Row, sehingga teks tugas dapat menggunakan ruang yang cukup untuk ditampilkan dengan baik
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDone ? Colors.grey : const Color(0xFF1E293B),
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Text(
                        formatDate(task.dueDate),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blueGrey[400],
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(width: 8),

                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: mainColor,
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 8),

                      Text(
                        categoryText,
                        style: TextStyle(
                          fontSize: 12,
                          color: mainColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: mainColor.withOpacity(0.20),
                ),
              ),
              child: Text(
                categoryText,
                style: TextStyle(
                  color: mainColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 8),

            Icon(
              Icons.chevron_right,
              color: mainColor,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 10,
        bottom: 12,
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF42526E),
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget taskSection({ // widget untuk menampilkan setiap bagian tugas berdasarkan kategori, dengan judul bagian dan daftar tugas yang sesuai  
    required String title, 
    required List<Task> sectionTasks,
  }) {
    if (sectionTasks.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // menyelaraskan anak-anak dalam kolom ke awal (kiri), sehingga judul bagian dan kartu tugas akan sejajar ke kiri
      children: [
        sectionTitle(title),
        ...sectionTasks.map((task) => taskCard(task)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayTasks = filteredTasks.where(isTodayOrPast).toList(); // memfilter tugas yang jatuh tempo hari ini atau sebelumnya menggunakan fungsi isTodayOrPast, dan menyimpannya dalam daftar todayTasks

    final upcomingTasks = filteredTasks // memfilter tugas yang jatuh tempo setelah hari ini menggunakan fungsi isTodayOrPast, dan menyimpannya dalam daftar upcomingTasks
        .where((task) => !isTodayOrPast(task)) // menggunakan operator negasi untuk mendapatkan tugas yang tidak jatuh tempo hari ini atau sebelumnya, sehingga hanya tugas yang jatuh tempo setelah hari ini yang akan dimasukkan ke dalam daftar upcomingTasks
        .toList(); // mengubah hasil filter menjadi daftar (List) yang dapat digunakan untuk menampilkan tugas-tugas mendatang pada bagian "Mendatang" di halaman daftar tugas

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FA),
        elevation: 0,
        title: const Text(
          'Daftar Tugas',
          style: TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Color(0xFF111827),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.filter_alt_outlined),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  filterButton(
                    value: 'semua',
                    label: 'Semua',
                  ),
                  filterButton(
                    value: 'penting',
                    label: 'Penting',
                    dotColor: const Color(0xFFFF5A4E),
                  ),
                  filterButton(
                    value: 'biasa',
                    label: 'Biasa',
                    dotColor: const Color(0xFF16A86F),
                  ),
                  filterButton(
                    value: 'selesai',
                    label: 'Selesai',
                    dotColor: Colors.blueGrey,
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: filteredTasks.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada tugas',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadTasks,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      children: [
                        taskSection(
                          title: 'Hari Ini',
                          sectionTasks: todayTasks,
                        ),
                        taskSection(
                          title: 'Mendatang',
                          sectionTasks: upcomingTasks,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}