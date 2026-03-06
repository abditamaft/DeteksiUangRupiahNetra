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
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // ---> REVISI: Tambahkan SizedBox width infinity agar ke tengah
      body: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center, // Pastikan rata tengah
          children: [
            const SizedBox(height: 10),

            // AREA TENGAH: Logo & Nama Aplikasi
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 210,
                  height: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // 1. Bentuk Mata Geometris (Filosofi "Netra")
                      Transform.rotate(
                        angle:
                            3.14159 /
                            4, // Diputar 45 derajat agar membentuk mata
                        child: Container(
                          width: 125,
                          height: 125,
                          decoration: BoxDecoration(
                            color: danaBlue.withOpacity(0.05),
                            border: Border.all(color: danaBlue, width: 6),
                            // Sudut asimetris untuk membentuk ujung mata yang tajam
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(45),
                              bottomRight: Radius.circular(45),
                              topRight: Radius.circular(15),
                              bottomLeft: Radius.circular(15),
                            ),
                          ),
                        ),
                      ),

                      // 2. Pupil Mata (Filosofi Fokus pada "Rupiah")
                      Container(
                        width: 85,
                        height: 85,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: danaBlue.withOpacity(0.2),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            "Rp",
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Colors.greenAccent[700],
                              letterSpacing: -1.0, // Dapatkan kesan logo padat
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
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
            ),
          ],
        ),
      ),
    );
  }
}
