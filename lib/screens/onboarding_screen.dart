import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
// Sesuaikan dengan nama project-mu:
import 'package:rupiah_netra/screens/camera_screen.dart'; 

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool isLastPage = false;
  FlutterTts flutterTts = FlutterTts();

  // Fungsi untuk memutar suara dan pindah halaman (LOGIKA TETAP)
  Future<void> _speakAndNavigate() async {
    await flutterTts.setLanguage("id-ID");
    await flutterTts.speak("Membuka kamera untuk deteksi uang");
    
    // Beri jeda sedikit agar suara terdengar sebelum pindah halaman
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => const CameraScreen())
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        padding: const EdgeInsets.only(bottom: 80),
        child: PageView(
          controller: _controller,
          onPageChanged: (index) {
            setState(() => isLastPage = index == 2);
          },
          children: [
            // Halaman 1: Konsep Deteksi
            buildPage(
              color: Colors.white,
              // Ganti Icon ini dengan: Image.asset('assets/gambar1.png', height: 300) nantinya
              placeholderIcon: Icons.document_scanner_rounded, 
              iconColor: Colors.blueAccent,
              title: 'Deteksi Rupiah Instan',
              subtitle: 'Cukup arahkan kamera ke uang, dan aplikasi akan langsung membacakan nominalnya.',
            ),
            // Halaman 2: Konsep Akurasi/AI
            buildPage(
              color: Colors.white,
              placeholderIcon: Icons.memory_rounded,
              iconColor: Colors.amber,
              title: 'Akurat & Cepat',
              subtitle: 'Didukung kecerdasan buatan canggih untuk mengenali uang kertas dalam berbagai kondisi.',
            ),
            // Halaman 3: Konsep Suara/Aksesibilitas
            buildPage(
              color: Colors.white,
              placeholderIcon: Icons.record_voice_over_rounded,
              iconColor: Colors.greenAccent.shade700,
              title: 'Ramah Tunanetra',
              subtitle: 'Dilengkapi panduan suara penuh untuk memastikan kemandirian finansial Anda.',
            ),
          ],
        ),
      ),
      bottomSheet: isLastPage
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
              height: 100,
              color: Colors.white,
              // Tombol Get Started Raksasa
              child: Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(60),
                    backgroundColor: Colors.amber, // Warna kuning khas
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _speakAndNavigate,
                  child: const Text(
                    'MULAI SEKARANG',
                    style: TextStyle(
                      fontSize: 20, 
                      color: Colors.black87, 
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              height: 100,
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => _controller.jumpToPage(2),
                    child: const Text(
                      'Lewati',
                      style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                  
                  // Smooth Page Indicator
                  SmoothPageIndicator(
                    controller: _controller,
                    count: 3,
                    effect: const ExpandingDotsEffect(
                      spacing: 12,
                      dotColor: Colors.black12,
                      activeDotColor: Colors.amber, 
                      dotHeight: 12,
                      dotWidth: 12,
                    ),
                    onDotClicked: (index) => _controller.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeIn,
                    ),
                  ),
                  
                  // Tombol Next Bulat
                  FloatingActionButton(
                    elevation: 0,
                    onPressed: () => _controller.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    ),
                    backgroundColor: Colors.blueAccent,
                    child: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                  ),
                ],
              ),
            ),
    );
  }

  // Widget pembantu yang sudah direvisi UI-nya
  Widget buildPage({
    required Color color,
    required IconData placeholderIcon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // AREA GAMBAR: Saat ini pakai Icon, nanti tinggal ganti dengan Image.asset
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(placeholderIcon, size: 120, color: iconColor),
          ),
          
          const SizedBox(height: 50),
          
          // JUDUL (Diperbesar dan di-bold)
          Text(
            title, 
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28, 
              fontWeight: FontWeight.w900, 
              color: Colors.black87,
              height: 1.2,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // SUBJUDUL (Warna lebih soft agar elegan)
          Text(
            subtitle, 
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16, 
              color: Colors.black54,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}