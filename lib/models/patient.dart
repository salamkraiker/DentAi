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
      text: json['text'] ?? '',
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient': patientId,
      'text': text,
      'date': date.toIso8601String(),
    };
  }
}
class Diagnosis {
  String id;
  final String patientId;
  String diagnosisText;
  String? xrayImagePath;
  String? modelImagePath;
  final DateTime date;

  Diagnosis({
    required this.id,
    required this.patientId,
    required this.diagnosisText,
    this.xrayImagePath,
    this.modelImagePath,
    required this.date,
  });


  factory Diagnosis.fromJson(Map<String, dynamic> json) {
    return Diagnosis(
      id: json['id'].toString(),
      patientId: json['patient'].toString(),
      diagnosisText: json['diagnosis_text'] ?? '',
      xrayImagePath: json['xray_image'],
      modelImagePath: json['model_image'],
      date: DateTime.parse(json['date']),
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