import 'package:flutter/material.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

void main() => runApp(const ExamApp());

class ExamApp extends StatelessWidget {
  const ExamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exam Score Predictor',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const PredictorPage(),
    );
  }
}

class PredictorPage extends StatefulWidget {
  const PredictorPage({super.key});

  @override
  State<PredictorPage> createState() => _PredictorPageState();
}

class _PredictorPageState extends State<PredictorPage> {
  // TFLite Interpreter: model ko chalane wala engine
  Interpreter? _interpreter;

  // Text boxes ke controllers (user ki input padhne ke liye)
  final _hoursCtrl = TextEditingController();
  final _attendanceCtrl = TextEditingController();
  final _previousCtrl = TextEditingController();

  String _result = '';
  String _grade = '';

  @override
  void initState() {
    super.initState();
    _loadModel(); // app khulte hi model load
  }

  // STEP 1: Model load karna (assets folder se Interpreter banana)
  Future<void> _loadModel() async {
    try {
      _interpreter =
          await Interpreter.fromAsset('assets/exam_predictor.tflite');
      setState(() {});
    } catch (e) {
      setState(() => _result = 'Model load error: $e');
    }
  }

  // STEP 2: Prediction
  void _predict() {
    // Validation: khali ya ghalat input par crash na ho
    final h = double.tryParse(_hoursCtrl.text.trim());
    final a = double.tryParse(_attendanceCtrl.text.trim());
    final p = double.tryParse(_previousCtrl.text.trim());

    if (h == null || a == null || p == null) {
      setState(() {
        _result = 'Please fill all fields with valid numbers';
        _grade = '';
      });
      return;
    }
    if (h < 0 || h > 10 || a < 0 || a > 100 || p < 0 || p > 100) {
      setState(() {
        _result = 'Hours: 0-10, Attendance: 0-100, Previous: 0-100';
        _grade = '';
      });
      return;
    }
    if (_interpreter == null) {
      setState(() => _result = 'Model not loaded yet');
      return;
    }

    // Input prepare: shape [1][3]
    // Scaling bilkul wohi jo Colab training mein thi
    final input = [
      [h / 10, a / 100, p / 100]
    ];

    // Output buffer: shape [1][1]
    final output = List.generate(1, (_) => List.filled(1, 0.0));

    // Inference: model chalao
    _interpreter!.run(input, output);

    // Output interpret: scaling wapis (x100) aur 0-100 mein clamp
    final marks = (output[0][0] * 100).clamp(0.0, 100.0);

    setState(() {
      _result = 'Predicted Marks: ${marks.toStringAsFixed(1)} / 100';
      _grade = _gradeFor(marks);
    });
  }

  // Marks se grade
  String _gradeFor(double m) {
    if (m >= 85) return 'Grade A - Excellent!';
    if (m >= 70) return 'Grade B - Good';
    if (m >= 55) return 'Grade C - Average, study more';
    if (m >= 40) return 'Grade D - Needs improvement';
    return 'Grade F - At risk, work hard!';
  }

  @override
  void dispose() {
    _interpreter?.close(); // memory free
    _hoursCtrl.dispose();
    _attendanceCtrl.dispose();
    _previousCtrl.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Exam Score Predictor')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field(_hoursCtrl, 'Study Hours per day (0-10)'),
            _field(_attendanceCtrl, 'Attendance % (0-100)'),
            _field(_previousCtrl, 'Previous Score (0-100)'),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _predict,
                child: const Text('Predict'),
              ),
            ),
            const SizedBox(height: 24),
            Text(_result,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(_grade,
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}