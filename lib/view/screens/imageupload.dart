import 'dart:html' as html;
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dotted_border/dotted_border.dart';
import 'package:image/image.dart' as img;
import '../../services/local_storage.dart';
import '../../assets/l10n/app_localizations.dart'; // تأكد من إضافة هذا الاستيراد

class DentalImageUploadPage extends StatefulWidget {
  final Function(Map<String, dynamic>) onAnalysisComplete;
  final Map<String, dynamic>? initialPatientData;

  DentalImageUploadPage({
    required this.onAnalysisComplete,
    this.initialPatientData,
  });

  @override
  _DentalImageUploadPageState createState() => _DentalImageUploadPageState();
}

class _DentalImageUploadPageState extends State<DentalImageUploadPage> {
  Uint8List? _imageData;
  String? _uploadResult;
  bool _isLoading = false;
  String _patientNotes = '';
  Uint8List? _analyzedImage;
  String? _diagnosisResult;

  final _patientNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  // تحميل البيانات المحفوظة مسبقاً
  void _loadSavedData() {
    if (widget.initialPatientData != null) {
      _patientNameController.text = widget.initialPatientData!['name'] ?? '';
      _patientNotes = widget.initialPatientData!['info'] ?? '';
      _imageData = widget.initialPatientData!['imageData'];
    }
  }

  // حفظ البيانات الحالية
  Map<String, dynamic> _getCurrentData() {
    return {
      'name': _patientNameController.text,
      'info': _patientNotes,
      'imageData': _imageData,
    };
  }

  void _pickImage() async {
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

  Future<Map<String, dynamic>> _analyzeImage() async {
    if (_imageData == null) return {};

    setState(() {
      _isLoading = true;
    });

    try {
      // محاكاة للاتصال بنموذج الذكاء الاصطناعي
      await Future.delayed(const Duration(seconds: 3));

      // محاكاة لإنشاء صورة مع التحديدات
      Uint8List? analyzedImage;

      // استخدام الترجمة للنتيجة
      String diagnosisResult = AppLocalizations.of(context)!.translate('diagnosis_result');

      return {
        'originalImage': _imageData!,
        'analyzedImage': analyzedImage,
        'diagnosis': diagnosisResult
      };
    } catch (e) {
      print('Error analyzing image: $e');
      return {};
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _uploadImage() async {
    if (_imageData == null) {
      setState(() {
        _uploadResult = AppLocalizations.of(context)!.translate('please_select_image');
      });
      return;
    }
    if (_patientNameController.text.isEmpty) {
      setState(() {
        _uploadResult = AppLocalizations.of(context)!.translate('please_enter_patient_name');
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
        _uploadResult = AppLocalizations.of(context)!.translate('error_not_logged_in');
      });
      return;
    }

    request.headers['Authorization'] = 'Token $token';

    request.files.add(
      http.MultipartFile.fromBytes('image', _imageData!, filename: 'upload.jpg'),
    );

    request.fields['name'] = _patientNameController.text.trim();
    request.fields['info'] = _patientNotes.trim();

    try {
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = await _analyzeImage();

        result['patientData'] = _getCurrentData();

        widget.onAnalysisComplete(result);

        // مسح البيانات بعد الإرسال الناجح
        // _clearForm();
      } else {
        setState(() {
          _uploadResult = '${AppLocalizations.of(context)!.translate('upload_failed')}: $responseBody';
        });
      }
    } catch (e) {
      setState(() {
        _uploadResult = '${AppLocalizations.of(context)!.translate('upload_failed')}: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // مسح النموذج بعد الإرسال الناجح
  void _clearForm() {
    setState(() {
      _patientNameController.clear();
      _patientNotes = '';
      _imageData = null;
    });
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String _parseAnalysisResult(String responseText) {
      try {
        final decoded = jsonDecode(responseText);
        return decoded['analysis'] ?? AppLocalizations.of(context)!.translate('no_analysis_result');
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
                        child: Text(
                          AppLocalizations.of(context)!.translate('select_image'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppLocalizations.of(context)!.translate('upload_dental_radiographs'),
                        style: const TextStyle(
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5CE1E6),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(AppLocalizations.of(context)!.translate('select_another_image')),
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
                        Text(
                          AppLocalizations.of(context)!.translate('enter_patient_info'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF07BBBB),
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextField(
                          controller: _patientNameController,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.translate('patient_name'),
                            filled: true,
                            fillColor: const Color(0xFFF5F5F5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFF5CE1E6)),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        TextField(
                          maxLines: 4,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.translate('additional_info'),
                            hintText: AppLocalizations.of(context)!.translate('additional_info_hint'),
                            filled: true,
                            fillColor: const Color(0xFFF5F5F5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFF5CE1E6)),
                            ),
                          ),
                          onChanged: (value) {
                            _patientNotes = value;
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _uploadImage,
                        icon: const Icon(Icons.upload_file),
                        label: Text(AppLocalizations.of(context)!.translate('upload_image_and_data')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF07BBBB),
                          foregroundColor: Colors.white,
                          padding:
                          const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          textStyle: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _clearForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(AppLocalizations.of(context)!.translate('clear_form')),
                      ),
                    ],
                  ),
                ],
              ),

            const SizedBox(height: 24),

            if (_isLoading)
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF07BBBB)),
              ),

            if (_uploadResult != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _uploadResult!.toLowerCase().contains('failed')
                      ? Colors.red.shade50
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _uploadResult!.toLowerCase().contains('failed')
                        ? Colors.red.shade200
                        : Colors.green.shade200,
                  ),
                ),
                child: Text(
                  _parseAnalysisResult(_uploadResult!),
                  style: TextStyle(
                    color: _uploadResult!.toLowerCase().contains('failed')
                        ? Colors.red.shade700
                        : Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}