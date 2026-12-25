import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/mudra.dart';
import '../services/mudra_prediction_service.dart';
import '../services/improvements_service.dart';
import '../services/mudra_storage_service.dart';
import '../models/mudra_improvement.dart';

class PracticeMudraScreen extends StatefulWidget {
  final Mudra mudra;

  const PracticeMudraScreen({super.key, required this.mudra});

  @override
  State<PracticeMudraScreen> createState() => _PracticeMudraScreenState();
}

class _PracticeMudraScreenState extends State<PracticeMudraScreen> {
  File? _selectedImage;
  PredictionResult? _predictionResult;
  MudraImprovement? _mudraImprovement;
  bool _isLoading = false;
  bool _hasMarkedComplete = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showImageSourceDialog();
    });
  }

  Future<void> _markMudraComplete() async {
    if (_hasMarkedComplete) return;

    final confidence = _predictionResult?.confidence.toInt() ?? 0;

    setState(() {
      _hasMarkedComplete = true;
    });

    // Save completion to local storage
    await MudraStorageService.markMudraComplete(
      widget.mudra.name,
      confidence,
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Upload your ${widget.mudra.name}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSourceOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                _buildSourceOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
        decoration: BoxDecoration(
          color: Colors.deepOrange.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.deepOrange.shade100),
        ),
        child: Column(
          children: [
            Icon(icon, size: 48, color: Colors.deepOrange),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _predictionResult = null;
        });
        _predictMudra();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _predictMudra() async {
    if (_selectedImage == null) return;

    setState(() {
      _isLoading = true;
    });

    final result = await MudraPredictionService.predictMudra(_selectedImage!);

    if (result.success) {
      // Check if detected mudra matches expected mudra
      final isCorrect = result.prediction.toLowerCase() ==
          widget.mudra.name.toLowerCase();

      // If correct, load improvements for detected mudra
      // If incorrect, load improvements for expected mudra (what they should practice)
      final mudraToImprove = isCorrect ? result.prediction : widget.mudra.name;
      final improvement = await ImprovementsService.getImprovementForMudra(
        mudraToImprove,
      );

      setState(() {
        _predictionResult = result;
        _mudraImprovement = improvement;
        _isLoading = false;
      });
    } else {
      setState(() {
        _predictionResult = result;
        _mudraImprovement = null;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Practice ${widget.mudra.name}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepOrange,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_selectedImage != null) ...[
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      _selectedImage!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              if (_isLoading) ...[
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: Colors.deepOrange),
                      SizedBox(height: 16),
                      Text(
                        'Analyzing your mudra...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_predictionResult != null && !_isLoading) ...[
                _buildResultCard(),
                if (_predictionResult!.success && _mudraImprovement != null) ...[
                  const SizedBox(height: 16),
                  _buildImprovementsCard(),
                ],
              ],
              if (_selectedImage == null && !_isLoading) ...[
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No image selected',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              _buildActionButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final isCorrect = _predictionResult!.success &&
        _predictionResult!.prediction.toLowerCase() ==
            widget.mudra.name.toLowerCase();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _predictionResult!.success
            ? (isCorrect ? Colors.green.shade50 : Colors.orange.shade50)
            : Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _predictionResult!.success
              ? (isCorrect ? Colors.green.shade200 : Colors.orange.shade200)
              : Colors.red.shade200,
        ),
      ),
      child: Column(
        children: [
          Icon(
            _predictionResult!.success
                ? (isCorrect ? Icons.check_circle : Icons.info)
                : Icons.error,
            size: 48,
            color: _predictionResult!.success
                ? (isCorrect ? Colors.green : Colors.orange)
                : Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            _predictionResult!.success
                ? (isCorrect ? 'Perfect!' : 'Close!')
                : 'Error',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: _predictionResult!.success
                  ? (isCorrect ? Colors.green.shade700 : Colors.orange.shade700)
                  : Colors.red.shade700,
            ),
          ),
          const SizedBox(height: 8),
          if (_predictionResult!.success) ...[
            Text(
              'Detected: ${_predictionResult!.prediction}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Confidence: ${_predictionResult!.confidence.toStringAsFixed(2)}%',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            if (!isCorrect) ...[
              const SizedBox(height: 12),
              Text(
                'Expected: ${widget.mudra.name}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ] else ...[
            Text(
              _predictionResult!.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.red.shade700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImprovementsCard() {
    final confidence = _predictionResult!.confidence.toInt();

    // Check if detected mudra matches expected mudra
    final isCorrect = _predictionResult!.prediction.toLowerCase() ==
        widget.mudra.name.toLowerCase();

    // Only show "Excellent" if confidence >= 80 AND mudra is correct
    if (confidence >= 80 && isCorrect) {
      if (!_hasMarkedComplete) {
        _markMudraComplete();
      }
      
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.green.shade200, width: 2),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.celebration,
                  color: Colors.green.shade700,
                  size: 40,
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Excellent! Your mudra is performed perfectly!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    '+10 Points • Mudra Completed!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // If mudra is incorrect, treat it as low confidence for improvement suggestions
    final effectiveConfidence = isCorrect ? confidence : 0;
    final improvements = _mudraImprovement!.getImprovementsForConfidence(effectiveConfidence);

    final Color confidenceColor;
    if (isCorrect && confidence >= 60) {
      confidenceColor = Colors.orange;
    } else if (isCorrect && confidence >= 40) {
      confidenceColor = Colors.deepOrange;
    } else {
      confidenceColor = Colors.red;
    }

    // Determine the title based on whether mudra is correct or not
    final String improvementTitle = isCorrect
        ? 'How to Improve'
        : 'How to perform ${widget.mudra.name}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: confidenceColor.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: Colors.amber.shade700,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  improvementTitle,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: confidenceColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _mudraImprovement!.getConfidenceRangeLabel(confidence),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: confidenceColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          if (!isCorrect) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You detected ${_predictionResult!.prediction}. Here\'s how to correctly perform ${widget.mudra.name}:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          ...improvements.asMap().entries.map((entry) {
            final index = entry.key;
            final suggestion = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: confidenceColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: confidenceColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      suggestion,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    // Check if mudra is completed (correct and confidence >= 80)
    final bool isMudraCompleted = _predictionResult != null &&
        _predictionResult!.success &&
        _predictionResult!.confidence.toInt() >= 80 &&
        _predictionResult!.prediction.toLowerCase() == widget.mudra.name.toLowerCase();

    if (isMudraCompleted) {
      // Show "Done" button when mudra is completed
      return ElevatedButton.icon(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(Icons.check_circle, size: 24),
        label: const Text(
          'Done',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
        ),
      );
    } else {
      // Show "Upload Image" or "Try Another" button
      return ElevatedButton.icon(
        onPressed: _showImageSourceDialog,
        icon: const Icon(Icons.add_a_photo, size: 24),
        label: Text(
          _selectedImage == null ? 'Upload Image' : 'Try Another',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
        ),
      );
    }
  }
}
