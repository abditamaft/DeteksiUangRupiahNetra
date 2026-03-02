import 'package:flutter/material.dart';
// Pastikan path import ini sesuai dengan lokasi file onboarding_screen.dart milikmu
// Jika kamu meletakkannya di folder 'screens', gunakan import di bawah ini:
import 'screens/onboarding_screen.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Deteksi Uang',
      debugShowCheckedModeBanner: false, // Menghilangkan pita tulisan "DEBUG" di pojok kanan atas
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto', // Opsional jika kamu ingin mengatur font dasar
      ),
      home: OnboardingScreen(), // Menjadikan onboarding sebagai halaman utama
    );
  }
}