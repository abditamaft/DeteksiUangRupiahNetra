import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_vision/flutter_vision.dart';
import 'dart:async'; // Wajib untuk fitur Timer Looping
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart'; // <--- TAMBAHKAN INI

class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController controller;
  late FlutterVision vision;
  late FlutterTts flutterTts;
  late List<CameraDescription> cameras;

  bool isLoaded = false;
  bool isDetecting = false;
  int totalUang = 0;
  XFile? capturedImage;

  List<Map<String, dynamic>> yoloResults = [];
  int imageWidth = 1;
  int imageHeight = 1;
  
  // ---> FITUR BARU: Variabel untuk menyimpan Timer suara
  Timer? timerInstruksi; 
  final AudioPlayer audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    initSemuaSistem();
  }

  Future<void> initSemuaSistem() async {
    cameras = await availableCameras();
    controller = CameraController(cameras[0], ResolutionPreset.high);
    vision = FlutterVision();
    flutterTts = FlutterTts();

    await flutterTts.setLanguage("id-ID");
    await flutterTts.setPitch(1.15);
    await flutterTts.setSpeechRate(0.40);

    await controller.initialize().then((value) {
      if (!mounted) return;
      loadYoloModel().then((value) {
        setState(() {
          isLoaded = true;
        });
        Future.delayed(const Duration(seconds: 1), () {
          mulaiTimerInstruksi(); 
        });
        
      });
    });
  }

  // ---> FITUR BARU: Fungsi untuk mengulang suara instruksi setiap 8 detik
  void mulaiTimerInstruksi() {
    timerInstruksi?.cancel(); // Matikan timer yang lama jika ada
    
    // Ucapkan pertama kali
    audioPlayer.play(AssetSource('audio/instruksi_kamera.mp3'));
    
    // Looping suara setiap 8 detik jika belum difoto
    timerInstruksi = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (capturedImage == null && !isDetecting) {
        audioPlayer.play(AssetSource('audio/instruksi_kamera.mp3'));
      }
    });
  }

  Future<void> loadYoloModel() async {
    await vision.loadYoloModel(
        labels: 'assets/models/labels.txt',
        modelPath: 'assets/models/best.tflite',
        modelVersion: "yolov8",
        numThreads: 2,
        useGpu: true);
  }

  Future<void> ambilFotoDanDeteksi() async {
    if (controller.value.isTakingPicture) return;

    // ---> FITUR BARU: Hentikan suara instruksi saat tombol ditekan agar tidak tabrakan
    timerInstruksi?.cancel(); 
    await audioPlayer.stop(); // Matikan MP3 instruksi yang sedang ngoceh
    await flutterTts.stop();  // Matikan Google TTS (jika ada sisa)

    try {
      setState(() {
        isDetecting = true;
      });

      final image = await controller.takePicture();
      
      File file = File(image.path);
      Uint8List imageBytes = await file.readAsBytes();
      
      final decodedImage = await decodeImageFromList(imageBytes);
      
      setState(() {
        capturedImage = image;
        imageHeight = decodedImage.height;
        imageWidth = decodedImage.width;
      });

      final result = await vision.yoloOnImage(
          bytesList: imageBytes,
          imageHeight: imageHeight,
          imageWidth: imageWidth,
          iouThreshold: 0.4,
          confThreshold: 0.75, // Menggunakan 0.75 agar lebih akurat/tidak halusinasi
          classThreshold: 0.75);

      if (result.isNotEmpty) {
        setState(() {
          yoloResults = result;
        });
        hitungTotalUang(result);
      } else {
        setState(() {
          totalUang = 0;
          yoloResults = [];
          isDetecting = false;
        });
        // ---> FITUR BARU: Ubah kalimat saat tidak ada uang terdeteksi
        audioPlayer.play(AssetSource('audio/tidak_ditemukan.mp3'));
      }
    } catch (e) {
      print("Error Ambil Foto: $e");
      setState(() {
        isDetecting = false;
      });
    }
  }

  void hitungTotalUang(List<Map<String, dynamic>> results) async {
    int tempTotal = 0;
    
    for (var myResult in results) {
      String label = myResult['tag'];
      
      if (label == '1k') tempTotal += 1000;
      else if (label == '2k') tempTotal += 2000;
      else if (label == '5k') tempTotal += 5000;
      else if (label == '10k') tempTotal += 10000;
      else if (label == '20k') tempTotal += 20000;
      else if (label == '50k') tempTotal += 50000;
      else if (label == '100k') tempTotal += 100000;
    }

    setState(() {
      totalUang = tempTotal;
      isDetecting = false;
    });

    if (totalUang > 0) {
      // ---> FITUR BARU: Tambahan kalimat instruksi setelah menyebutkan nominal
      await audioPlayer.stop();
      flutterTts.speak("Terdeteksi uang sejumlah $totalUang rupiah. Ketuk kembali area bawah layar untuk mendeteksi ulang.");
    }
  }

  void retakeFoto() async {
    await audioPlayer.stop();
    await flutterTts.stop();
    setState(() {
      capturedImage = null;
      yoloResults = [];
      totalUang = 0;
    });
    // ---> FITUR BARU: Panggil kembali instruksi awal saat kembali ke mode kamera
    mulaiTimerInstruksi(); 
  }

  List<Widget> gambarKotakDeteksi(double viewWidth, double viewHeight) {
    if (yoloResults.isEmpty) return [];

    double factorX = viewWidth / imageWidth;
    double factorY = viewHeight / imageHeight;

    return yoloResults.map((result) {
      return Positioned(
        left: result["box"][0] * factorX,
        top: result["box"][1] * factorY,
        width: (result["box"][2] - result["box"][0]) * factorX,
        height: (result["box"][3] - result["box"][1]) * factorY,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: Colors.greenAccent, width: 3.0),
          ),
          child: Text(
            "${result['tag']} ${(result['box'][4] * 100).toStringAsFixed(0)}%",
            style: TextStyle(
              background: Paint()..color = Colors.greenAccent,
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  void dispose() async {
    timerInstruksi?.cancel(); 
    audioPlayer.dispose(); // <--- TAMBAHKAN INI
    super.dispose();
    controller.dispose();
    await vision.closeYoloModel();
    flutterTts.stop();
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoaded) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.blue)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Netra Rupiah", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF118EEA),
        centerTitle: true,
      ),
      body: capturedImage == null ? buildCameraView() : buildResultView(),
    );
  }

  Widget buildCameraView() {
    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(controller),
        
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: ambilFotoDanDeteksi,
              child: Container(
                height: 180, 
                decoration: BoxDecoration(
                  color: const Color(0xFF118EEA).withOpacity(0.95),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Center(
                  child: isDetecting 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.touch_app, size: 60, color: Colors.white),
                          SizedBox(height: 10),
                          Text("KETUK UNTUK FOTO", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // TIMPA BLOK INI SAJA:
  Widget buildResultView() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. SIHIR PRESISI: Menyatukan Gambar & Kotak ke dalam Canvas Asli
        Center(
          child: FittedBox(
            fit: BoxFit.contain, // Gambar tidak ditarik melar, rasio asli kamera terjaga
            child: SizedBox(
              width: imageWidth.toDouble(),
              height: imageHeight.toDouble(),
              child: Stack(
                children: [
                  // A. Gambar Asli Jepretan Kamera
                  Image.file(File(capturedImage!.path)),
                  
                  // B. Kotak Deteksi (Langsung mengunci di koordinat pixel asli gambar)
                  ...yoloResults.map((result) {
                    return Positioned(
                      left: result["box"][0].toDouble(),
                      top: result["box"][1].toDouble(),
                      width: (result["box"][2] - result["box"][0]).toDouble(),
                      height: (result["box"][3] - result["box"][1]).toDouble(),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15.0),
                          border: Border.all(color: Colors.greenAccent, width: 10.0), // Garis tebal
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            " ${result['tag']} ${(result['box'][4] * 100).toStringAsFixed(0)}% ",
                            style: TextStyle(
                              background: Paint()..color = Colors.greenAccent,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 50.0, // Font besar agar terbaca jelas
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ),
        
        // 2. Tampilan Overlay Total Uang
        Positioned(
          bottom: 130,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.greenAccent, width: 2)
            ),
            child: Text(
              "Total: Rp $totalUang",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 35, color: Colors.greenAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        
        // 3. Tombol Ulangi Foto Raksasa
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SizedBox(
            height: 100,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero) 
              ),
              onPressed: retakeFoto,
              icon: const Icon(Icons.refresh, size: 40, color: Colors.white),
              label: const Text("ULANGI FOTO", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        )
      ],
    );
  }
}