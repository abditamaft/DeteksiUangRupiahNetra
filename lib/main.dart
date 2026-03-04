import 'package:flutter/material.dart';
// Pastikan path import ini sesuai dengan lokasi file onboarding_screen.dart milikmu
// Jika kamu meletakkannya di folder 'screens', gunakan import di bawah ini:
import 'screens/onboarding_screen.dart'; 
import 'package:rupiah_netra/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Netra Rupiah', // ---> REVISI: Nama disesuaikan dengan branding
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        // Menyelaraskan warna dasar aplikasi dengan warna biru DANA
        primaryColor: const Color(0xFF118EEA), 
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF118EEA),
        ),
        fontFamily: 'Roboto', 
      ),
      // ---> REVISI UTAMA: Menjadikan SplashScreen sebagai halaman pertama yang muncul
      home: const SplashScreen(), 
    );
  }
}