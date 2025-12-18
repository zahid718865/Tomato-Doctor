import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tflite/flutter_tflite.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'disease_data.dart'; // Import your database file

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _image;
  List? _outputs;
  bool _loading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loading = true;
    loadModel().then((value) {
      setState(() {
        _loading = false;
      });
    });
  }

  loadModel() async {
    await Tflite.loadModel(
      model: "assets/tomato_disease_model.tflite",
      labels: "assets/labels.txt",
      numThreads: 1,
    );
  }

  // --- SMART CLASSIFICATION LOGIC ---
  classifyImage(File image) async {
var output = await Tflite.runModelOnImage(
      path: image.path,
      numResults: 10,     // 🔥 CHANGE #1 (number of classes)
      threshold: 0.0,     // 🔥 CHANGE #2 (raw confidence)
      imageMean: 127.5,
      imageStd: 127.5,
    );


    List? finalOutput;

    // 🛡️ GATEKEEPER LOGIC
    // If the model is not 85% sure, reject the image.
    if (output != null && output.isNotEmpty) {
      double confidence = output[0]['confidence'];
      if (confidence > 0.85) {
        finalOutput = output;
      } else {
        finalOutput = []; // Empty list triggers "Invalid Image"
      }
    }

    setState(() {
      _loading = false;
      _outputs = finalOutput;
    });
  }

  pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image == null) return;

    setState(() {
      _loading = true;
      _image = File(image.path);
      _outputs = null;
    });

    await classifyImage(_image!);
  }

  @override
  void dispose() {
    Tflite.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine state
    bool isInvalid = _outputs != null && _outputs!.isEmpty;
    bool hasResult = _outputs != null && _outputs!.isNotEmpty;

    // Get Data
    String label = hasResult ? _outputs![0]["label"] : "";
    double confidence = hasResult ? _outputs![0]["confidence"] : 0.0;
    Map<String, String> data = hasResult ? (DiseaseData.info[label] ?? {}) : {};

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_hospital_rounded, size: 24),
            SizedBox(width: 8),
            Text('Tomato Doctor', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // --- IMAGE CONTAINER ---
            _buildImageContainer(),

            const SizedBox(height: 30),

            // --- DYNAMIC CONTENT ---
            if (isInvalid)
              _buildInvalidCard()
            else if (hasResult)
              _buildDiagnosisReport(data, confidence),

            if (!hasResult && !isInvalid)
              const Text("Select an image to analyze", style: TextStyle(color: Colors.grey)),

            const SizedBox(height: 80),
          ],
        ),
      ),

      // --- FLOATING ACTION BUTTONS ---
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            Expanded(
              child: FloatingActionButton.extended(
                heroTag: "btn1",
                onPressed: () => pickImage(ImageSource.camera),
                backgroundColor: const Color(0xFF2E7D32),
                elevation: 2,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text("Camera"),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FloatingActionButton.extended(
                heroTag: "btn2",
                onPressed: () => pickImage(ImageSource.gallery),
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2E7D32),
                elevation: 2,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text("Gallery"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI COMPONENT: Image Display ---
  Widget _buildImageContainer() {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: _image == null
          ? Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_rounded, size: 60, color: Colors.green.withOpacity(0.3)),
          const SizedBox(height: 16),
          const Text("Upload Leaf Photo", style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      )
          : ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.file(_image!, fit: BoxFit.cover),
      ),
    );
  }

  // --- UI COMPONENT: Invalid Image Warning ---
  Widget _buildInvalidCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE), // Light Red
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F), size: 50),
          const SizedBox(height: 12),
          const Text(
            "Detection Failed",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFC62828)),
          ),
          const SizedBox(height: 8),
          Text(
            "The AI is not confident (Confidence < 85%).\nThis does not look like a clear Tomato Leaf.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.red[900], height: 1.4),
          ),
        ],
      ),
    );
  }

  // --- UI COMPONENT: Diagnosis Report ---
  Widget _buildDiagnosisReport(Map<String, String> data, double confidence) {
    bool isHealthy = data['name'] == 'Healthy Plant';
    Color themeColor = isHealthy ? Colors.green : Colors.orange;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          "Diagnosis Report",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1),
        ),
        const SizedBox(height: 8),

        // Disease Name
        Text(
          data['name'] ?? "Unknown",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: isHealthy ? Colors.green[800] : Colors.black87,
          ),
        ),

        // Confidence Bar
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: LinearPercentIndicator(
                lineHeight: 10.0,
                percent: confidence,
                backgroundColor: Colors.grey[200],
                progressColor: themeColor,
                barRadius: const Radius.circular(10),
                animation: true,
                animationDuration: 1000,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              "${(confidence * 100).toStringAsFixed(1)}%",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700]),
            ),
          ],
        ),

        const SizedBox(height: 30),

        // Expandable Advice Cards (Cleaner UI)
        _buildExpandableCard(
          icon: Icons.search_rounded,
          color: Colors.orange,
          title: "Symptoms",
          content: data['symptoms']!,
          initiallyExpanded: true,
        ),
        const SizedBox(height: 12),
        _buildExpandableCard(
          icon: Icons.medication_rounded,
          color: Colors.blue,
          title: "Recommended Cure",
          content: data['cure']!,
          initiallyExpanded: true,
        ),
        const SizedBox(height: 12),
        _buildExpandableCard(
          icon: Icons.shield_rounded,
          color: Colors.green,
          title: "Prevention",
          content: data['prevention']!,
          initiallyExpanded: false,
        ),
      ],
    );
  }

  // Helper for Expandable Cards
  Widget _buildExpandableCard({
    required IconData icon,
    required Color color,
    required String title,
    required String content,
    required bool initiallyExpanded,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(
              content,
              style: TextStyle(fontSize: 15, color: Colors.grey[700], height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}