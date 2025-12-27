import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../api/agromind_api.dart';
import '../models/models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  static const List<Widget> _widgetOptions = <Widget>[
    DecisionSupportScreen(),
    DiagnosisScreen(),
    PredictiveInsightsScreen(),
    AIScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AgroMind AI'),
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology),
            label: 'Decision',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Diagnosis',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Predictive',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Ask AI',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green[800],
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}

// --- 1. Decision Support Screen ---
class DecisionSupportScreen extends StatefulWidget {
  const DecisionSupportScreen({super.key});

  @override
  State<DecisionSupportScreen> createState() => _DecisionSupportScreenState();
}

class _DecisionSupportScreenState extends State<DecisionSupportScreen> {
  final _soilController = TextEditingController(text: 'Loamy, high organic matter');
  final _weatherController = TextEditingController(text: 'Sunny, 25°C, low humidity');
  final _marketController = TextEditingController(text: 'High demand for organic produce');
  final _historyController = TextEditingController(text: 'Corn last season, good yield');
  DecisionOutput? _result;
  bool _isLoading = false;

  Future<void> _getDecision() async {
    setState(() {
      _isLoading = true;
      _result = null;
    });

    final api = Provider.of<AgroMindApi>(context, listen: false);
    final input = DecisionInput(
      soilType: _soilController.text,
      weatherForecast: _weatherController.text,
      marketData: _marketController.text,
      cropHistory: _historyController.text,
    );

    try {
      final output = await api.getDecisionSupport(input);
      setState(() {
        _result = output;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Intelligent Decision Support', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildTextField('Soil Type', _soilController),
          _buildTextField('Weather Forecast', _weatherController),
          _buildTextField('Market Data', _marketController),
          _buildTextField('Crop History', _historyController),
          const SizedBox(height: 24),
          Center(
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _getDecision,
              icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
              label: const Text('Get Recommendation'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 30),
            const Text('AgroMind AI Recommendation:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
            _buildResultCard('Crop Recommendation', _result!.cropRecommendation, Icons.grass),
            _buildResultCard('Fertilizer Recommendation', _result!.fertilizerRecommendation, Icons.science),
            _buildResultCard('Irrigation Schedule', _result!.irrigationSchedule, Icons.water_drop),
            _buildResultCard('Harvest Time Estimate', _result!.harvestTimeEstimate, Icons.schedule),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildResultCard(String title, String content, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(top: 10),
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(content),
      ),
    );
  }
}

// --- 2. Diagnosis Screen ---
class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  DiagnosisOutput? _result;
  bool _isLoading = false;
  XFile? _imageFile;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
        _result = null;
      });
    }
  }

  Future<void> _diagnoseImage() async {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image first.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });

    final api = Provider.of<AgroMindApi>(context, listen: false);

    try {
      final output = await api.diagnoseCropImage(_imageFile!);
      setState(() {
        _result = output;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('Crop Monitoring & Diagnosis', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.photo_library),
            label: const Text('Select Crop Image'),
          ),
          const SizedBox(height: 10),
          Text(_imageFile == null ? 'No image selected.' : 'Image selected: ${_imageFile!.name}'),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _isLoading || _imageFile == null ? null : _diagnoseImage,
            icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search),
            label: const Text('Diagnose'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 30),
            const Text('Diagnosis Result:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
            _buildDiagnosisCard('Disease/Pest Detected', _result!.diseaseDetected, Icons.bug_report),
            _buildDiagnosisCard('Confidence Score', '${(_result!.confidenceScore * 100).toStringAsFixed(1)}%', Icons.check_circle),
            _buildDiagnosisCard('Suggested Treatment', _result!.suggestedTreatment, Icons.medical_services),
          ],
        ],
      ),
    );
  }

  Widget _buildDiagnosisCard(String title, String content, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(top: 10),
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: Colors.red),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(content),
      ),
    );
  }
}

// --- 3. Predictive Insights Screen ---
class PredictiveInsightsScreen extends StatefulWidget {
  const PredictiveInsightsScreen({super.key});

  @override
  State<PredictiveInsightsScreen> createState() => _PredictiveInsightsScreenState();
}

class _PredictiveInsightsScreenState extends State<PredictiveInsightsScreen> {
  final _cropController = TextEditingController(text: 'Wheat');
  final _plantingController = TextEditingController(text: '2024-03-15');
  final _growthController = TextEditingController(text: 'Flowering');
  final _historyController = TextEditingController(text: '5.2, 5.5, 5.1'); // Example historical yields
  PredictionOutput? _result;
  bool _isLoading = false;

  Future<void> _getPrediction() async {
    setState(() {
      _isLoading = true;
      _result = null;
    });

    final api = Provider.of<AgroMindApi>(context, listen: false);
    
    // Parse historical yield data
    final historicalYields = _historyController.text
        .split(',')
        .map((s) => double.tryParse(s.trim()) ?? 0.0)
        .where((d) => d > 0)
        .toList();

    final input = PredictionInput(
      cropType: _cropController.text,
      plantingDate: _plantingController.text,
      currentGrowthStage: _growthController.text,
      historicalYieldData: historicalYields,
    );

    try {
      final output = await api.predictYield(input);
      setState(() {
        _result = output;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Predictive Insights', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildTextField('Crop Type', _cropController),
          _buildTextField('Planting Date (YYYY-MM-DD)', _plantingController),
          _buildTextField('Current Growth Stage', _growthController),
          _buildTextField('Historical Yields (comma-separated)', _historyController),
          const SizedBox(height: 24),
          Center(
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _getPrediction,
              icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.trending_up),
              label: const Text('Get Prediction'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 30),
            const Text('Prediction Results:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            _buildPredictionCard('Yield Forecast', '${_result!.yieldForecast.toStringAsFixed(2)} tons/hectare', Icons.bar_chart),
            _buildPredictionCard('Water Needs (Next Week)', '${_result!.waterNeedsNextWeek.toStringAsFixed(1)} mm', Icons.opacity),
            _buildPredictionCard('Weather Impact', _result!.weatherImpactSummary, Icons.cloud),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildPredictionCard(String title, String content, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(top: 10),
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(content),
      ),
    );
  }
}

// --- 4. AI Screen (LLM Interface) ---
class AIScreen extends StatefulWidget {
  const AIScreen({super.key});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  final _queryController = TextEditingController(text: 'How much irrigation is needed for corn during the flowering stage?');
  LLMResponse? _result;
  bool _isLoading = false;

  Future<void> _askAi() async {
    if (_queryController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _result = null;
    });

    final api = Provider.of<AgroMindApi>(context, listen: false);
    final input = LLMQuery(query: _queryController.text);

    try {
      final output = await api.askAi(input);
      setState(() {
        _result = output;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ask AgroMind AI (Context-Aware Interface)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _queryController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Your Question',
              hintText: 'e.g., What are the early signs of rust disease in wheat?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _askAi,
              icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.question_answer),
              label: const Text('Ask'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: 30),
            const Text('AI Answer:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.purple)),
            Card(
              margin: const EdgeInsets.only(top: 10),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_result!.answer, style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 10),
                    Text('Source: ${_result!.source}', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
