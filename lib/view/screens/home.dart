import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../models/patient.dart';
import '../../services/api_service.dart';
import 'DarkTheme.dart';
import 'PatientDetailsScreen.dart';
import 'PrivacyContent.dart';
import 'about.dart';
import 'imageupload.dart';
import 'languageScreen.dart';
import 'login.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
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

  /* Future<void> fetchPatients() async {
    try {
      final fetchedPatients = await ApiService.fetchPatients();
      setState(() {
        patients = fetchedPatients;
      });
    } catch (e) {
      print('Error loading patients: $e');
    }
  }*/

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

  Widget buildSettingsSidebar() {
    List<Map<String, String>> options = [
      {'id': 'your_profile', 'label': 'Your Profile'},
      {'id': 'privacy_security', 'label': 'Privacy & Security'},
      {'id': 'dark_theme', 'label': 'Dark Theme'},
      {'id': 'language', 'label': 'Language'},
      {'id': 'about', 'label': 'About'},
    ];

    return Column(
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
          child: const Padding(
            padding: EdgeInsets.all(15.0),
            child: Text(
              'DentAI',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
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
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5CE1E6), Color(0xFF1A6B7A)],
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
                      color: isSelected ? Colors.white : Colors.black87,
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
            const Text(
              'Your profile',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
                    Text(userName ?? 'User Name', style: const TextStyle(fontSize: 18)),
                    Text(userEmail ?? 'Email', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                const Text('Using DentAI as:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: const Text('Student'),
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
              child: const Text(
                "We're tailoring your experience to best suit your needs as a student. You can change this at any time.",
                style: TextStyle(color: Colors.black87),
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
            currentLanguage: 'English',
            onLanguageChanged: (String value) {  }
        );
      case 'about':
        return AboutContent();
      default:
        return const Text('Select an option');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredPatients = patients
        .where((p) => (p.name ?? '').toLowerCase().contains(searchQuery.toLowerCase()))
        .toList()
      ..sort((a, b) {
        DateTime dateA = DateTime.parse(a.createdAt);
        DateTime dateB = DateTime.parse(b.createdAt);
        return dateB.compareTo(dateA);
      });


    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              border: Border(
                right: isPatientsPanelOpen
                    ? const BorderSide(color: Colors.grey, width: 0.5)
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
                  label: 'Home',
                  isActive: selectedSection == 'home',
                  onTap: () {
                    setState(() {
                      selectedSection = 'home';
                      selectedPatient = null;
                    });
                  },
                ),
                const SizedBox(height: 24),
            /*    _SidebarButton(
                  icon: Icons.filter_frames,
                  activeIcon: Icons.file_copy_outlined,
                  label: 'Patients',
                  onTap: () {
                    setState(() {
                      selectedSection = 'patients';
                      selectedPatient = null;
                    });
                  },
                ),*/
           /*     _SidebarButton(
                  icon: Icons.person_add_outlined,
                  activeIcon: Icons.person_add,
                  label: 'Add',
                  onTap: () {
                    setState(() {
                      selectedSection = 'add';
                      selectedPatient = null;
                    });
                    fetchPatients();

                  },

                ),*/
                const SizedBox(height: 24),
                _SidebarButton(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  label: 'Settings',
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
                  label: 'Logout',
                  isActive: selectedSection == 'logout',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Confirm Logout'),
                        content: const Text('Are you sure you want to logout?'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context); // Close dialog
                            },
                            child: const Text('Cancel', style: TextStyle(color:  Color(0xFF1A6B7A)),),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(context); // Close dialog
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
                                    SnackBar(content: Text('Logout failed: $e')),
                                  );
                                }
                              }
                            },
                            child: const Text('Logout',style: TextStyle(color: Color(0xFF1A6B7A),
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
                    child: const Padding(
                      padding: EdgeInsets.all(15.0),
                      child: Text(
                        'DentAI',
                        style: TextStyle(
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
                            const Padding(
                              padding: EdgeInsets.all(10.0),
                              child: Text(
                                'Recent patients',
                                style: TextStyle(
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
                                hintText: 'Search...',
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
                            const Text(
                              'No patients yet!',
                              style: TextStyle(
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
                  borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE0F7FA), Color(0xFFFFFFFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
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
                      ? buildSettingsContent(

                  ) : (selectedPatient == null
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
                        child: const Text(
                          'Detect dental issues in seconds with AI',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      DentalImageUploadPage(),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 25),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1BCDD6), Color(0xFF116B73)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceAround,
                          children: [
                            FeatureItem(
                              icon: Icons.cloud_upload,
                              title: 'Upload Your Image',
                              subtitle:
                              'Quickly upload your image through our secure platform.',
                            ),
                            FeatureItem(
                              icon: Icons.description,
                              title: 'Receive Your Report',
                              subtitle:
                              'Get a detailed report with easy-to-understand summaries.',
                            ),
                            FeatureItem(
                              icon: Icons.question_answer,
                              title: 'Ask Follow-Up Questions',
                              subtitle:
                              'Easily ask questions for further explanations.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                  // : PatientDetailsScreen(patient: selectedPatient!)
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
  final bool isActive; // إضافة متغير لتتبع حالة النشاط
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