import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/task.dart';

class AddTaskPage extends StatefulWidget {
  final String category;

  const AddTaskPage({
    super.key,
    required this.category,
  });

  @override
  State<AddTaskPage> createState() =>
      _AddTaskPageState();
}

class _AddTaskPageState
    extends State<AddTaskPage> {

  final titleController =
      TextEditingController();

  final descriptionController =
      TextEditingController();

  DateTime? selectedDate;

  Future<void> pickDate() async {

    final picked =
        await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );

    if (picked != null) {

      setState(() {
        selectedDate = picked;
      });

    }
  }

  Future<void> saveTask() async {

    try {
    print('MASUK saveTask');

    if (selectedDate == null ||
        titleController.text.isEmpty ||
        descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field wajib diisi'),
        ),
      );
      return;
    }

    final task = Task(
      title: titleController.text,
      description: descriptionController.text,
      dueDate: selectedDate!.toIso8601String(),
      category: widget.category,
    );

    print('MAU INSERT: ${task.toMap()}');

    await DatabaseHelper.instance.insertTask(task);

    print('INSERT BERHASIL');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tugas berhasil disimpan'),
      ),
    );

    Navigator.pop(context);
  } catch (e) {
    print('ERROR SAVE TASK: $e');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error: $e'),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {

    final isImportant =
        widget.category == 'penting';

    final mainColor = isImportant
        ? const Color(0xFFFF5A4E)
        : const Color(0xFF1DB56C);

    final softColor = isImportant
        ? const Color(0xFFFFF0EE)
        : const Color(0xFFEAF8F0);

    final title = isImportant
        ? 'Tambah Tugas Penting'
        : 'Tambah Tugas Biasa';

    final subtitle = isImportant
        ? 'Tugas dengan prioritas tinggi\nyang perlu perhatian segera.'
        : 'Tugas rutin yang mendukung\nproduktivitas harianmu.';

    final tips = isImportant
        ? 'Fokus pada hal penting terlebih dahulu\nuntuk hasil yang maksimal.'
        : 'Konsistensi dalam hal kecil\nmembawa perubahan besar.';

    return Scaffold(
      backgroundColor:
          const Color(0xFFFFFBFB),

      body: SafeArea(
        child: Stack(
          children: [

            Positioned(
              top: -100,
              right: -90,

              child: Container(
                width: 250,
                height: 250,

                decoration: BoxDecoration(
                  color: mainColor
                      .withOpacity(0.08),

                  shape: BoxShape.circle,
                ),
              ),
            ),

            SingleChildScrollView(
              padding:
                  const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    icon: const Icon(
                      Icons.arrow_back_ios,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    width: 58,
                    height: 58,

                    decoration: BoxDecoration(
                      color: mainColor,

                      borderRadius:
                          BorderRadius
                              .circular(18),

                      boxShadow: [
                        BoxShadow(
                          color: mainColor
                              .withOpacity(
                                  0.30),

                          blurRadius: 14,
                          offset:
                              const Offset(
                                  0, 8),
                        ),
                      ],
                    ),

                    child: Icon(
                      isImportant
                          ? Icons
                              .priority_high
                          : Icons.check,

                      color: Colors.white,
                      size: 32,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    title,

                    style:
                        TextStyle(
                      fontSize: 28,
                      fontWeight:
                          FontWeight.bold,

                      color: isImportant
                          ? const Color(
                              0xFF1D1D1D)
                          : const Color(
                              0xFF127C56),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    subtitle,

                    style:
                        const TextStyle(
                      fontSize: 15,
                      color: Colors.grey,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 28),

                  Container(
                    padding:
                        const EdgeInsets
                            .all(18),

                    decoration:
                        BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                          BorderRadius
                              .circular(20),

                      boxShadow: [
                        BoxShadow(
                          color: Colors
                              .black
                              .withOpacity(
                                  0.05),

                          blurRadius: 12,
                          offset:
                              const Offset(
                                  0, 4),
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        const Text(
                          'Tanggal Jatuh Tempo',

                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(
                            height: 8),

                        InkWell(
                          onTap: pickDate,

                          child: Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal:
                                  14,
                              vertical: 15,
                            ),

                            decoration:
                                BoxDecoration(
                              border:
                                  Border.all(
                                color:
                                    const Color(
                                  0xFFE4E7EB,
                                ),
                              ),

                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          12),
                            ),

                            child: Row(
                              children: [

                                const Icon(
                                  Icons
                                      .calendar_today_outlined,

                                  size: 18,
                                  color:
                                      Colors
                                          .blueGrey,
                                ),

                                const SizedBox(
                                    width:
                                        12),

                                Expanded(
                                  child:
                                      Text(
                                    selectedDate ==
                                            null
                                        ? 'Pilih tanggal'
                                        : DateFormat(
                                            'dd MMM yyyy',
                                          ).format(
                                            selectedDate!,
                                          ),

                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight
                                              .w500,
                                    ),
                                  ),
                                ),

                                const Icon(
                                  Icons
                                      .chevron_right,

                                  color:
                                      Colors
                                          .grey,
                                ),

                              ],
                            ),
                          ),
                        ),

                        const SizedBox(
                            height: 22),

                        const Text(
                          'Judul Tugas',

                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(
                            height: 8),

                        TextField(
                          controller:
                              titleController,

                          decoration:
                              InputDecoration(
                            hintText:
                                isImportant
                                    ? 'Contoh: Submit laporan'
                                    : 'Contoh: Beli buah',

                            border:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          12),
                            ),

                            enabledBorder:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          12),

                              borderSide:
                                  const BorderSide(
                                color:
                                    Color(
                                  0xFFE4E7EB,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                            height: 22),

                        const Text(
                          'Deskripsi',

                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(
                            height: 8),

                        TextField(
                          controller:
                              descriptionController,

                          maxLines: 5,
                          maxLength: 200,

                          decoration:
                              InputDecoration(
                            hintText:
                                isImportant
                                    ? 'Jelaskan tugas penting ini...'
                                    : 'Jelaskan tugas biasa ini...',

                            border:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          12),
                            ),

                            enabledBorder:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          12),

                              borderSide:
                                  const BorderSide(
                                color:
                                    Color(
                                  0xFFE4E7EB,
                                ),
                              ),
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,

                    padding:
                        const EdgeInsets
                            .all(16),

                    decoration:
                        BoxDecoration(
                      color: softColor,

                      borderRadius:
                          BorderRadius
                              .circular(16),
                    ),

                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        Icon(
                          Icons.star,
                          color: mainColor,
                        ),

                        const SizedBox(
                            width: 10),

                        Expanded(
                          child: Text(
                            'Tips\n$tips',

                            style:
                                TextStyle(
                              color:
                                  isImportant
                                      ? const Color(
                                          0xFFB64A41)
                                      : const Color(
                                          0xFF1A7B57),

                              fontWeight:
                                  FontWeight
                                      .w500,

                              height: 1.4,
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 58,

                    child: ElevatedButton(
                      onPressed: saveTask,

                      style:
                          ElevatedButton
                              .styleFrom(
                        backgroundColor:
                            mainColor,

                        foregroundColor:
                            Colors.white,

                        elevation: 8,

                        shadowColor:
                            mainColor
                                .withOpacity(
                                    0.35),

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      16),
                        ),
                      ),

                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        children: [

                          Text(
                            isImportant
                                ? 'Simpan Tugas Penting'
                                : 'Simpan Tugas Biasa',

                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight
                                      .bold,
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(
                              width: 12),

                          const Icon(
                            Icons
                                .check_circle_outline,
                          ),

                        ],
                      ),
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