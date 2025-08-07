import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/patient.dart';
import '../../services/api_service.dart';
import 'edit_patient_screen.dart';
import 'imageupload.dart';
class PatientDetailsScreen extends StatefulWidget {
  final Patient patient;
  final VoidCallback onPatientDeleted;
  final Function(Patient) onPatientUpdated;

  const PatientDetailsScreen({
    super.key,
    required this.patient,
    required this.onPatientDeleted,
    required this.onPatientUpdated,

  });
  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();

}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  late Patient currentPatient;
  final Uuid uuid = Uuid();



  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete patient'),
        content: Text('Are you sure you want to delete?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ApiService.deletePatient(currentPatient.id.toString());
                widget.onPatientDeleted(); // التصحيح هنا
              } catch (e) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text('failed to delete patient: $e')),
                );
              }
            },
            child: Text('delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  void _navigateToEditScreen() async {
    final updatedPatient = await Navigator.push<Patient>(
      context,
      MaterialPageRoute(
        builder: (_) => EditPatientScreen(patient: currentPatient),
      ),
    );

    if (updatedPatient != null) {
      setState(() {
        currentPatient = updatedPatient;
      });

      widget.onPatientUpdated(updatedPatient);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Patient profile updated")),
      );
    }
  }


  void _showAddDiagnosisDialog() {
    final TextEditingController diagnosisController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Add Diagnosis"),
          content: TextField(
            controller: diagnosisController,
            decoration: const InputDecoration(labelText: "Diagnosis"),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (diagnosisController.text.isNotEmpty) {
                  final newDiagnosis = Diagnosis(
                    id: uuid.v4(),
                    patientId: currentPatient.id,
                    diagnosisText: diagnosisController.text,
                    date: DateTime.now(),
                    xrayImagePath: null,
                    modelImagePath: null,
                  );

                  await ApiService.addDiagnosis(newDiagnosis);

                  final updatedPatient = await ApiService.fetchPatientDetails(currentPatient.id);

                  setState(() {
                    currentPatient = updatedPatient;
                  });

                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5CE1E6)),
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }
  @override
  void initState() {
    super.initState();
    currentPatient = widget.patient;
  }
  @override
  void didUpdateWidget(covariant PatientDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patient != widget.patient) {
      setState(() {
        currentPatient = widget.patient;
      });
    }
  }
  @override
  Widget build(BuildContext context) {

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.brown,
                child: Text(
                  currentPatient.name.isNotEmpty
                      ? currentPatient.name[0].toUpperCase()
                      : '',
                  style: const TextStyle(
                    fontSize: 30,
                    color: Colors.white,
                  ),
                ),

              ),


              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentPatient.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(currentPatient.gender ?? 'N/A', style: TextStyle(color: Colors.grey[700])),
                        const SizedBox(width: 16),
                        Text(currentPatient.age ?? 'N/A', style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (currentPatient.info != null && currentPatient.info!.isNotEmpty)
                      Text(
                        currentPatient.info!,
                        style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Text("Patient ID: ", style: TextStyle(color: Colors.grey)),
                        Text(currentPatient.id, style: TextStyle(color: Colors.grey[700])),
                        const SizedBox(width: 20),
                        const Text("Last visit: ", style: TextStyle(color: Colors.grey)),
                        Text(currentPatient.createdAt, style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                  ],
                ),
              ),

              ElevatedButton.icon(
                onPressed: _navigateToEditScreen,
                icon: const Icon(Icons.edit, size: 18, color: Colors.white),
                label: const Text("Edit profile", style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A6B7A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                icon: Icon(Icons.delete),
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
          const SizedBox(height: 36),

          DefaultTabController(
            length: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TabBar(
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor:  Color(0xFF5CE1E6),
                  tabs: [
                    Tab(text: "Diagnoses"),
                    Tab(text: "X-Rays"),
                    Tab(text: "Notes"),
                  ],
                ),
                const SizedBox(height: 20),

                SizedBox(
                  height: 320,
                  child: TabBarView(
                    children: [
                      _buildDiagnosesTab(),
                      _buildXraysTab(),
                      _buildNotesTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<List<String>> diagnoses = [
    ["05/15/2025", "Cavity"],
    ["04/01/2025", "Advanced caries"],
  ];

  Widget _buildDiagnosesTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
            color: Colors.grey.shade50,
          ),
          clipBehavior: Clip.hardEdge,
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(1),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(0.5),
            },
            children: [
              const TableRow(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF5CE1E6),
                      Color(0xFF1A6B7A),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),                children: [
                  Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text("Date", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text("Diagnosis", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Icon(Icons.image, color: Colors.white),
                  ),
                ],
              ),
              if (currentPatient.diagnoses.isEmpty)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text("No diagnoses", style: TextStyle(color: Colors.grey)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(""),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(""),
                    ),
                  ],
                ),
              ...currentPatient.diagnoses.map((diagnosis) {
                return TableRow(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.grey.shade300)),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      child: Text(DateFormat('MM/dd/yyyy').format(diagnosis.date)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      child: Text(diagnosis.diagnosisText),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      child: diagnosis.xrayImagePath != null
                          ? IconButton(
                        icon: Icon(Icons.image, color: Colors.blue),
                        onPressed: () => _showXrayImage(diagnosis.xrayImagePath!),
                      )
                          : IconButton(
                        icon: Icon(Icons.add_photo_alternate, color: Colors.grey),
                        onPressed: () => _attachXrayToDiagnosis(diagnosis),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: _showAddDiagnosisDialog,
            icon: const Icon(Icons.add, size: 18, color: Colors.white),
            label: const Text("Add Diagnosis",style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.bold, ) ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A6B7A),

              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }
  List<String> xrayImages = [
    'assets/xray1.png',
    'assets/xray2.png',
  ];

  Widget _buildXraysTab() {
    // جمع جميع صور الأشعة من التشخيصات
    final xrayImages = currentPatient.diagnoses
        .where((d) => d.xrayImagePath != null)
        .map((d) => d.xrayImagePath!)
        .toList();

    return Column(
      children: [
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: xrayImages.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: _xrayThumbnail(xrayImages[index]),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () async {
            final newImagePath = await Navigator.push<String>(
              context,
              MaterialPageRoute(builder: (_) => DentalImageUploadPage()),
            );

            if (newImagePath != null) {
              // إنشاء تشخيص جديد لهذه الصورة
              final newDiagnosis = Diagnosis(
                id: uuid.v4(),
                patientId: currentPatient.id,
                diagnosisText: "X-Ray Image",
                date: DateTime.now(),
                xrayImagePath: newImagePath,
              );

              setState(() {
                currentPatient.diagnoses.add(newDiagnosis);
              });

              await ApiService.addDiagnosis(newDiagnosis);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF5CE1E6),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("+ Upload X-Ray", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }





  void _showXrayImage(String imagePath) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Image.network(
          imagePath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }





  Future<void> _attachXrayToDiagnosis(Diagnosis diagnosis) async {
    final newImagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DentalImageUploadPage()),
    );

    if (newImagePath != null) {
      setState(() {
        diagnosis.xrayImagePath = newImagePath;
      });

      await ApiService.updateDiagnosis(diagnosis);
    }
  }
  Widget _xrayThumbnail(String imagePath) {
    return GestureDetector(
      onTap: () => _showXrayImage(imagePath),
      child: Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
          image: DecorationImage(
            image: NetworkImage(imagePath),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }





  final TextEditingController _noteController = TextEditingController();

  Widget _buildNotesTab() {
    return Column(
      children: [
        ...currentPatient.notes.map((note) {
          return ListTile(
            title: Text(note.text),
            subtitle: Text(DateFormat('MM/dd/yyyy').format(note.date)),
          );
        }).toList(),
        const SizedBox(height: 10),
        TextField(
          controller: _noteController,
          decoration: InputDecoration(
            hintText: "Add notes...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton(
            onPressed: () async {
              if (_noteController.text.isNotEmpty) {
                final newNote = Note(
                  id: uuid.v4(),
                  patientId: currentPatient.id,
                  text: _noteController.text,
                  date: DateTime.now(),
                );

                setState(() {
                  currentPatient.notes.add(newNote);
                  _noteController.clear();
                });

                await ApiService.addNote(newNote);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5CE1E6),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Save Note", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ],
    );
  }



}
