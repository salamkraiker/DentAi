import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';
import 'local_storage.dart';

class ApiService {
  static const baseUrl = 'http://127.0.0.1:8000/user_api/';
  static const baseUrlPatients = 'http://127.0.0.1:8000/';
  static const baseUrlPatientsInfo = 'http://127.0.0.1:8000/patients';

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('${baseUrl}login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    print('Status code: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      final token = responseData['token'];

      print('Received token: $token');
      WebLocalStorage.saveToken(token);

      final savedToken = WebLocalStorage.getToken();
      print('Token after saving: $savedToken');

      return responseData;
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> register(String name, String email, String phone, String password) async {
    final response = await http.post(
      Uri.parse('${baseUrl}register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Register failed: ${response.body}');
    }
  }

  static Future<void> logout() async {
    final token = WebLocalStorage.getToken();
    print('Token before logout: $token');

    if (token == null) {
      throw Exception('لا يوجد توكن لتسجيل الخروج.');
    }

    final response = await http.post(
      Uri.parse('${baseUrl}logout/'),
      headers: {
        'Authorization': 'Token $token',
      },
    );

    if (response.statusCode == 200) {
      WebLocalStorage.deleteToken();
      print("Logged out and token deleted.");
    } else {
      throw Exception('Logout failed: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> getUserProfile() async {
    final token = WebLocalStorage.getToken();

    if (token == null) {
      throw Exception('No token found');
    }

    final response = await http.get(
      Uri.parse('${baseUrl}profile/'),
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load profile: ${response.body}');
    }
  }
  static Future<void> deletePatient(String patientId) async {
    final token = WebLocalStorage.getToken();
    final response = await http.delete(
      Uri.parse('$baseUrlPatientsInfo/$patientId/delete/'),
      headers: {
        'Authorization': 'Token $token',
      },
    );
    if (response.statusCode == 200) {
      return;
    } else {
      throw Exception('Failed to delete patient');
    }
  }
  static Future<List<Patient>> fetchPatients() async {
    final token = WebLocalStorage.getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('${baseUrlPatients}patients/list/'),
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final patientsJson = data['data'] as List;
      return patientsJson.map((json) => Patient.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch patients: ${response.body}');
    }
  }
  static Future<Patient> fetchPatientDetails(String patientId) async {
    final token = WebLocalStorage.getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrlPatients/patients/$patientId/'),
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final diagnoses = await fetchDiagnoses(patientId);
      final notes = await fetchNotes(patientId);

      return Patient.fromJson(data, diagnoses: diagnoses, notes: notes);
    } else {
      throw Exception('Failed to fetch patient details: ${response.body}');
    }
  }
  static Future<List<Diagnosis>> fetchDiagnoses(String patientId) async {
    final token = WebLocalStorage.getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrlPatients/patients/$patientId/diagnoses/'),
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((json) => Diagnosis.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch diagnoses: ${response.body}');
    }
  }

  static Future<List<Note>> fetchNotes(String patientId) async {
    final token = WebLocalStorage.getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$baseUrlPatients/patients/$patientId/notes/'),
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((json) => Note.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch notes: ${response.body}');
    }
  }
  static Future<void> addDiagnosis(Diagnosis diagnosis) async {
    final token = WebLocalStorage.getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('${baseUrlPatients}diagnoses/'),
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'patient': diagnosis.patientId,
        'diagnosis_text': diagnosis.diagnosisText,
        'xray_image': diagnosis.xrayImagePath,
        'model_image': diagnosis.modelImagePath,
        'date': diagnosis.date.toIso8601String(),
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add diagnosis: ${response.body}');
    }
  }
  static Future<void> updateDiagnosis(Diagnosis diagnosis) async {
    final token = WebLocalStorage.getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.put(
      Uri.parse('${baseUrlPatients}diagnoses/${diagnosis.id}/update/'),
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'patient': diagnosis.patientId,
        'diagnosis_text': diagnosis.diagnosisText,
        'xray_image': diagnosis.xrayImagePath,
        'model_image': diagnosis.modelImagePath,
        'date': diagnosis.date.toIso8601String(),
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update diagnosis: ${response.body}');
    }
  }
  static Future<void> addNote(Note note) async {
    final token = WebLocalStorage.getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.post(
      Uri.parse('${baseUrlPatients}notes/create/'),
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'patient': note.patientId,
        'text': note.text,
        'date': note.date.toIso8601String(),
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add note: ${response.body}');
    }
  }
////////////////////////////////////
  static Future<Patient> updatePatient(
      String patientId,
      Map<String, dynamic> data
      ) async {
    final token = WebLocalStorage.getToken();
    if (token == null) throw Exception('Token not found');

    final response = await http.put(
      Uri.parse('$baseUrlPatientsInfo/$patientId/update/'),

      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Patient.fromJson(responseData['data']);
    } else {
      throw Exception('Failed to update patient: ${response.body}');
    }
  }

}
