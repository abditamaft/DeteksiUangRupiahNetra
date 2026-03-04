import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:rupiah_netra/screens/camera_screen.dart'; // Sesuaikan folder project-mu

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  FlutterTts flutterTts = FlutterTts();
  final Color danaBlue = const Color(0xFF118EEA);

  @override
  void initState() {
    super.initState();
    _playWelcomeVoice();
  }

  Future<void> _playWelcomeVoice() async {
    await flutterTts.setLanguage("id-ID");
    
    // RUMUS SUARA PEREMPUAN MENENANGKAN
    await flutterTts.setPitch(1.15); // Nada ditinggikan sedikit (karakter perempuan)
    await flutterTts.setSpeechRate(0.40); // Kecepatan diturunkan agar santai dan tenang

    await flutterTts.speak(
      "Selamat datang di aplikasi Netra Rupiah. Untuk hasil terbaik, letakkan uang dengan jarak sekitar satu jengkal dari kamera handphone Anda. Ketuk tombol besar di bagian paling bawah layar untuk mulai mendeteksi."
    );
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: danaBlue,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.waving_hand_rounded, size: 100, color: Colors.white),
                  const SizedBox(height: 30),
                  const Text(
                    "Welcome",
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      "Siap membantu Anda mengenali nominal Rupiah kapan saja dan di mana saja.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.white.withOpacity(0.9), height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            
            // TOMBOL MULAI RAKSASA
            SizedBox(
              width: double.infinity,
              height: 150, // Tombol sangat besar untuk tunanetra
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  elevation: 10,
                ),
                onPressed: () {
                  flutterTts.stop(); // Hentikan suara jika tombol ditekan sebelum selesai
                  Navigator.pushReplacement(
                    context, 
                    MaterialPageRoute(builder: (context) => const CameraScreen())
                  );
                },
                child: Text(
                  "MULAI SEKARANG",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: danaBlue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}