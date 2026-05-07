// hehehehhewhehehe

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class DetectionPage extends StatefulWidget {
  const DetectionPage({super.key});

  @override
  State<DetectionPage> createState() => _DetectionPageState();
}

class _DetectionPageState extends State<DetectionPage> {
  Interpreter? _interpreter;
  File? _image;
  List<Detection> detections = [];
  List<String> labels = [];

  final int inputSize = 640;
  final double confThreshold = 0.3;

  int originalWidth = 0;
  int originalHeight = 0;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadModel();
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset('assets/best_int8.tflite');
    debugPrint("Model Loaded");
  }

  Future<void> loadLabels() async {
    final data =
        await DefaultAssetBundle.of(context).loadString("assets/labels.txt");
    labels = data.split('\n');
  }

  Future<void> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: source);

    if (picked != null) {
      _image = File(picked.path);

      img.Image decoded = img.decodeImage(_image!.readAsBytesSync())!;
      originalWidth = decoded.width;
      originalHeight = decoded.height;

      await loadLabels();
      runModel(_image!);
    }
  }

  /// PREPROCESS
  Float32List preprocess(File imageFile) {
    img.Image image = img.decodeImage(imageFile.readAsBytesSync())!;
    img.Image resized = img.copyResize(image, width: 640, height: 640);

    var input = Float32List(1 * 640 * 640 * 3);
    int index = 0;

    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        input[index++] = pixel.r / 255.0;
        input[index++] = pixel.g / 255.0;
        input[index++] = pixel.b / 255.0;
      }
    }
    return input;
  }

  /// RUN MODEL
  void runModel(File imageFile) async {
    if (_interpreter == null) return;

    setState(() => isLoading = true);

    var input = preprocess(imageFile);

    var output = List.generate(
      1,
      (_) => List.generate(300, (_) => List.filled(6, 0.0)),
    );

    _interpreter!.run(input.reshape([1, 640, 640, 3]), output);

    List<Detection> results = [];

    for (int i = 0; i < 300; i++) {
      double confidence = output[0][i][4];
      int classIndex = output[0][i][5].toInt();

      if (confidence > confThreshold && classIndex < labels.length) {
        double x1 = output[0][i][0];
        double y1 = output[0][i][1];
        double x2 = output[0][i][2];
        double y2 = output[0][i][3];

        // ASUMSI: output 0–1 (kalau salah, pakai versi /640)
        double finalX1 = x1 * originalWidth;
        double finalY1 = y1 * originalHeight;
        double finalW = (x2 - x1) * originalWidth;
        double finalH = (y2 - y1) * originalHeight;

        results.add(
          Detection(
            x: finalX1,
            y: finalY1,
            w: finalW,
            h: finalH,
            confidence: confidence,
            classIndex: classIndex,
          ),
        );
      }
    }

    setState(() {
      detections = results;
      isLoading = false;
    });
  }

  Color getColor(int classIndex) {
    if (labels[classIndex] == "Keladi") {
      return Colors.greenAccent;
    } else {
      return Colors.orangeAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Plant Detection"),
        backgroundColor: const Color(0xff355C3A),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xff355C3A),
              Color(0xff6B8E23),
              Color(0xffC1D37F),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 15),

            /// BUTTON
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Camera"),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () => pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.image),
                  label: const Text("Gallery"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// RESULT
            if (detections.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Text(
                  "Terdeteksi: ${labels[detections.first.classIndex]} "
                  "(${(detections.first.confidence * 100).toStringAsFixed(1)}%)",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              
            /// IMAGE + DETECTION
            Expanded(
              child: _image == null
                  ? const Center(
                      child: Text(
                        "Belum ada gambar",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        double screenW = constraints.maxWidth;
                        double screenH = constraints.maxHeight;

                        double scale = min(
                          screenW / originalWidth,
                          screenH / originalHeight,
                        );

                        double displayW = originalWidth * scale;
                        double displayH = originalHeight * scale;

                        double dx = (screenW - displayW) / 2;
                        double dy = (screenH - displayH) / 2;

                        return Stack(
                          children: [
                            Positioned(
                              left: dx,
                              top: dy,
                              width: displayW,
                              height: displayH,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.file(
                                  _image!,
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),

                            // BOUNDING BOX
                            ...detections.map((d) {
                              return Positioned(
                                left: dx + (d.x * scale),
                                top: dy + (d.y * scale),
                                width: d.w * scale,
                                height: d.h * scale,
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: getColor(d.classIndex),
                                      width: 3,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: getColor(d.classIndex),
                                        borderRadius:
                                            const BorderRadius.only(
                                          bottomRight:
                                              Radius.circular(10),
                                        ),
                                      ),
                                      child: Text(
                                        "${labels[d.classIndex]} "
                                        "${(d.confidence * 100).toStringAsFixed(1)}%",
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),

                            if (isLoading)
                              const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
            ),

            
          ],
        ),
      ),
    );
  }
}

class Detection {
  final double x, y, w, h, confidence;
  final int classIndex;

  Detection({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.confidence,
    required this.classIndex,
  });

  double get left => x;
  double get top => y;
  double get right => x + w;
  double get bottom => y + h;
  double get area => w * h;
}