import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ImageController extends GetxController {
  // Observable variables
  final Rx<File?> selectedImage = Rx<File?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isAnalyzing = false.obs;
  final RxString analysisResult = ''.obs;
  final ImagePicker _picker = ImagePicker();
  final Gemini _gemini = Gemini.instance;

  // Getters
  File? get currentImage => selectedImage.value;
  bool get hasImage => selectedImage.value != null;
  bool get loading => isLoading.value;
  bool get analyzing => isAnalyzing.value;
  String get analysis => analysisResult.value;
  bool get hasAnalysis => analysisResult.value.isNotEmpty;

  // Pick image from camera
  Future<void> pickImageFromCamera() async {
    try {
      isLoading.value = true;
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        selectedImage.value = File(image.path);
        Get.snackbar(
          'Success',
          'Image captured successfully!',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to capture image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Pick image from gallery
  Future<void> pickImageFromGallery() async {
    try {
      isLoading.value = true;
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        selectedImage.value = File(image.path);
        Get.snackbar(
          'Success',
          'Image selected successfully!',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to select image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Clear selected image
  void clearImage() {
    selectedImage.value = null;
    Get.snackbar(
      'Cleared',
      'Image cleared successfully!',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }

  // Show image picker bottom sheet
  void showImagePickerBottomSheet() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Wrap(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: const Text(
                'Select Image Source',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Camera'),
              onTap: () {
                Get.back();
                pickImageFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Gallery'),
              onTap: () {
                Get.back();
                pickImageFromGallery();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  // Get image file size in KB
  String getImageSize() {
    if (selectedImage.value != null) {
      final sizeInBytes = selectedImage.value!.lengthSync();
      final sizeInKB = sizeInBytes / 1024;
      return '${sizeInKB.toStringAsFixed(2)} KB';
    }
    return '0 KB';
  }

  // Get image path
  String getImagePath() {
    return selectedImage.value?.path ?? 'No image selected';
  }

  // Analyze plant disease using Gemini AI
  Future<void> analyzePlantDisease() async {
    if (!hasImage) {
      Get.snackbar(
        'No Image',
        'Please select an image first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
      return;
    }

    try {
      isAnalyzing.value = true;
      analysisResult.value = '';

      const prompt = '''
Analyze this plant image and provide detailed information in the following format:

**Plant Identification:**
- What type of plant is this?
- Scientific name (if identifiable)
- Common characteristics

**Disease Detection:**
- Is there any disease, pest, or health issue visible?
- What specific disease/problem is it (if any)?
- Severity level (Mild/Moderate/Severe)
- Confidence level of diagnosis

**Symptoms:**
- List all visible symptoms
- Affected plant parts
- Color changes or abnormalities
- Any patterns observed

**Treatment:**
- Immediate actions to take
- Organic/Natural treatments
- Chemical treatments (if necessary)
- Step-by-step treatment plan
- Expected recovery time

**Care Instructions:**
- Optimal watering schedule
- Light requirements
- Soil conditions needed
- Fertilization recommendations
- Prevention methods for future
- General maintenance tips

Please format your response clearly with the exact section headers shown above (including **). Be specific and practical in your recommendations. If the plant appears healthy, provide general care tips in each section.
''';

      final result = await _gemini.textAndImage(
        text: prompt,
        images: [await selectedImage.value!.readAsBytes()],
      );

      String responseText = '';

      if (result != null &&
          result.content != null &&
          result.content!.parts != null &&
          result.content!.parts!.isNotEmpty) {
        final parts = result.content!.parts!;
        final buffer = StringBuffer();

        for (final part in parts) {
          if (part is TextPart) {
            buffer.writeln(part.text);
          } else {
            buffer.writeln(part.toString()); // fallback
          }
        }

        responseText = buffer.toString();
      }

      analysisResult.value = responseText.isNotEmpty
          ? responseText.trim()
          : 'Analysis completed but no readable response';

      Get.snackbar(
        'Analysis Complete',
        'Plant disease analysis finished successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      analysisResult.value = '';
      Get.snackbar(
        'Analysis Failed',
        'Failed to analyze image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isAnalyzing.value = false;
    }
  }

  // Clear analysis result
  void clearAnalysis() {
    analysisResult.value = '';
  }

  // Clear both image and analysis
  void clearAll() {
    selectedImage.value = null;
    analysisResult.value = '';
    Get.snackbar(
      'Cleared',
      'Image and analysis cleared successfully!',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }

  // Parse analysis into sections
  Map<String, String> get analysisSections {
    if (analysisResult.value.isEmpty) return {};

    final analysis = analysisResult.value;
    final sections = <String, String>{};

    // Define section patterns to look for
    final sectionPatterns = {
      'Plant Identification': ['plant identification', 'plant type', 'species'],
      'Disease Detection': [
        'disease detection',
        'disease',
        'health issue',
        'problem',
      ],
      'Symptoms': ['symptoms', 'visible symptoms', 'signs'],
      'Treatment': ['treatment', 'recommendations', 'cure', 'remedy'],
      'Care Instructions': [
        'care',
        'watering',
        'light',
        'soil',
        'fertilization',
      ],
    };

    try {
      // Split analysis by common separators
      final lines = analysis.split('\n');
      String currentSection = '';
      String currentContent = '';

      for (String line in lines) {
        final lowerLine = line.toLowerCase().trim();
        bool foundSection = false;

        // Check if this line starts a new section
        for (var entry in sectionPatterns.entries) {
          for (var pattern in entry.value) {
            if (lowerLine.contains(pattern) &&
                (lowerLine.contains(':') ||
                    lowerLine.contains('**') ||
                    lowerLine.startsWith('#'))) {
              // Save previous section if exists
              if (currentSection.isNotEmpty &&
                  currentContent.trim().isNotEmpty) {
                sections[currentSection] = currentContent.trim();
              }
              // Start new section
              currentSection = entry.key;
              currentContent = '';
              foundSection = true;
              break;
            }
          }
          if (foundSection) break;
        }

        if (!foundSection && currentSection.isNotEmpty) {
          // Add content to current section
          if (line.trim().isNotEmpty) {
            currentContent += line + '\n';
          }
        }
      }

      // Add the last section
      if (currentSection.isNotEmpty && currentContent.trim().isNotEmpty) {
        sections[currentSection] = currentContent.trim();
      }

      // If no sections were found, create a general section
      if (sections.isEmpty) {
        sections['Analysis Results'] = analysis;
      }
    } catch (e) {
      sections['Analysis Results'] = analysis;
    }

    return sections;
  }
}
