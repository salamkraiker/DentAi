import 'package:flutter/material.dart';
import '../../models/patient.dart';
import '../../services/api_service.dart';

class EditPatientScreen extends StatefulWidget {
  final Patient patient;

  const EditPatientScreen({super.key, required this.patient});

  @override
  State<EditPatientScreen> createState() => _EditPatientScreenState();
}

class _EditPatientScreenState extends State<EditPatientScreen> {
  late TextEditingController nameController;
  late TextEditingController ageController;
  late TextEditingController genderController;
  late TextEditingController infoController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.patient.name);
    ageController = TextEditingController(text: widget.patient.age);
    genderController = TextEditingController(text: widget.patient.gender);
    infoController = TextEditingController(text: widget.patient.info ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    genderController.dispose();
    infoController.dispose();
    super.dispose();
  }


  Future<void> _saveChanges() async {
    setState(() => isLoading = true);

    try {
      final updatedData = {
        'name': nameController.text,
        'age': ageController.text,
        'gender': genderController.text,
        'info': infoController.text,
      };

      final updatedPatient = await ApiService.updatePatient(
        widget.patient.id,
        updatedData,
      );

      Navigator.pop(context, updatedPatient); // إرجاع المريض المحدث
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update patient: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Patient Profile"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF5CE1E6),
                Color(0xFF1A6B7A),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE0F7FA), Color(0xFFFFFFFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildAvatarSection(),
                  const SizedBox(height: 30),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildTextField("Full Name", nameController, Icons.person),
                          _buildTextField("Age Group", ageController, Icons.calendar_today),
                          _buildTextField("Gender", genderController, Icons.people),
                          _buildTextField("Additional Info", infoController, Icons.info, maxLines: 3),
                          const SizedBox(height: 30),

                          // زر SAVE CHANGES معدّل
                          Center(
                            child: ElevatedButton(
                              onPressed: isLoading ? null : _saveChanges,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1A6B7A),
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text(
                                "SAVE CHANGES",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.teal.shade100,
            child: Text(
              widget.patient.name.isNotEmpty
                  ? widget.patient.name[0].toUpperCase()
                  : 'P',
              style: const TextStyle(
                fontSize: 50,
                color: Color(0xFF1A6B7A),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            "Patient ID: ${widget.patient.id}",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label,
      TextEditingController controller,
      IconData icon, {
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22.0),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Color(0xFF1A6B7A),
            fontWeight: FontWeight.bold,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF1A6B7A)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: maxLines > 1 ? 20 : 0,
            bottom: maxLines > 1 ? 20 : 0,
          ),
        ),
      ),
    );
  }
}