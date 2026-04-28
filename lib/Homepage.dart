import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:new_app/controllers/image_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the controller
    final ImageController imageController = Get.put(ImageController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('GetX Image Picker Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Obx(
            () => imageController.hasImage
                ? IconButton(
                    onPressed: imageController.clearImage,
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear Image',
                  )
                : const SizedBox(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Image Display Container
                Obx(
                  () => Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: imageController.hasImage
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              imageController.currentImage!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image, size: 80, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'No image selected',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 32),
                // Action Buttons
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: imageController.loading
                            ? null
                            : imageController.showImagePickerBottomSheet,
                        icon: imageController.loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.add_a_photo),
                        label: Text(
                          imageController.loading ? 'Loading...' : 'Pick Image',
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                      if (imageController.hasImage)
                        ElevatedButton.icon(
                          onPressed: imageController.clearAll,
                          icon: const Icon(Icons.clear),
                          label: const Text('Clear All'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Image Info Card
                // Obx(
                //   () => imageController.hasImage
                //       ? Container(
                //           margin: const EdgeInsets.only(top: 24),
                //           child: Card(
                //             child: Padding(
                //               padding: const EdgeInsets.all(16.0),
                //               child: Column(
                //                 crossAxisAlignment: CrossAxisAlignment.start,
                //                 children: [
                //                   const Text(
                //                     'Image Info:',
                //                     style: TextStyle(
                //                       fontSize: 16,
                //                       fontWeight: FontWeight.bold,
                //                     ),
                //                   ),
                //                   const SizedBox(height: 8),
                //                   Text(
                //                     'Path: ${imageController.getImagePath()}',
                //                   ),
                //                   Text(
                //                     'Size: ${imageController.getImageSize()}',
                //                   ),
                //                 ],
                //               ),
                //             ),
                //           ),
                //         )
                //       : const SizedBox(),
                // ),
                // Plant Disease Analysis Section
                Obx(
                  () => imageController.hasImage
                      ? Container(
                          margin: const EdgeInsets.only(top: 16),
                          child: Column(
                            children: [
                              // Analysis Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: imageController.analyzing
                                      ? null
                                      : imageController.analyzePlantDisease,
                                  icon: imageController.analyzing
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.local_hospital),
                                  label: Text(
                                    imageController.analyzing
                                        ? 'Analyzing Plant...'
                                        : 'Analyze Plant Disease',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Analysis Results
                              Obx(
                                () => imageController.hasAnalysis
                                    ? Column(
                                        children: [
                                          // Header with clear button
                                          Card(
                                            color: Colors.green[50],
                                            child: Padding(
                                              padding: const EdgeInsets.all(
                                                16.0,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  const Row(
                                                    children: [
                                                      Icon(
                                                        Icons.analytics,
                                                        color: Colors.green,
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'AI Plant Analysis Results',
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.green,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  IconButton(
                                                    onPressed: imageController
                                                        .clearAnalysis,
                                                    icon: const Icon(
                                                      Icons.clear,
                                                      size: 20,
                                                    ),
                                                    tooltip: 'Clear Analysis',
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          // Analysis sections
                                          ...imageController
                                              .analysisSections
                                              .entries
                                              .map(
                                                (entry) => _buildAnalysisCard(
                                                  entry.key,
                                                  entry.value,
                                                  _getSectionIcon(entry.key),
                                                  _getSectionColor(entry.key),
                                                ),
                                              )
                                              .toList(),
                                        ],
                                      )
                                    : const SizedBox(),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox(),
                ),
              ],
            ),
          ),
        ),
      ),

      // Floating Action Button for AI analysis or quick camera
      floatingActionButton: Obx(
        () => imageController.hasImage
            ? FloatingActionButton.extended(
                onPressed: imageController.analyzing
                    ? null
                    : imageController.analyzePlantDisease,
                icon: imageController.analyzing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.psychology),
                label: Text(
                  imageController.analyzing ? 'Analyzing...' : 'AI Analyze',
                ),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              )
            : FloatingActionButton(
                onPressed: imageController.loading
                    ? null
                    : imageController.pickImageFromCamera,
                tooltip: 'Take Photo',
                child: imageController.loading
                    ? const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      )
                    : const Icon(Icons.camera_alt),
              ),
      ),
    );
  }

  // Helper method to build individual analysis cards
  Widget _buildAnalysisCard(
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withOpacity(0.2)),
                ),
                child: Text(
                  content,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to get section-specific icons
  IconData _getSectionIcon(String sectionTitle) {
    switch (sectionTitle.toLowerCase()) {
      case 'plant identification':
        return Icons.grass;
      case 'disease detection':
        return Icons.bug_report;
      case 'symptoms':
        return Icons.visibility;
      case 'treatment':
        return Icons.medical_services;
      case 'care instructions':
        return Icons.eco;
      default:
        return Icons.info;
    }
  }

  // Helper method to get section-specific colors
  Color _getSectionColor(String sectionTitle) {
    switch (sectionTitle.toLowerCase()) {
      case 'plant identification':
        return Colors.green;
      case 'disease detection':
        return Colors.red;
      case 'symptoms':
        return Colors.orange;
      case 'treatment':
        return Colors.blue;
      case 'care instructions':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}
