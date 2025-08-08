import 'dart:html' as html;
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dotted_border/dotted_border.dart';

import '../../services/local_storage.dart';

class DentalImageUploadPage extends StatefulWidget {
  @override
  _DentalImageUploadPageState createState() => _DentalImageUploadPageState();
}

class _DentalImageUploadPageState extends State<DentalImageUploadPage> {
  Uint8List? _imageData;
  String? _uploadResult;
  bool _isLoading = false;
  String? _selectedGender;
  String _patientNotes = '';
  String? _selectedAge;

  final _patientNameController = TextEditingController();
  final _patientIdController = TextEditingController();

  void _pickImage() {
    final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final file = uploadInput.files?.first;
      if (file != null) {
        final reader = html.FileReader();
        reader.readAsArrayBuffer(file);
        reader.onLoadEnd.listen((e) {
          setState(() {
            _imageData = reader.result as Uint8List;
            _uploadResult = null;
          });
        });
      }
    });
  }

  Future<void> _uploadImage() async {
    if (_imageData == null) {
      setState(() {
        _uploadResult = 'Please select an image first.';
      });
      return;
    }
    if (_patientNameController.text.isEmpty ||
        _patientIdController.text.isEmpty ||
        _selectedGender == null ||
        _selectedAge == null) {
      setState(() {
        _uploadResult = 'Please fill all patient information fields.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _uploadResult = null;
    });

    final uri = Uri.parse('http://localhost:8000/patients/add/');
    final request = http.MultipartRequest('POST', uri);
    final token = WebLocalStorage.getToken();

    if (token == null) {
      setState(() {
        _uploadResult = 'Error: User is not logged in.';
      });
      return;
    }

    request.headers['Authorization'] = 'Token $token';


    request.files.add(
      http.MultipartFile.fromBytes('image', _imageData!, filename: 'upload.jpg'),
    );

    request.fields['name'] = _patientNameController.text.trim();
    request.fields['patient_id'] = _patientIdController.text.trim();
    request.fields['age'] = _selectedAge!.trim();
    request.fields['gender'] = _selectedGender!.trim();
    request.fields['info'] = _patientNotes.trim();

    try {
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      setState(() {
        _uploadResult = responseBody;
      });
    } catch (e) {
      setState(() {
        _uploadResult = 'Upload failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _patientIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String _parseAnalysisResult(String responseText) {
      try {
        final decoded = jsonDecode(responseText);
        return decoded['analysis'] ?? 'No analysis result.';
      } catch (e) {
        return responseText;
      }
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_imageData == null)
              DottedBorder(
                borderType: BorderType.RRect,
                radius: const Radius.circular(16),
                dashPattern: [8, 4],
                color: Colors.blue.shade100,
                strokeWidth: 2,
                child: Container(
                  width: 400,
                  height: 200,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: _pickImage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5CE1E6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: const Text(
                          'Select Image',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Upload dental radiographs and analyze them\nfor cavities, bone loss, and more.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black45,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

            if (_imageData != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Image.memory(
                      _imageData!,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: _pickImage,
                    child: const Text('Select Another Image'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5CE1E6),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Container(
                    width: 500,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Enter your patient information:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextField(
                          controller: _patientNameController,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            filled: true,
                            fillColor: Color(0xFFF5F5F5),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),

                        TextField(
                          controller: _patientIdController,
                          decoration: const InputDecoration(
                            labelText: 'Patient ID',
                            filled: true,
                            fillColor: Color(0xFFF5F5F5),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Text("Gender:"),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Radio<String>(
                              value: 'female',
                              groupValue: _selectedGender,
                              onChanged: (value) {
                                setState(() {
                                  _selectedGender = value;
                                });
                              },
                            ),
                            const Text('female'),
                            const SizedBox(width: 20),
                            Radio<String>(
                              value: 'male',
                              groupValue: _selectedGender,
                              onChanged: (value) {
                                setState(() {
                                  _selectedGender = value;
                                });
                              },
                            ),
                            const Text('male'),
                          ],
                        ),
                        const SizedBox(height: 16),

                        const Text("Age Group:"),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Radio<String>(
                              value: 'child',
                              groupValue: _selectedAge,
                              onChanged: (value) {
                                setState(() {
                                  _selectedAge = value;
                                });
                              },
                            ),
                            const Text('child'),
                            const SizedBox(width: 20),
                            Radio<String>(
                              value: 'teen',
                              groupValue: _selectedAge,
                              onChanged: (value) {
                                setState(() {
                                  _selectedAge = value;
                                });
                              },
                            ),
                            const Text('teen'),
                            const SizedBox(width: 20),
                            Radio<String>(
                              value: 'adult',
                              groupValue: _selectedAge,
                              onChanged: (value) {
                                setState(() {
                                  _selectedAge = value;
                                });
                              },
                            ),
                            const Text('adult'),
                          ],
                        ),
                        const SizedBox(height: 16),

                        TextField(
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Additional information:',
                            hintText:
                            'Please share any relevant details or specific concerns about the scan, such as symptoms...',
                            filled: true,
                            fillColor: Color(0xFFF5F5F5),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            _patientNotes = value;
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: _uploadImage,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload Image and Data'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF07BBBB),
                      padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 24),

            if (_uploadResult != null)
              Text(
                'Analysis Result: ${_parseAnalysisResult(_uploadResult!)}',
                style: TextStyle(
                  color: _uploadResult!.toLowerCase().contains('failed')
                      ? Colors.red
                      : Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
