import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../assets/l10n/app_localizations.dart';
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
  final TextEditingController _noteController = TextEditingController();

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.translate('delete_patient')),
        content: Text(AppLocalizations.of(context)!.translate('confirm_delete_patient')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context)!.translate('cancel')),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ApiService.deletePatient(currentPatient.id.toString());
                widget.onPatientDeleted();
              } catch (e) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text('${AppLocalizations.of(context)!.translate('failed_to_delete_patient')}: $e')),
                );
              }
            },
            child: Text(AppLocalizations.of(context)!.translate('delete'), style: const TextStyle(color: Colors.red)),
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
        SnackBar(content: Text(AppLocalizations.of(context)!.translate('patient_profile_updated'))),
      );
    }
  }

  void _showAddDiagnosisDialog() {
    final TextEditingController diagnosisController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.translate('add_diagnosis')),
          content: TextField(
            controller: diagnosisController,
            decoration: InputDecoration(labelText: AppLocalizations.of(context)!.translate('diagnosis')),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.translate('cancel')),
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
              child: Text(AppLocalizations.of(context)!.translate('add')),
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
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text("${AppLocalizations.of(context)!.translate('patient_id')}: ", style: const TextStyle(color: Colors.grey)),
                        Text(currentPatient.id, style: TextStyle(color: Colors.grey[700])),
                        const SizedBox(width: 20),
                        Text("${AppLocalizations.of(context)!.translate('last_visit')}: ", style: const TextStyle(color: Colors.grey)),
                        Text(currentPatient.createdAt, style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _navigateToEditScreen,
                icon: const Icon(Icons.edit, size: 18, color: Colors.white),
                label: Text(AppLocalizations.of(context)!.translate('edit_profile'), style: const TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF07BBBB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                icon: const Icon(Icons.delete),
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
                TabBar(
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF5CE1E6),
                  tabs: [
                    Tab(text: AppLocalizations.of(context)!.translate('diagnoses')),
                    Tab(text: AppLocalizations.of(context)!.translate('xrays')),
                    Tab(text: AppLocalizations.of(context)!.translate('notes')),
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
              TableRow(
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
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(AppLocalizations.of(context)!.translate('date'), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(AppLocalizations.of(context)!.translate('diagnosis'), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const Padding(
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
                      child: Text(AppLocalizations.of(context)!.translate('no_diagnoses'), style: TextStyle(color: Colors.grey)),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(""),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(16.0),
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
                        icon: const Icon(Icons.image, color: Color(0xFF07BBBB)),
                        onPressed: () => _showXrayImage(diagnosis.xrayImagePath!),
                      )
                          : IconButton(
                        icon: const Icon(Icons.add_photo_alternate, color: Colors.grey),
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
            label: Text(AppLocalizations.of(context)!.translate('add_diagnosis'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF07BBBB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildXraysTab() {
    final xrayImages = currentPatient.diagnoses
        .where((d) => d.xrayImagePath != null)
        .map((d) => d.xrayImagePath!)
        .toList();

    return Column(
      children: [
        SizedBox(
          height: 130,
          child: xrayImages.isEmpty
              ? Center(child: Text(AppLocalizations.of(context)!.translate('no_xray_images'), style: const TextStyle(color: Colors.grey)))
              : ListView.builder(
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
              MaterialPageRoute(builder: (_) =>
                  DentalImageUploadPage(
                    onAnalysisComplete: (result) {
                    },
                  )),
            );

            if (newImagePath != null) {
              final newDiagnosis = Diagnosis(
                id: uuid.v4(),
                patientId: currentPatient.id,
                diagnosisText: AppLocalizations.of(context)!.translate('xray_image'),
                date: DateTime.now(),
                xrayImagePath: newImagePath,
              );

              await ApiService.addDiagnosis(newDiagnosis);

              final updatedPatient = await ApiService.fetchPatientDetails(currentPatient.id);

              setState(() {
                currentPatient = updatedPatient;
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF07BBBB),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text("+ ${AppLocalizations.of(context)!.translate('upload_xray')}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
      MaterialPageRoute(builder: (_) => DentalImageUploadPage(
        onAnalysisComplete: (result) {
          // يمكنك معالجة النتيجة هنا إذا لزم الأمر
        },
      )),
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
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
          image: DecorationImage(
            image: NetworkImage(imagePath),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildNotesTab() {
    return FutureBuilder<List<Note>>(
      future: ApiService.fetchNotes(currentPatient.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('${AppLocalizations.of(context)!.translate('error')}: ${snapshot.error}'));
        } else {
          final notes = snapshot.data ?? [];
          return Column(
            children: [
              // قائمة الملاحظات
              if (notes.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F7F7),
                          borderRadius: BorderRadius.circular(12.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          title: Text(
                            note.text,
                            style: const TextStyle(fontSize: 14),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              DateFormat('MM/dd/yyyy - hh:mm a').format(note.date),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.delete_outline,
                                color: const Color(0xFF07BBBB),
                                size: 22),
                            onPressed: () async {
                              try {
                                await ApiService.deleteNote(currentPatient.id, note.id);
                                setState(() {});
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${AppLocalizations.of(context)!.translate('failed_to_delete_note')}: $e')),
                                );
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                )
              else
                Expanded(
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context)!.translate('no_notes_yet'),
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ),
                ),

              // مسافة أكبر بين القائمة وحقل الإضافة
              const SizedBox(height: 24),

              // عنوان قسم إضافة ملاحظة جديدة
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context)!.translate('add_new_note'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A6B7A)),
                ),
              ),
              const SizedBox(height: 12),

              // حقل إضافة ملاحظة جديدة
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.translate('type_your_note_here'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF5CE1E6)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF07BBBB), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  filled: true,
                  fillColor: Colors.white,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // زر حفظ الملاحظة
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_noteController.text.isNotEmpty) {
                      try {
                        await ApiService.addNote(currentPatient.id, _noteController.text);
                        _noteController.clear();
                        // إعادة تحميل الملاحظات بعد الإضافة
                        setState(() {});
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${AppLocalizations.of(context)!.translate('failed_to_add_note')}: $e')),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF07BBBB),
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  child: Text(AppLocalizations.of(context)!.translate('save_note'),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                ),
              ),

              const SizedBox(height: 8),
            ],
          );
        }
      },
    );
  }
}