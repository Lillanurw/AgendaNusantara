import 'package:flutter/material.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const AgendaApp());
}

class AgendaApp extends StatelessWidget {
  const AgendaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp( // nama widget 
      debugShowCheckedModeBanner: false,
      title: 'Agenda Nusantara',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      home: const LoginPage(),
    );
  }
}