// lib/services/tflite_service.dart
// ================================================
// TFLiteService: Load YOLO TFLite, infer, parse, NMS,
// un-letterbox ke gambar asli, dan gambar bounding box.
// Kompatibel untuk model yang output-nya [1,C,N] atau [1,N,C],
// serta untuk .tflite float16/float32/INT8 (quantized).
// Mendukung auto-detection quantization dan dequantization.
// Model saat ini: best_float32.tflite
// ================================================

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class TFLiteService {
  static Interpreter? _interpreter;
  static bool _isLoaded = false;

  /// Ganti sesuai lokasi aset model kamu
  static const String _modelPath = 'assets/models/best_float32.tflite';

  /// Akan di-update otomatis dari tensor input model (umumnya 640)
  static int inputSize = 640;

  /// Flag untuk menandai apakah model menggunakan INT8 quantization
  static bool _isQuantized = false;
  static double? _inputScale;
  // ignore: unused_field
  static int? _inputZeroPoint; // Reserved for future use if needed
  static double? _outputScale;
  static int? _outputZeroPoint;

  // SESUAI data.yaml TRAINING :
  // names:
  // - anorganik   # index 0
  // - organik     # index 1
  static const List<Map<String, dynamic>> wasteCategories = [
    {'name': 'Sampah Anorganik'}, // index 0 → anorganik
    {'name': 'Sampah Organik'}, // index 1 → organik
  ];

  // --------------------------------------------------------------------------
  // PUBLIC API
  // --------------------------------------------------------------------------

  /// Panggil sekali di awal (akan otomatis dipanggil di classifyImage jika lupa)
  static Future<void> loadModel() async {
    if (_isLoaded) return;
    try {
      final ByteData data = await rootBundle.load(_modelPath);
      final Uint8List bytes = data.buffer.asUint8List();
      final options = InterpreterOptions();
      _interpreter = Interpreter.fromBuffer(bytes, options: options);

      final inputTensor = _interpreter!.getInputTensor(0);
      final outputTensor = _interpreter!.getOutputTensor(0);

      // Biasanya [1, H, W, 3]
      if (inputTensor.shape.length >= 3) {
        inputSize = inputTensor.shape[1];
      }

      // Deteksi apakah model menggunakan INT8 quantization
      // Cek berdasarkan tipe tensor dengan berbagai cara
      final inputType = inputTensor.type;
      final outputType = outputTensor.type;
      final inputTypeStr = inputType.toString().toLowerCase();
      final outputTypeStr = outputType.toString().toLowerCase();

      // Debug: print detail tipe tensor
      // ignore: avoid_print
      print(
          '🔍 Tensor type check: inputType=$inputType ($inputTypeStr), outputType=$outputType ($outputTypeStr)');

      // Cek dengan berbagai metode untuk memastikan deteksi INT8
      _isQuantized = inputTypeStr.contains('uint8') ||
          outputTypeStr.contains('uint8') ||
          inputTypeStr.contains('int8') ||
          outputTypeStr.contains('int8') ||
          inputTypeStr == 'uint8' ||
          outputTypeStr == 'uint8';

      if (_isQuantized) {
        // Untuk model INT8, gunakan scale default
        // Input: biasanya 0-255 -> 0-1, scale = 1/255, zeroPoint = 0
        if (inputTypeStr.contains('uint8') || inputTypeStr.contains('int8')) {
          _inputScale = 1.0 / 255.0;
          _inputZeroPoint = 0;
        }

        // Output: scale default (akan disesuaikan jika diperlukan)
        if (outputTypeStr.contains('uint8') || outputTypeStr.contains('int8')) {
          _outputScale = 1.0;
          _outputZeroPoint = 0;
        }

        // ignore: avoid_print
        print(
            '✅ Model INT8 detected! Input type: $inputTypeStr, Output type: $outputTypeStr');
        // ignore: avoid_print
        print(
            'Using quantization params: Input scale: $_inputScale, Output scale: $_outputScale');
      } else {
        // ignore: avoid_print
        print(
            '✅ Model is float32 (not quantized). Input type: $inputTypeStr, Output type: $outputTypeStr');
        // ignore: avoid_print
        print(
            '✅ Using best_float32.tflite - no quantization needed, using direct float32 processing.');
      }

      _isLoaded = true;

      // Debug
      // ignore: avoid_print
      print(
          'TFLite loaded. Input=${inputTensor.shape} (${inputTensor.type}), Output=${outputTensor.shape} (${outputTensor.type}), inputSize=$inputSize, Quantized=$_isQuantized');
    } catch (e) {
      // ignore: avoid_print
      print('Error memuat model: $e');
      rethrow;
    }
  }

  /// Jalankan inferensi dan kembalikan deteksi + gambar beranotasi
  static Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    if (!_isLoaded || _interpreter == null) {
      await loadModel();
    }

    // Decode gambar asli (untuk ditampilkan & digambar box)
    final rawBytes = await imageFile.readAsBytes();
    final original = img.decodeImage(rawBytes);
    if (original == null) throw Exception('Gagal decode gambar');
    final origW = original.width, origH = original.height;

    // Preprocess (letterbox) + metadata skala/padding
    final prep = _preprocessImageWithMeta(original);

    // Bentuk input sesuai tensor model
    final inputTensor = _interpreter!.getInputTensor(0);
    final outputTensor = _interpreter!.getOutputTensor(0);

    // Siapkan input sesuai tipe tensor (float32 atau uint8)
    final inputTypeStr = inputTensor.type.toString().toLowerCase();
    dynamic input;

    if (_isQuantized &&
        (inputTypeStr.contains('uint8') || inputTypeStr.contains('int8'))) {
      // Quantize input untuk model INT8: konversi float32 (0-1) ke uint8 (0-255)
      // ignore: avoid_print
      print('Quantizing input for INT8 model');
      input = _quantizeInput(prep.buf, inputTensor.shape);
    } else {
      // Input float32 normal
      // ignore: avoid_print
      print('Using float32 input (no quantization)');
      input = _reshapeInput(prep.buf, inputTensor.shape);
    }

    // Siapkan buffer output sesuai tipe tensor
    final outShape =
        outputTensor.shape; // contoh: [1,6,8400] / [1,8400,7] / dst.
    final outputTypeStr = outputTensor.type.toString().toLowerCase();
    dynamic out;

    if (_isQuantized &&
        (outputTypeStr.contains('uint8') || outputTypeStr.contains('int8'))) {
      // Output buffer untuk INT8 (uint8)
      // ignore: avoid_print
      print('Preparing INT8 output buffer');
      out = List.generate(
        outShape[0],
        (_) => List.generate(
          outShape[1],
          (_) => List.filled(outShape[2], 0),
        ),
      );
    } else {
      // Output buffer untuk float32
      // ignore: avoid_print
      print('Preparing float32 output buffer');
      out = List.generate(
        outShape[0],
        (_) => List.generate(
          outShape[1],
          (_) => List.filled(outShape[2], 0.0),
        ),
      );
    }

    // Inference
    _interpreter!.run(input, out);

    // Debug: print raw output untuk analisis
    // ignore: avoid_print
    print('Raw output shape: $outShape');
    // Print sample dari beberapa deteksi pertama untuk analisis
    if (outShape.length >= 3) {
      final sampleCount = outShape[2] > 5 ? 5 : outShape[2];
      // ignore: avoid_print
      print('Sample raw output (first $sampleCount detections):');
      for (int i = 0; i < sampleCount; i++) {
        if (outShape[1] == 6) {
          // Format A: [x, y, w, h, v4, v5]
          // ignore: avoid_print
          print(
              '  Detection $i: x=${out[0][0][i]}, y=${out[0][1][i]}, w=${out[0][2][i]}, h=${out[0][3][i]}, v4=${out[0][4][i]}, v5=${out[0][5][i]}');
        }
      }
    }

    // Dequantize output jika menggunakan INT8
    // Simpan raw output untuk debugging
    dynamic rawOutput = out;
    if (_isQuantized &&
        (outputTypeStr.contains('uint8') || outputTypeStr.contains('int8'))) {
      // Coba dequantize
      out = _dequantizeOutput(out, outShape);
      // ignore: avoid_print
      print(
          'After dequantization sample: ${out[0][0][0]}, ${out[0][0][1]}, ${out[0][0][2]}');

      // Jika nilai setelah dequantization masih aneh, coba tanpa dequantization
      final testVal = (out[0][0][0] as num).toDouble();
      if (testVal.isNaN || testVal.isInfinite || testVal.abs() > 1000) {
        // ignore: avoid_print
        print(
            'Warning: Dequantized values seem invalid, trying without dequantization');
        // Coba konversi langsung uint8 ke double
        out = List.generate(
          outShape[0],
          (i) => List.generate(
            outShape[1],
            (j) => List.generate(
              outShape[2],
              (k) => (rawOutput[i][j][k] as num).toDouble(),
            ),
          ),
        );
        // ignore: avoid_print
        print(
            'Direct conversion sample: ${out[0][0][0]}, ${out[0][0][1]}, ${out[0][0][2]}');
      }
    }

    // Deteksi jumlah kelas dari dimensi C
    int C = outShape[1];
    // cek orientasi data[n][c] atau data[c][n]
    if ((out[0][0] as List).length == C) {
      // data[n][c] ⇒ sebenarnya C = outShape[2]
      C = outShape[2];
    }
    // N akan dihitung di dalam _parseYOLOOutputFlexible
    // Deteksi jumlah kelas: C = 6 berarti [x,y,w,h,cls,conf] atau [x,y,w,h,conf,cls]
    // C >= 7 berarti [x,y,w,h,obj_conf,class1_conf,class2_conf,...]
    int numModelClasses = (C == 6) ? wasteCategories.length : (C - 5);
    if (numModelClasses <= 0 || numModelClasses > wasteCategories.length) {
      numModelClasses = wasteCategories.length;
    }
    // ignore: avoid_print
    print(
        'Detected output format: C=$C, numModelClasses=$numModelClasses, wasteCategories=${wasteCategories.length}');

    // Parse + NMS (turunkan threshold untuk model INT8, normal untuk float32)
    // Untuk float32, threshold 0.25 biasanya cukup baik
    final confThreshold = _isQuantized ? 0.15 : 0.25;
    // ignore: avoid_print
    print(
        'Using confidence threshold: $confThreshold (quantized: $_isQuantized)');
    final dets = _parseYOLOOutputFlexible(out, outShape, numModelClasses,
        confThreshold: confThreshold);

    // Debug: print semua deteksi sebelum mapping
    // ignore: avoid_print
    print('Total detections before mapping: ${dets.length}');
    // Hitung distribusi kelas
    final classCounts = <int, int>{};
    for (int i = 0; i < dets.length; i++) {
      final clsId = dets[i]['classId'] as int;
      classCounts[clsId] = (classCounts[clsId] ?? 0) + 1;
      if (i < 10) {
        // ignore: avoid_print
        print(
            'Detection $i: classId=$clsId (${wasteCategories[clsId]['name']}), conf=${dets[i]['confidence']}');
      }
    }
    // ignore: avoid_print
    print('Class distribution: $classCounts');

    // Un-letterbox → koordinat ke gambar asli
    final mapped = <Map<String, dynamic>>[];
    for (final d in dets) {
      final m = _toOriginalCoords(
        d,
        origW,
        origH,
        prep.r,
        prep.dx,
        prep.dy,
        prep.target,
      );
      final cls = (d['classId'] as int).clamp(0, wasteCategories.length - 1);
      mapped.add({
        'x1': m['x1'],
        'y1': m['y1'],
        'x2': m['x2'],
        'y2': m['y2'],
        'classId': cls,
        'className': wasteCategories[cls]['name'],
        'confidence': d['confidence'],
      });
    }

    // Gambar box pada foto asli
    final resultImage = await _drawBoundingBoxes(original, mapped, imageFile);

    // Ringkasan teks
    final buf = StringBuffer('Deteksi (${mapped.length} objek):\n');
    for (int i = 0; i < mapped.length; i++) {
      final d = mapped[i];
      final name = d['className'].toString().split(' - ').first;
      buf.writeln(
          '${i + 1}. $name ${(100 * (d["confidence"] as double)).toStringAsFixed(1)}%');
    }

    return {
      'detections': mapped,
      'resultImage': resultImage,
      'resultText': buf.toString().trim(),
    };
  }

  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
    _isQuantized = false;
    _inputScale = null;
    _inputZeroPoint = null;
    _outputScale = null;
    _outputZeroPoint = null;
  }

  // --------------------------------------------------------------------------
  // INTERNAL: preprocessing, parsing, NMS, drawing
  // --------------------------------------------------------------------------

  /// Preprocess + meta (r, dx, dy, target) utk un-letterbox
  /// Mengembalikan buffer float32 (0-1) untuk kompatibilitas
  static ({Float32List buf, double r, int dx, int dy, int target})
      _preprocessImageWithMeta(img.Image image) {
    final int target = inputSize; // ex: 640
    final double r = [
      target / image.width,
      target / image.height,
    ].reduce((a, b) => a < b ? a : b);

    final int newW = (image.width * r).round();
    final int newH = (image.height * r).round();

    final resized = img.copyResize(
      image,
      width: newW,
      height: newH,
      interpolation: img.Interpolation.average,
    );

    final canvas = img.Image(width: target, height: target);
    img.fill(canvas, color: img.ColorRgb8(114, 114, 114));

    final int dx = ((target - newW) / 2).floor();
    final int dy = ((target - newH) / 2).floor();

    img.compositeImage(canvas, resized, dstX: dx, dstY: dy);

    // Buffer float32 (0-1) untuk kompatibilitas dengan float32 dan INT8
    final buf = Float32List(target * target * 3);
    int k = 0;
    for (int y = 0; y < target; y++) {
      for (int x = 0; x < target; x++) {
        final p = canvas.getPixel(x, y);
        buf[k++] = p.r / 255.0;
        buf[k++] = p.g / 255.0;
        buf[k++] = p.b / 255.0;
      }
    }
    return (buf: buf, r: r, dx: dx, dy: dy, target: target);
  }

  static List<List<List<List<double>>>> _reshapeInput(
      Float32List buffer, List<int> shape) {
    final b = shape[0], h = shape[1], w = shape[2], c = shape[3];
    return List.generate(
      b,
      (_) => List.generate(
        h,
        (yy) => List.generate(
          w,
          (xx) => List.generate(
            c,
            (cc) {
              final idx = (yy * w * c) + (xx * c) + cc;
              return buffer[idx];
            },
          ),
        ),
      ),
    );
  }

  /// Quantize input float32 (0-1) ke uint8 (0-255) untuk model INT8
  static List<List<List<List<int>>>> _quantizeInput(
      Float32List buffer, List<int> shape) {
    final b = shape[0], h = shape[1], w = shape[2], c = shape[3];

    return List.generate(
      b,
      (_) => List.generate(
        h,
        (yy) => List.generate(
          w,
          (xx) => List.generate(
            c,
            (cc) {
              final idx = (yy * w * c) + (xx * c) + cc;
              // Input buffer adalah float32 (0-1), konversi ke uint8 (0-255)
              final floatVal = buffer[idx];
              final quantized = (floatVal * 255.0).round();
              return quantized.clamp(0, 255);
            },
          ),
        ),
      ),
    );
  }

  /// Dequantize output uint8 ke float32 untuk model INT8
  static List<List<List<double>>> _dequantizeOutput(
      List<dynamic> output, List<int> shape) {
    // Untuk model INT8 YOLO, output biasanya menggunakan quantization
    // dengan scale dan zeroPoint. Tapi kadang output sudah dalam format yang benar.
    // Kita akan coba beberapa pendekatan:

    // Ambil beberapa sample untuk analisis
    final samples = <int>[];
    for (int i = 0; i < 10 && i < shape[2]; i++) {
      samples.add((output[0][0][i] as num).toInt());
    }

    // Analisis range nilai
    final maxVal = samples.reduce((a, b) => a > b ? a : b);
    final minVal = samples.reduce((a, b) => a < b ? a : b);

    // ignore: avoid_print
    print(
        'Output INT8 range: min=$minVal, max=$maxVal, samples: ${samples.take(5).toList()}');

    double scale = _outputScale ?? 1.0;
    int zeroPoint = _outputZeroPoint ?? 0;

    // Jika nilai dalam range 0-255 dan besar, kemungkinan perlu scale down
    if (maxVal > 200) {
      // Output dalam range uint8 penuh, scale ke 0-1
      scale = 1.0 / 255.0;
      zeroPoint = 0;
      // ignore: avoid_print
      print('Using scale 1/255 for uint8 range');
    } else if (maxVal > 10 && maxVal <= 200) {
      // Nilai dalam range menengah, mungkin sudah dinormalisasi sebagian
      // Coba scale yang lebih kecil
      scale = 1.0 / 128.0;
      zeroPoint = 0;
      // ignore: avoid_print
      print('Using scale 1/128 for medium range');
    } else if (maxVal <= 10) {
      // Nilai sudah kecil, mungkin sudah dinormalisasi atau tidak perlu scale
      // Tapi untuk YOLO, koordinat biasanya dalam range 0-640, jadi mungkin perlu scale up
      // Atau mungkin output sudah benar dan tidak perlu dequantization
      scale = 1.0;
      zeroPoint = 0;
      // ignore: avoid_print
      print('Using scale 1.0 (no scaling)');
    }

    return List.generate(
      shape[0],
      (i) => List.generate(
        shape[1],
        (j) => List.generate(
          shape[2],
          (k) {
            final quantized = (output[i][j][k] as num).toInt();
            // Dequantize: f = (q - zeroPoint) * scale
            final dequantized = ((quantized - zeroPoint) * scale).toDouble();
            return dequantized;
          },
        ),
      ),
    );
  }

  /// Parser YOLO fleksibel: menangani [1,C,N] atau [1,N,C]
  static List<Map<String, dynamic>> _parseYOLOOutputFlexible(
    List<dynamic> output,
    List<int> shape,
    int numModelClasses, {
    double confThreshold = 0.25,
  }) {
    final data = output[0] as List; // 2D
    final firstRowLen = (data[0] as List).length;
    final rows = data.length;

    int C, N;
    if (shape.length == 3) {
      final a = shape[1], b = shape[2];
      if (firstRowLen == b && rows == a) {
        C = a;
        N = b; // data[c][n]
      } else if (firstRowLen == a && rows == b) {
        C = a;
        N = b; // data[n][c]
      } else {
        if (firstRowLen >= 5 && firstRowLen >= 5 + numModelClasses) {
          C = firstRowLen;
          N = rows; // data[n][c]
        } else {
          C = rows;
          N = firstRowLen; // data[c][n]
        }
      }
    } else {
      C = firstRowLen;
      N = rows;
      if (C < 5) {
        C = rows;
        N = firstRowLen;
      }
    }

    double at(int n, int c) {
      if ((data[0] as List).length == N && data.length == C) {
        // data[c][n]
        return ((data[c] as List)[n] as num).toDouble();
      } else {
        // data[n][c]
        return ((data[n] as List)[c] as num).toDouble();
      }
    }

    final out = <Map<String, dynamic>>[];
    final isFormatA = (C == 6);
    final isFormatB = (C >= 5 + numModelClasses);

    // ignore: avoid_print
    print(
        'Parsing format: isFormatA=$isFormatA, isFormatB=$isFormatB, C=$C, N=$N, numModelClasses=$numModelClasses');

    for (int n = 0; n < N; n++) {
      double xc = at(n, 0), yc = at(n, 1), ww = at(n, 2), hh = at(n, 3);
      double conf = 0.0;
      int cls = 0;

      if (isFormatA) {
        // Format A: [x, y, w, h, ?, ?] dengan 6 channel
        // Kemungkinan format:
        // 1. [x, y, w, h, class_id, confidence] - class_id adalah integer, confidence 0-1
        // 2. [x, y, w, h, confidence, class_id] - confidence 0-1, class_id adalah integer
        // 3. [x, y, w, h, obj_conf, class_conf] - kedua adalah confidence

        final v4 = at(n, 4);
        final v5 = at(n, 5);

        // Debug untuk beberapa deteksi pertama
        if (n < 5) {
          // ignore: avoid_print
          print('Format A - Detection $n: v4=$v4, v5=$v5');
        }

        // Cek apakah salah satu adalah integer (class_id) dan yang lain adalah confidence (0-1)
        final v4IsInt = (v4.round() == v4 && v4 >= 0 && v4 < numModelClasses);
        final v5IsInt = (v5.round() == v5 && v5 >= 0 && v5 < numModelClasses);
        final v4IsConf = (v4 >= 0.0 && v4 <= 1.0);
        final v5IsConf = (v5 >= 0.0 && v5 <= 1.0);

        if (v4IsInt && v5IsConf) {
          // Format: [x, y, w, h, class_id, confidence]
          cls = v4.round().clamp(0, numModelClasses - 1);
          conf = v5.clamp(0.0, 1.0);
          if (n < 5) {
            // ignore: avoid_print
            print('  → Using format [x,y,w,h,cls,conf]: cls=$cls, conf=$conf');
          }
        } else if (v4IsConf && v5IsInt) {
          // Format: [x, y, w, h, confidence, class_id]
          conf = v4.clamp(0.0, 1.0);
          cls = v5.round().clamp(0, numModelClasses - 1);
          if (n < 5) {
            // ignore: avoid_print
            print('  → Using format [x,y,w,h,conf,cls]: cls=$cls, conf=$conf');
          }
        } else if (v4IsConf && v5IsConf) {
          // Keduanya confidence - kemungkinan besar format [x, y, w, h, class0_conf, class1_conf]
          // Untuk YOLO dengan 2 kelas, format ini umum digunakan
          // Pilih kelas dengan confidence tertinggi
          if (v4 > v5) {
            cls = 0; // class 0 (Anorganik) lebih tinggi
            conf = v4.clamp(0.0, 1.0);
          } else {
            cls = 1; // class 1 (Organik) lebih tinggi
            conf = v5.clamp(0.0, 1.0);
          }
          if (n < 5) {
            // ignore: avoid_print
            print(
                '  → Using format [x,y,w,h,class0_conf,class1_conf]: cls=$cls (${wasteCategories[cls]['name']}), conf=$conf, class0=$v4, class1=$v5');
          }
        } else {
          // Fallback: coba interpretasi sebagai [cls, conf] atau [conf, cls]
          if (v4.abs() < 10 && v5 >= 0.0 && v5 <= 1.0) {
            // v4 mungkin class_id (kecil), v5 adalah confidence
            cls = v4.round().clamp(0, numModelClasses - 1);
            conf = v5.clamp(0.0, 1.0);
            if (n < 5) {
              // ignore: avoid_print
              print('  → Fallback [cls,conf]: cls=$cls, conf=$conf');
            }
          } else {
            // Skip deteksi ini jika format tidak jelas
            if (n < 5) {
              // ignore: avoid_print
              print('  → Skipping: format unclear');
            }
            continue;
          }
        }
      } else if (isFormatB) {
        // Format [x, y, w, h, obj_conf, class1_conf, class2_conf, ...]
        final obj = at(n, 4);
        double best = -1.0;
        int bestIdx = 0;

        // Debug: print class scores untuk analisis
        if (n < 3) {
          final classScores = <double>[];
          for (int c = 0; c < numModelClasses; c++) {
            classScores.add(at(n, 5 + c));
          }
          // ignore: avoid_print
          print('Detection $n: obj_conf=$obj, class_scores=$classScores');
        }

        for (int c = 0; c < numModelClasses; c++) {
          final sc = at(n, 5 + c);
          // Untuk float32, score biasanya sudah dalam range 0-1 atau bisa lebih besar
          // Ambil score terbesar sebagai kelas terbaik
          if (sc > best) {
            best = sc;
            bestIdx = c;
          }
        }

        // Confidence = objectness * class_score
        // Untuk float32, pastikan nilai dalam range yang wajar
        // Objectness biasanya sudah 0-1, class score juga biasanya 0-1
        final objClamped = obj.clamp(0.0, 1.0);
        // Class score bisa lebih dari 1 untuk float32, jadi kita clamp atau normalize
        final bestNormalized =
            best > 1.0 ? (best / 100.0).clamp(0.0, 1.0) : best.clamp(0.0, 1.0);
        conf = (objClamped * bestNormalized).clamp(0.0, 1.0);
        cls = bestIdx;

        // Debug untuk deteksi pertama
        if (n < 3) {
          // ignore: avoid_print
          print(
              'Detection $n parsed: cls=$cls (${wasteCategories[cls]['name']}), conf=$conf, obj=$objClamped, best=$bestNormalized (raw=$best)');
        }
      } else {
        // Format tidak dikenali, coba format alternatif
        // Mungkin format [x, y, w, h, conf, cls] dengan conf dan cls sudah terpisah
        if (C >= 6) {
          final objConf = at(n, 4);
          final clsIdx = at(n, 5).round();
          if (objConf >= 0.0 &&
              objConf <= 1.0 &&
              clsIdx >= 0 &&
              clsIdx < numModelClasses) {
            conf = objConf.clamp(0.0, 1.0);
            cls = clsIdx.clamp(0, numModelClasses - 1);
          } else {
            continue; // Skip jika format tidak valid
          }
        } else {
          continue;
        }
      }

      if (conf < confThreshold) continue;

      out.add({
        'xCenter': xc,
        'yCenter': yc,
        'width': ww,
        'height': hh,
        'classId': cls,
        'confidence': conf,
      });
    }

    return _applyNMS(out, iouThreshold: 0.45);
  }

  static List<Map<String, dynamic>> _applyNMS(List<Map<String, dynamic>> dets,
      {double iouThreshold = 0.45}) {
    if (dets.isEmpty) return [];
    final sorted = List<Map<String, dynamic>>.from(dets)
      ..sort((a, b) =>
          (b['confidence'] as double).compareTo(a['confidence'] as double));
    final selected = <Map<String, dynamic>>[];
    final suppressed = <int>{};

    for (int i = 0; i < sorted.length; i++) {
      if (suppressed.contains(i)) continue;
      selected.add(sorted[i]);
      for (int j = i + 1; j < sorted.length; j++) {
        if (suppressed.contains(j)) continue;
        final iou = _calculateIOU(sorted[i], sorted[j]);
        if (iou > iouThreshold) suppressed.add(j);
      }
    }
    return selected;
  }

  static double _calculateIOU(Map<String, dynamic> a, Map<String, dynamic> b) {
    final x1a = (a['xCenter'] as double) - (a['width'] as double) / 2;
    final y1a = (a['yCenter'] as double) - (a['height'] as double) / 2;
    final x2a = (a['xCenter'] as double) + (a['width'] as double) / 2;
    final y2a = (a['yCenter'] as double) + (a['height'] as double) / 2;

    final x1b = (b['xCenter'] as double) - (b['width'] as double) / 2;
    final y1b = (b['yCenter'] as double) - (b['height'] as double) / 2;
    final x2b = (b['xCenter'] as double) + (b['width'] as double) / 2;
    final y2b = (b['yCenter'] as double) + (b['height'] as double) / 2;

    final xi1 = x1a > x1b ? x1a : x1b;
    final yi1 = y1a > y1b ? y1a : y1b;
    final xi2 = x2a < x2b ? x2a : x2b;
    final yi2 = y2a < y2b ? y2a : y2b;

    final w = (xi2 - xi1).clamp(0.0, double.infinity);
    final h = (yi2 - yi1).clamp(0.0, double.infinity);
    final inter = w * h;

    final areaA = (x2a - x1a) * (y2a - y1a);
    final areaB = (x2b - x1b) * (y2b - y1b);
    final union = areaA + areaB - inter;

    return union > 0 ? inter / union : 0.0;
  }

  /// Konversi koordinat dari ruang letterbox (target) ke gambar asli
  static Map<String, dynamic> _toOriginalCoords(
    Map<String, dynamic> det,
    int origW,
    int origH,
    double r,
    int dx,
    int dy,
    int target,
  ) {
    double xc = det['xCenter'], yc = det['yCenter'];
    double ww = det['width'], hh = det['height'];

    final bool asPixel = (xc > 2 || yc > 2 || ww > 2 || hh > 2);
    double x1l, y1l, x2l, y2l;

    if (asPixel) {
      // piksel pada kanvas letterbox
      x1l = (xc - ww / 2.0) - dx;
      y1l = (yc - hh / 2.0) - dy;
      x2l = (xc + ww / 2.0) - dx;
      y2l = (yc + hh / 2.0) - dy;
    } else {
      // relatif 0..1 terhadap kanvas letterbox
      x1l = (xc - ww / 2.0) * target - dx;
      y1l = (yc - hh / 2.0) * target - dy;
      x2l = (xc + ww / 2.0) * target - dx;
      y2l = (yc + hh / 2.0) * target - dy;
    }

    final x1 = (x1l / r).clamp(0.0, origW.toDouble());
    final y1 = (y1l / r).clamp(0.0, origH.toDouble());
    final x2 = (x2l / r).clamp(0.0, origW.toDouble());
    final y2 = (y2l / r).clamp(0.0, origH.toDouble());

    return {
      'x1': x1.round(),
      'y1': y1.round(),
      'x2': x2.round(),
      'y2': y2.round()
    };
  }

  /// Gambar bounding box (pakai koordinat piksel akhir)
  static Future<File> _drawBoundingBoxes(
      img.Image image, List<Map<String, dynamic>> detections, File src) async {
    final w = image.width, h = image.height;
    final colors = [
      img.ColorRgb8(76, 175, 80), // Green - Organik
      img.ColorRgb8(33, 150, 243), // Blue - Anorganik
      img.ColorRgb8(255, 152, 0), // Orange
      img.ColorRgb8(156, 39, 176), // Purple
      img.ColorRgb8(244, 67, 54), // Red
    ];

    for (final d in detections) {
      final x1 = (d['x1'] as int).clamp(0, w - 1);
      final y1 = (d['y1'] as int).clamp(0, h - 1);
      final x2 = (d['x2'] as int).clamp(0, w - 1);
      final y2 = (d['y2'] as int).clamp(0, h - 1);
      final cls = (d['classId'] as int).clamp(0, wasteCategories.length - 1);
      final conf = (d['confidence'] as double);
      final name = wasteCategories[cls]['name'].toString().split(' - ').first;

      final color = colors[cls % colors.length];

      // Gambar outline hitam tebal untuk kontras (di luar)
      const boxThickness = 8;
      const outlineThickness = 2;

      // Outline hitam (di luar)
      for (int t = 0; t < outlineThickness; t++) {
        img.drawRect(image,
            x1: x1 - t,
            y1: y1 - t,
            x2: x2 + t,
            y2: y2 + t,
            color: img.ColorRgb8(0, 0, 0),
            thickness: boxThickness + (t * 2));
      }

      // Bounding box utama (lebih tebal)
      img.drawRect(image,
          x1: x1,
          y1: y1,
          x2: x2,
          y2: y2,
          color: color,
          thickness: boxThickness);

      // Label dengan background lebih besar dan kontras
      final label = '${name.toUpperCase()} ${(conf * 100).toStringAsFixed(1)}%';
      const labelHeight = 40;
      const labelPadding = 12;

      // Hitung lebar label (estimasi berdasarkan panjang teks)
      final labelWidth = (label.length * 10).clamp(180, 300);

      // Background label dengan outline hitam
      final labelX1 = x1;
      final labelY1 = (y1 - labelHeight).clamp(0, h);
      final labelX2 = (x1 + labelWidth).clamp(0, w);
      final labelY2 = y1;

      // Outline hitam untuk label
      img.fillRect(image,
          x1: labelX1 - 2,
          y1: labelY1 - 2,
          x2: labelX2 + 2,
          y2: labelY2 + 2,
          color: img.ColorRgb8(0, 0, 0));

      // Background label (semi-transparent dengan warna kelas)
      img.fillRect(image,
          x1: labelX1, y1: labelY1, x2: labelX2, y2: labelY2, color: color);

      // Teks label (lebih besar dan bold)
      img.drawString(image, label,
          font: img.arial24,
          x: labelX1 + labelPadding,
          y: labelY1 + 8,
          color: img.ColorRgb8(255, 255, 255));
    }

    final outPath =
        src.path.replaceAll(RegExp(r'\.(jpg|jpeg|png)$'), '_detected.jpg');
    final outFile = File(outPath);
    await outFile.writeAsBytes(img.encodeJpg(image, quality: 95));
    return outFile;
  }
}
