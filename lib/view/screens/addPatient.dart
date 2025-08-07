import 'dart:typed_data';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dotted_border/dotted_border.dart';
import 'dart:convert';

import '../../services/local_storage.dart';


class AddPatientPage extends StatefulWidget {
  final VoidCallback onPatientAdded;

  const AddPatientPage({Key? key, required this.onPatientAdded}) : super(key: key);

  @override
  _AddPatientPageState createState() => _AddPatientPageState();
}

class _AddPatientPageState extends State<AddPatientPage> {
  Uint8List? _imageData;
  String? _uploadResult;
  bool _isLoading = false;
  String? _selectedGender;
  String? _selectedAge;
  String _info = '';

  final _nameController = TextEditingController();
  final _idController = TextEditingController();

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

  Future<void> _submitPatient() async {
    if (_nameController.text.isEmpty || _idController.text.isEmpty || _selectedGender == null || _selectedAge == null) {
      setState(() {
        _uploadResult = 'Please fill in all fields.';
      });
      return;
    }

    if (_imageData == null) {
      setState(() {
        _uploadResult = 'Please upload an image.';
      });
      return;
    }

    setState(() => _isLoading = true);

    final uri = Uri.parse('http://127.0.0.1:8000/patients/add/');
    final token = WebLocalStorage.getToken();
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Token $token';

    request.fields['name'] = _nameController.text;
    request.fields['patient_id'] = _idController.text;
    request.fields['gender'] = _selectedGender!;
    request.fields['age'] = _selectedAge!;
    request.fields['info'] = _info;

    request.files.add(http.MultipartFile.fromBytes('image', _imageData!, filename: 'patient_image.jpg'));

    try {
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        setState(() => _uploadResult = 'Patient added successfully');
        widget.onPatientAdded();
      } else {
        setState(() => _uploadResult = 'Failed to add: $responseBody');
      }
    } catch (e) {
      setState(() => _uploadResult = 'Upload error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('Add New Patient', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A6B7A))),
          const SizedBox(height: 30),

          _imageData == null
              ? DottedBorder(
            borderType: BorderType.RRect,
            radius: const Radius.circular(12),
            color: Colors.teal.shade200,
            dashPattern: [8, 4],
            strokeWidth: 2,
            child: Container(
              width: 300,
              height: 180,
              alignment: Alignment.center,
              child: ElevatedButton(
                onPressed: _pickImage,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5CE1E6)),
                child: const Text('Select Patient Image', style: TextStyle(color: Colors.white)),
              ),
            ),
          )
              : Column(
            children: [
              Image.memory(_imageData!, width: 300),
              TextButton(
                onPressed: _pickImage,
                child: const Text('Change Image'),
              )
            ],
          ),

          const SizedBox(height: 30),

          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 10),

          TextField(
            controller: _idController,
            decoration: const InputDecoration(labelText: 'Patient ID'),
          ),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: _selectedGender,
            items: const [
              DropdownMenuItem(value: 'male', child: Text('Male')),
              DropdownMenuItem(value: 'female', child: Text('Female')),
            ],
            onChanged: (value) => setState(() => _selectedGender = value),
            decoration: const InputDecoration(labelText: 'Gender'),
          ),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: _selectedAge,
            items: const [
              DropdownMenuItem(value: 'child', child: Text('Child')),
              DropdownMenuItem(value: 'teen', child: Text('Teen')),
              DropdownMenuItem(value: 'adult', child: Text('Adult')),
            ],
            onChanged: (value) => setState(() => _selectedAge = value),
            decoration: const InputDecoration(labelText: 'Age Group'),
          ),
          const SizedBox(height: 10),

          TextField(
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Additional Info'),
            onChanged: (value) => _info = value,
          ),

          const SizedBox(height: 30),

          if (_isLoading) const CircularProgressIndicator(),
          if (!_isLoading)
            ElevatedButton.icon(
              onPressed: _submitPatient,
              icon: const Icon(Icons.save),
              label: const Text('Add Patient'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A6B7A),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),

          if (_uploadResult != null) ...[
            const SizedBox(height: 20),
            Text(
              _uploadResult!,
              style: TextStyle(color: _uploadResult!.contains('success') ? Colors.green : Colors.red),
            ),
          ],
        ],
      ),
    );
  }
}
