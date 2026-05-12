import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../database/database_helper.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  File? profileImage;

  String savedUsername = 'user';

  final usernameController = TextEditingController();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hideCurrentPassword = true;
  bool hideNewPassword = true;
  bool hideConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    usernameController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final username = await DatabaseHelper.instance.getUsername();
    final photoPath = await DatabaseHelper.instance.getPhotoPath();

    setState(() {
      savedUsername = username;
      usernameController.text = username;

      if (photoPath != null && photoPath.isNotEmpty) {
        profileImage = File(photoPath);
      }
    });
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        profileImage = File(pickedFile.path);
      });

      await DatabaseHelper.instance.updatePhotoPath(
        pickedFile.path,
      );
    }
  }

  Future<void> saveSettings() async {
    final newUsername = usernameController.text.trim();
    final currentPassword = currentPasswordController.text;
    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (newUsername.isEmpty) {
      showMessage('Username wajib diisi');
      return;
    }

    final isChangingPassword =
        currentPassword.isNotEmpty ||
        newPassword.isNotEmpty ||
        confirmPassword.isNotEmpty;

    if (isChangingPassword) {
      if (currentPassword.isEmpty ||
          newPassword.isEmpty ||
          confirmPassword.isEmpty) {
        showMessage('Semua field password wajib diisi');
        return;
      }

      if (newPassword != confirmPassword) {
        showMessage('Konfirmasi password baru tidak sama');
        return;
      }

      final isValid = await DatabaseHelper.instance.checkLogin(
        savedUsername,
        currentPassword,
      );

      if (!isValid) {
        showMessage('Password saat ini salah');
        return;
      }

      await DatabaseHelper.instance.updatePassword(newPassword);
    }

    await DatabaseHelper.instance.updateUsername(newUsername);

    setState(() {
      savedUsername = newUsername;
    });

    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();

    showMessage('Pengaturan berhasil disimpan');
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget passwordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFFE4E7EB),
          ),
        ),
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
          'Pengaturan',
          style: TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Color(0xFF111827),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PROFILE CARD
            Container(
              padding: const EdgeInsets.all(16),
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
              child: Row(
                children: [
                  GestureDetector(
                    onTap: pickImage,
                    child: CircleAvatar(
                      radius: 32,
                      backgroundColor: const Color(0xFFE4FAF5),
                      backgroundImage: profileImage != null
                          ? FileImage(profileImage!)
                          : null,
                      child: profileImage == null
                          ? const Icon(
                              Icons.camera_alt,
                              color: Color(0xFF0C9C8A),
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          savedUsername,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),

                        const SizedBox(height: 6),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE4FAF5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Pengguna Aktif',
                            style: TextStyle(
                              color: Color(0xFF0C9C8A),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right,
                    color: Colors.blueGrey,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'AKUN',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // ACCOUNT CARD
            Container(
              padding: const EdgeInsets.all(16),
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
              child: Column(
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.person_outline,
                        color: Color(0xFF111827),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Ganti Username',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: Colors.blueGrey,
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      labelText: 'Username Baru',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFFE4E7EB),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: const [
                      Icon(
                        Icons.lock_outline,
                        color: Color(0xFF111827),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Ganti Password',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: Colors.blueGrey,
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  passwordField(
                    controller: currentPasswordController,
                    label: 'Password Saat Ini',
                    obscureText: hideCurrentPassword,
                    onToggle: () {
                      setState(() {
                        hideCurrentPassword = !hideCurrentPassword;
                      });
                    },
                  ),

                  const SizedBox(height: 14),

                  passwordField(
                    controller: newPasswordController,
                    label: 'Password Baru',
                    obscureText: hideNewPassword,
                    onToggle: () {
                      setState(() {
                        hideNewPassword = !hideNewPassword;
                      });
                    },
                  ),

                  const SizedBox(height: 14),

                  passwordField(
                    controller: confirmPasswordController,
                    label: 'Konfirmasi Password Baru',
                    obscureText: hideConfirmPassword,
                    onToggle: () {
                      setState(() {
                        hideConfirmPassword = !hideConfirmPassword;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: saveSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0C9C8A),
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shadowColor: Colors.teal.withOpacity(0.30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Simpan Pengaturan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'DEVELOPER',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // DEVELOPER CARD
            Container(
              padding: const EdgeInsets.all(16),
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
              child: Row(
                children: [
                  GestureDetector(
                    onTap: pickImage,
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFFE4FAF5),
                      backgroundImage: profileImage != null
                          ? FileImage(profileImage!)
                          : null,
                      child: profileImage == null
                          ? const Icon(
                              Icons.camera_alt,
                              color: Color(0xFF0C9C8A),
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(width: 14),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lilla Nur',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'NIM: 2241720144',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Developer Aplikasi',
                          style: TextStyle(
                            color: Color(0xFF0C9C8A),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right,
                    color: Colors.blueGrey,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Center(
              child: Text(
                'Versi 1.0.0 • © 2026 Agenda Nusantara',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}