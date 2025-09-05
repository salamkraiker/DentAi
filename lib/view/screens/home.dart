import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../assets/l10n/app_localizations.dart';
import '../../models/patient.dart';
import '../../services/api_service.dart';
import 'DarkTheme.dart';
import 'PatientDetailsScreen.dart';
import 'PrivacyContent.dart';
import 'about.dart';
import 'imageupload.dart';
import 'languageScreen.dart';
import 'login.dart';
import 'dart:typed_data' as typed_data;
import '../../services/language_service.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<String> onLanguageChanged;
  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.onLanguageChanged,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();

}

class _HomeScreenState extends State<HomeScreen> {

  List<Patient> patients = [];

  String searchQuery = '';

  bool isPatientsPanelOpen = true;
  bool showSearchField = false;

  Patient? selectedPatient;
  String selectedSection = 'home';
  String selectedSettingOption = 'your_profile';
  String? userName;
  String? userEmail;
  bool isLoadingProfile = true;

  String? _diagnosisResult;
  typed_data.Uint8List? _analyzedImage;
  typed_data.Uint8List? _originalImage;
  Map<String, dynamic> _savedPatientData = {};
  String currentLanguage = LanguageService.currentLanguage;


  @override
  void initState() {
    super.initState();
    fetchUserProfile();
    fetchPatients();
  }

  Future<void> fetchUserProfile() async {
    try {
      final profile = await ApiService.getUserProfile();
      setState(() {
        userName = profile['data']['name'];
        userEmail = profile['data']['email'];
        isLoadingProfile = false;
      });
    } catch (e) {
      print('Error loading profile: $e');
      setState(() {
        isLoadingProfile = false;
      });
    }
  }

  void togglePatientsPanel() {
    setState(() {
      isPatientsPanelOpen = !isPatientsPanelOpen;
    });
  }

  Future<void> fetchPatients() async {
    try {
      final fetchedPatients = await ApiService.fetchPatients();
      setState(() {
        patients = fetchedPatients;
        if (selectedPatient != null &&
            !fetchedPatients.any((p) => p.id == selectedPatient!.id)) {
          selectedPatient = null;
        }
      });
    } catch (e) {
      print('Error loading patients: $e');
    }
  }

  void handleAnalysisResult(Map<String, dynamic> result) {
    if (result.isNotEmpty) {
      setState(() {
        _originalImage = result['originalImage'] as typed_data.Uint8List?;
        _analyzedImage = result['analyzedImage'] as typed_data.Uint8List?;
        _diagnosisResult = result['diagnosis'] as String?;

        if (result.containsKey('patientData')) {
          _savedPatientData = result['patientData'];
        } else {
          _savedPatientData = {};
        }
      });
      fetchPatients();

    }
  }

  void _clearSavedPatientData() {
    setState(() {
      _savedPatientData = {};
    });
  }


  void _showFullScreenImage(typed_data.Uint8List? image, String title) {
    if (image == null) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
                maxWidth: MediaQuery.of(context).size.width * 0.9,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.memory(
                    image,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF07BBBB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(AppLocalizations.of(context)!.translate('close')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisResult() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: isDark
                  ? [const Color(0xFF1A6B7A), const Color(0xFF07BBBB)]
                  : [const Color(0xFF5CE1E6), const Color(0xFF1A6B7A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
          child: Text(
          AppLocalizations.of(context)!.translate('analysis_results'),
          style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onBackground,
          ),
          ),
          ),


          const SizedBox(height: 30),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildImageCard(
                      title: AppLocalizations.of(context)!.translate('original_image'),
                      image: _originalImage,
                    ),

                    const SizedBox(width: 20),

                    _buildImageCard(
                      title: AppLocalizations.of(context)!.translate('analyzed_image'),
                      image: _analyzedImage,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE0F7FA), Color(0xFFF0FDFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color(0xFF5CE1E6),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.medical_services, color: Color(0xFF1A6B7A), size: 24),
                    const SizedBox(width: 10),
                    Text(
                      AppLocalizations.of(context)!.translate('diagnosis_report'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A6B7A),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                Container(
                  height: 1,
                  color: const Color(0xFF5CE1E6).withOpacity(0.3),
                ),
                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _diagnosisResult ?? AppLocalizations.of(context)!.translate('no_diagnosis'),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),

          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 20),
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _diagnosisResult = null;
                  _analyzedImage = null;
                  _originalImage = null;
                });
              },
              icon: const Icon(Icons.cloud_upload, size: 24),
              label: Text(
                AppLocalizations.of(context)!.translate('upload_new_image'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF07BBBB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
                shadowColor: const Color(0xFF07BBBB).withOpacity(0.4),
              ),
            ),
          ),        ],
      ),
    );
  }

  Widget _buildImageCard({required String title, required typed_data.Uint8List? image}) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            style:  TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 10),

          GestureDetector(
            onTap: () {
              if (image != null) {
                _showFullScreenImage(image, title);
              }
            },
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF5CE1E6),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: image != null
                    ? Image.memory(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                    );
                  },
                )
                    : Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('No image', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 5),

          if (image != null)
            Text(
              AppLocalizations.of(context)!.translate('tap_to_enlarge'),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  void _onAnalysisComplete(Map<String, dynamic> result) {
    setState(() {
      _savedPatientData = {};
    });
  }


  Widget buildSettingsSidebar() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    List<Map<String, String>> options = [
      {'id': 'your_profile', 'label': AppLocalizations.of(context)!.translate('your_profile')},
      {'id': 'privacy_security', 'label': AppLocalizations.of(context)!.translate('privacy_security')},
      {'id': 'dark_theme', 'label': AppLocalizations.of(context)!.translate('dark_theme')},
      {'id': 'language', 'label': AppLocalizations.of(context)!.translate('language')},
      {'id': 'about', 'label': AppLocalizations.of(context)!.translate('about')},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: isDark
                ? [const Color(0xFF1A6B7A), const Color(0xFF07BBBB)]
                : [const Color(0xFF5CE1E6), const Color(0xFF1A6B7A)],
          ).createShader(bounds),
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              AppLocalizations.of(context)!.translate('app_name'),
              style:  TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onBackground,
              ),
            ),
          ),
        ),

        const SizedBox(height: 50),



        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: options.map((option) {
              bool isSelected = selectedSettingOption == option['id'];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: isSelected
                    ? BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF1A6B7A), const Color(0xFF07BBBB)]
                        : [const Color(0xFF5CE1E6), const Color(0xFF1A6B7A)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                )
                    : null,
                child: ListTile(
                  title: Text(
                    option['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : theme.colorScheme.onBackground,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      selectedSettingOption = option['id']!;
                    });
                  },
                ),
              );

            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildSettingsContent() {

    switch (selectedSettingOption) {
      case 'your_profile':
        if (isLoadingProfile) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.translate('your_profile'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.brown,
                  child: Text(
                    (userName != null && userName!.isNotEmpty) ? userName![0].toUpperCase() : '',
                    style: const TextStyle(fontSize: 30, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(userName ?? AppLocalizations.of(context)!.translate('full_name'), style: const TextStyle(fontSize: 18)),
                    Text(userEmail ?? AppLocalizations.of(context)!.translate('email'), style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Text(AppLocalizations.of(context)!.translate('using_dentai_as'), style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: Text(AppLocalizations.of(context)!.translate('student')),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                AppLocalizations.of(context)!.translate('profile_description'),
                style: const TextStyle(color: Colors.black87),
              ),
            )
          ],
        );

      case 'privacy_security':
        return PrivacyContent();
      case 'dark_theme':
        return DarkThemeContent(
          isDarkMode: widget.isDarkMode,
          onThemeChanged: widget.onThemeChanged,
        );
      case 'language':
        return LanguageContent(
          currentLanguage: currentLanguage,
          onLanguageChanged: (value) {
            setState(() {
              currentLanguage = value;
            });
            widget.onLanguageChanged(value);
          },
        );


      case 'about':
        return AboutContent();
      default:
        return Text(AppLocalizations.of(context)!.translate('select_option'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final filteredPatients = patients
        .where((p) => (p.name ?? '').toLowerCase().contains(searchQuery.toLowerCase()))
        .toList()
      ..sort((a, b) {
        DateTime dateA = DateTime.parse(a.createdAt);
        DateTime dateB = DateTime.parse(b.createdAt);
        return dateB.compareTo(dateA);
      });



    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 80,
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(
                right: isPatientsPanelOpen
                    ? BorderSide(color: theme.dividerColor, width: 0.5)
                    : BorderSide.none,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 35),
                GestureDetector(
                  onTap: togglePatientsPanel,
                  child: Image.asset(
                    isPatientsPanelOpen
                        ? 'lib/assets/images/close_sidebar.png'
                        : 'lib/assets/images/open_sidebar.png',
                    width: 30,
                    height: 30,
                  ),
                ),
                const SizedBox(height: 150),
                _SidebarButton(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: AppLocalizations.of(context)!.translate('home'),
                  isActive: selectedSection == 'home',
                  onTap: () {
                    setState(() {
                      selectedSection = 'home';
                      selectedPatient = null;
                    });
                  },
                ),
                const SizedBox(height: 24),
                _SidebarButton(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  label: AppLocalizations.of(context)!.translate('settings'),
                  isActive: selectedSection == 'settings',
                  onTap: () {
                    setState(() {
                      selectedSection = 'settings';
                      selectedPatient = null;
                    });
                  },
                ),
                const SizedBox(height: 24),
                _SidebarButton(
                  icon: Icons.logout_outlined,
                  activeIcon: Icons.logout,
                  label: AppLocalizations.of(context)!.translate('logout'),
                  isActive: selectedSection == 'logout',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(

                        title: Text(AppLocalizations.of(context)!.translate('confirm_logout')),

                        content: Text(AppLocalizations.of(context)!.translate('are_you_sure_logout')),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text(AppLocalizations.of(context)!.translate('cancel'), style: const TextStyle(color:  Color(0xFF1A6B7A)),),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(context);
                              try {
                                await ApiService.logout();
                                if (context.mounted) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const DentalLoginScreen(),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('${AppLocalizations.of(context)!.translate('logout_failed')}: $e')),
                                  );
                                }
                              }
                            },
                            child: Text(AppLocalizations.of(context)!.translate('logout'),style: const TextStyle(color: Color(0xFF1A6B7A),
                            ),),
                          ),
                        ],
                      ),
                    );
                  },
                ),

              ],
            ),
          ),
          // Settings sidebar (middle column)

          if (isPatientsPanelOpen)
            Container(
              width: 250,
              color: const Color(0xFFF8F9FA),
              child: selectedSection == 'settings'
                  ?
              Container(
                width: 250,
                child: buildSettingsSidebar(),
              )

                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [
                        Color(0xFF5CE1E6),
                        Color(0xFF1A6B7A),
                      ],
                    ).createShader(bounds),
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Text(
                        AppLocalizations.of(context)!.translate('app_name'),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Text(
                                AppLocalizations.of(context)!.translate('recent_patients'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black38,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: SvgPicture.asset(
                                'lib/assets/images/search_normal.svg',
                                width: 24,
                                height: 24,
                              ),
                              onPressed: () {
                                setState(() {
                                  showSearchField = !showSearchField;
                                });
                              },
                            ),
                          ],
                        ),
                        if (showSearchField)
                          Padding(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 8.0),
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: AppLocalizations.of(context)!.translate('search_hint'),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: SvgPicture.asset(
                                    'lib/assets/images/search.svg',
                                    width: 15,
                                    height: 15,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  searchQuery = value;
                                });
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child: filteredPatients.isEmpty
                          ? Center(
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'lib/assets/images/Patients.png',
                              width: 150,
                              height: 150,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context)!.translate('no_patients'),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                          : ListView.builder(
                        itemCount: filteredPatients.length,
                        itemBuilder: (ctx, i) {
                          final patient = filteredPatients[i];
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedPatient = patient;
                                selectedSection = 'patients';
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  vertical: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFD9D9D9),
                                  width: 1,
                                ),
                                borderRadius:
                                BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.person,
                                      color: Colors.grey),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          patient.name,
                                          style: const TextStyle(
                                            color: Colors.black54,
                                            fontSize: 12,
                                            fontWeight:
                                            FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          patient.createdAt,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.more_vert,
                                      size: 18),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(
                  minHeight: 600,
                ),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? const LinearGradient(colors: [Colors.black54, Colors.black87])
                      : const LinearGradient(colors: [Color(0xFFE0F7FA), Colors.white]),
                  borderRadius: BorderRadius.circular(15),
                 /* gradient: const LinearGradient(
                    colors: [Color(0xFFE0F7FA), Color(0xFFFFFFFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),*/
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5CE1E6).withOpacity(0.2),
                      blurRadius: 15,
                      spreadRadius: 1,
                      offset: const Offset(-1, -1),
                    ),
                    BoxShadow(
                      color: const Color(0xFF1A6B7A).withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 4,
                      offset: const Offset(5, 5),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(100),
                  child: selectedSection == 'settings'
                      ? buildSettingsContent()
                      : _diagnosisResult != null
                      ? _buildAnalysisResult()
                      : (selectedPatient == null
                      ? Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            const LinearGradient(
                              colors: [
                                Color(0xFF5CE1E6),
                                Color(0xFF1A6B7A),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds),
                        child: Text(
                          AppLocalizations.of(context)!.translate('detect_dental_issues'),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      DentalImageUploadPage(
                        initialPatientData: _savedPatientData,
                        onAnalysisComplete: handleAnalysisResult,
                      ),

                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 25),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1BCDD6), Color(0xFF116B73)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceAround,
                          children: [
                            FeatureItem(
                              icon: Icons.cloud_upload,
                              title: AppLocalizations.of(context)!.translate('upload_your_image'),
                              subtitle:
                              AppLocalizations.of(context)!.translate('quick_upload_desc'),

                            ),
                            FeatureItem(
                              icon: Icons.description,
                              title: AppLocalizations.of(context)!.translate('receive_your_report'),
                              subtitle:
                              AppLocalizations.of(context)!.translate('report_desc'),
                            ),
                            FeatureItem(
                              icon: Icons.question_answer,
                              title: AppLocalizations.of(context)!.translate('ask_followup_questions'),
                              subtitle:
                              AppLocalizations.of(context)!.translate('followup_desc'),

                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                      : PatientDetailsScreen(
                    patient: selectedPatient!,
                    onPatientDeleted: () {
                      setState(() {
                        selectedPatient = null;
                        fetchPatients();
                      });
                    },
                    onPatientUpdated: (updatedPatient) {
                      setState(() {
                        final index = patients.indexWhere((p) => p.id == updatedPatient.id);
                        if (index != -1) {
                          patients[index] = updatedPatient;
                        }
                        selectedPatient = updatedPatient;
                      });
                    },
                  )
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const FeatureItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 40),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 12,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SidebarButton extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarButton({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_SidebarButton> createState() => _SidebarButtonState();
}

class _SidebarButtonState extends State<_SidebarButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    Color getButtonColor() {
      if (widget.isActive) {
        return const Color(0xFF07BBBB);
      } else if (_isHovered || _isPressed) {
        return const Color(0xFF5CE1E6);
      }
      return const Color(0xFF5CE1E6);
    }

    final buttonColor = getButtonColor();

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: widget.isActive
                ? Colors.white.withOpacity(0.2)
                : Colors.transparent,
          ),
          child: Column(
            children: [
              Icon(
                widget.isActive || _isHovered || _isPressed
                    ? widget.activeIcon
                    : widget.icon,
                size: 24,
                color: buttonColor,
              ),
              const SizedBox(height: 4),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  color: buttonColor,
                  fontWeight: widget.isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}