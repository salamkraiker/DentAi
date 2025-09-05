class Patient {
  final String name;
  final String? info;
  final String? gender;
  final String? age;
  final String id;
  final String lastVisit;
  final String? imagePath;
  final String createdAt;
  final List<Diagnosis> diagnoses;
  final List<Note> notes;
  final String? analysisResult;
  final String? analyzedImagePath;

  Patient({
    required this.name,
    required this.info,
    this.gender,
    this.age,
    required this.id,
    required this.lastVisit,
    this.imagePath,
    required this.createdAt,
    this.diagnoses = const [],
    this.notes = const [],
    this.analysisResult,
    this.analyzedImagePath,
  });

  factory Patient.fromJson(Map<String, dynamic> json,
      {List<Diagnosis>? diagnoses,
        List<Note>? notes}) {
    return Patient(
      name: json['name'] ?? '',
      info: json['info'],
      gender: json['gender'],
      age: json['age']?.toString(),
      id: json['id'].toString(),
      lastVisit: json['last_visit'] ?? '',
      imagePath: json['image'],
      createdAt: json['created_at'] ?? '',
      diagnoses: diagnoses ?? [],
      notes: notes ?? [],
      analysisResult: json['analysis_result'],
      analyzedImagePath: json['analyzed_image_path'],
    );
  }
}
class Note {
  final String id;
  final String patientId;
  final String text;
  final DateTime date;

  Note({
    required this.id,
    required this.patientId,
    required this.text,
    required this.date,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'].toString(),
      patientId: json['patient'].toString(),
      text: json['text'],
      date: DateTime.parse(json['date']),
    );
  }
}


class Diagnosis {
  final String id;
  final String patientId;
  final String diagnosisText;
  final DateTime date;
  late final String? xrayImagePath;
  final String? modelImagePath;

  Diagnosis({
    required this.id,
    required this.patientId,
    required this.diagnosisText,
    required this.date,
    this.xrayImagePath,
    this.modelImagePath,
  });

  factory Diagnosis.fromJson(Map<String, dynamic> json) {
    return Diagnosis(
      id: json['id'].toString(),
      patientId: json['patient_id'].toString(),
      diagnosisText: json['diagnosis_text'] ?? '',
      date: DateTime.parse(json['date']),
      xrayImagePath: json['xray_image'],
      modelImagePath: json['model_image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient': patientId,
      'diagnosis_text': diagnosisText,
      'xray_image': xrayImagePath,
      'model_image': modelImagePath,
      'date': date.toIso8601String(),
    };
  }
}
