import 'package:flutter/material.dart';
import 'dart:async';
import 'package:rupiah_netra/screens/onboarding_screen.dart'; // Sesuaikan folder project-mu

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Tema Warna Biru ala DANA
  final Color danaBlue = const Color(0xFF118EEA);

  @override
  void initState() {
    super.initState();
    // Berpindah ke Onboarding setelah 3 detik
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => const OnboardingScreen())
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(height: 10), // Pendorong ke tengah
          
          // AREA TENGAH: Logo & Nama Aplikasi
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Visual (Mata + Uang)
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: danaBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.visibility, size: 75, color: danaBlue), // Simbol Netra/Mata
                    Positioned(
                      bottom: 25,
                      child: Icon(Icons.payments, size: 30, color: Colors.greenAccent[700]), // Simbol Rupiah
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Netra Rupiah",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: danaBlue,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          
          // AREA BAWAH: Branding Name
          Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: Text(
              "by abditama",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
          )
        ],
      ),
    );
  }
}