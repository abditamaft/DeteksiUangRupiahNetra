import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart'; // ---> FITUR BARU: Pemutar MP3
import 'package:rupiah_netra/screens/camera_screen.dart'; 

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // ---> FITUR BARU: Deklarasi alat pemutar audio
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Color danaBlue = const Color(0xFF118EEA);

  @override
  void initState() {
    super.initState();
    _playWelcomeVoice();
  }

  Future<void> _playWelcomeVoice() async {
    // ---> FITUR BARU: Memutar file MP3 dari folder assets
    // Catatan: audioplayers otomatis membaca dari dalam folder assets/
    await _audioPlayer.play(AssetSource('audio/welcome.mp3'));
  }

  @override
  void dispose() {
    _audioPlayer.dispose(); // Matikan pemutar saat keluar halaman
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
            
            SizedBox(
              width: double.infinity,
              height: 150, 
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
                onPressed: () async {
                  await _audioPlayer.stop(); // Hentikan MP3 jika tombol ditekan
                  if (!mounted) return;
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