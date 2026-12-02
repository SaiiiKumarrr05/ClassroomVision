import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;




void main() => runApp(const ClassroomVisionApp());

class AppColors {
  static const primary = Color(0xFF3157D5);
  static const ink = Color(0xFF17243B);
  static const muted = Color(0xFF738096);
  static const canvas = Color(0xFFF6F8FC);
  static const border = Color(0xFFE7EBF2);
  static const green = Color(0xFF16A477);
  static const orange = Color(0xFFE9A23B);
  static const red = Color(0xFFD9534F);
  static const softPrimary = Color(0xFFEAF0FF);
  static const deepInk = Color(0xFF17243B);
  static const successSoft = Color(0xFFE6F6F0);
  static const warningSoft = Color(0xFFFDF3E1);
  static const errorSoft = Color(0xFFFBEAEA);
}

BoxDecoration heroDecoration({double radius = 22}) => BoxDecoration(
  gradient: const LinearGradient(
    colors: [AppColors.primary, Color(0xFF2747B8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  borderRadius: BorderRadius.circular(radius),
  boxShadow: [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.20),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ],
);

class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0D101828), blurRadius: 20, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x08101828), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const soft = [
    BoxShadow(color: Color(0x08101828), blurRadius: 14, offset: Offset(0, 4)),
  ];
}

Color scoreColor(num percentage) {
  if (percentage >= 75) return AppColors.green;
  if (percentage >= 50) return AppColors.orange;
  return AppColors.red;
}


class ClassroomVisionApp extends StatelessWidget {
  const ClassroomVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      surface: Colors.white,
    );

    final roundedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return MaterialApp(
      title: 'Classroom Vision',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: AppColors.canvas,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        splashFactory: InkSparkle.splashFactory,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.canvas,
          foregroundColor: AppColors.ink,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: AppColors.ink,
            fontSize: 30,
            height: 1.12,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.9,
          ),
          headlineMedium: TextStyle(
            color: AppColors.ink,
            fontSize: 25,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
          titleLarge: TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
          titleMedium: TextStyle(
            color: AppColors.ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: TextStyle(color: AppColors.ink, fontSize: 14),
          bodyMedium: TextStyle(
            color: AppColors.ink,
            fontSize: 13,
            height: 1.4,
          ),
          bodySmall: TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            height: 1.35,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
          labelStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
          border: roundedBorder,
          enabledBorder: roundedBorder,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD9534F)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(48, 52),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            minimumSize: const Size(46, 46),
            side: const BorderSide(color: AppColors.border),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          indicatorColor: const Color(0xFFEAF0FF),
          indicatorShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          height: 72,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              color: selected ? AppColors.primary : AppColors.muted,
              fontSize: 10,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? AppColors.primary : AppColors.muted,
              size: 21,
            );
          }),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
          contentTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          },
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titleTextStyle: const TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          showDragHandle: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            textStyle: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          labelStyle: const TextStyle(
            color: AppColors.ink,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.primary,
          linearTrackColor: Color(0xFFE7EBF2),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.border,
          thickness: 1,
          space: 1,
        ),
      ),
      home: const TeacherShell(),
    );
  }
}

class Student {
  Student({
    required this.name,
    required this.rollNumber,
    required this.studentId,
  });
  String name;
  String rollNumber;
  String studentId;
}

class Classroom {
  Classroom({
    required this.name,
    required this.subject,
    required this.room,
    List<Student>? roster,
    required this.color,
  }) : roster = roster ?? [];

  final String name;
  final String subject;
  final String room;
  final Color color;
  final List<Student> roster;
  int get students => roster.length;
}

class AssessmentQuestion {
  AssessmentQuestion({
    required this.prompt,
    required this.options,
    required this.correctOption,
  });

  final String prompt;
  final List<String> options;
  final int correctOption;
}

class Assessment {
  Assessment({
    required this.title,
    required this.className,
    required this.questions,
    required this.dateLabel,
    this.average,
    this.questionItems = const [],
    this.marksPerQuestion = 1,
    this.negativeMarks = 0,
  });

  String title;
  String className;
  int questions;
  String dateLabel;
  final int? average;
  List<AssessmentQuestion> questionItems;
  int marksPerQuestion;
  double negativeMarks;

  int get totalMarks => questions * marksPerQuestion;
}

class AssessmentResult {
  AssessmentResult({
    required this.id,
    required this.title,
    required this.className,
    required this.completedAt,
    required this.questionCount,
    required this.marksPerQuestion,
    required this.negativeMarks,
    required this.anomalies,
    required this.roster,
    required this.responses,
    required this.answerKey,
  });

  final String id;
  final String title;
  final String className;
  final String completedAt;
  final int questionCount;
  final int marksPerQuestion;
  final double negativeMarks;
  final int anomalies;
  final List<Map<String, String>> roster;
  final Map<String, Map<String, String>> responses;
  final List<String> answerKey;

  int get capturedStudents => roster
      .where(
        (student) => List.generate(
          questionCount,
          (i) => responses['$i']?.containsKey(student['studentId']) ?? false,
        ).any((seen) => seen),
      )
      .length;

  int get totalResponses =>
      responses.values.fold<int>(0, (sum, item) => sum + item.length);

  bool isPresent(String studentId) => List.generate(
    questionCount,
    (i) => responses['$i']?.containsKey(studentId) ?? false,
  ).any((seen) => seen);

  int correctCount(String studentId) {
    var count = 0;
    for (var i = 0; i < questionCount; i++) {
      if (responses['$i']?[studentId] == answerKey[i]) count++;
    }
    return count;
  }

  int wrongCount(String studentId) {
    var count = 0;
    for (var i = 0; i < questionCount; i++) {
      final answer = responses['$i']?[studentId];
      if (answer != null && answer != answerKey[i]) count++;
    }
    return count;
  }

  int unansweredCount(String studentId) {
    var count = 0;
    for (var i = 0; i < questionCount; i++) {
      if (responses['$i']?[studentId] == null) count++;
    }
    return count;
  }

  double score(String studentId) =>
      correctCount(studentId) * marksPerQuestion -
      wrongCount(studentId) * negativeMarks;

  double get maximumScore => (questionCount * marksPerQuestion).toDouble();

  double get averagePercentage {
    final presentStudents = roster
        .where((student) => isPresent(student['studentId']!))
        .toList();
    if (presentStudents.isEmpty || maximumScore == 0) return 0;
    final total = presentStudents.fold<double>(
      0,
      (sum, student) => sum + score(student['studentId']!),
    );
    return (total / presentStudents.length / maximumScore) * 100;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'className': className,
    'completedAt': completedAt,
    'questionCount': questionCount,
    'marksPerQuestion': marksPerQuestion,
    'negativeMarks': negativeMarks,
    'anomalies': anomalies,
    'roster': roster,
    'responses': responses,
    'answerKey': answerKey,
  };

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    final rawResponses = Map<String, dynamic>.from(json['responses'] as Map);
    return AssessmentResult(
      id: json['id'] as String,
      title: json['title'] as String,
      className: json['className'] as String,
      completedAt: json['completedAt'] as String,
      questionCount: json['questionCount'] as int,
      marksPerQuestion: json['marksPerQuestion'] as int,
      negativeMarks: (json['negativeMarks'] as num).toDouble(),
      anomalies: json['anomalies'] as int,
      roster: (json['roster'] as List)
          .map((item) => Map<String, String>.from(item as Map))
          .toList(),
      responses: rawResponses.map(
        (key, value) => MapEntry(key, Map<String, String>.from(value as Map)),
      ),
      answerKey: (json['answerKey'] as List).cast<String>(),
    );
  }
}

class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key});

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int selectedIndex = 0;
  final List<AssessmentResult> savedResults = [];
  static const String _resultsStorageKey = 'classroom_vision_results_v1';

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_resultsStorageKey);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw) as List;
      final loaded = decoded
          .map(
            (item) => AssessmentResult.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
      if (mounted) {
        setState(() {
          savedResults
            ..clear()
            ..addAll(loaded);
        });
      }
    } catch (_) {
      // Ignore an invalid local cache; a future completed scan can recreate it.
    }
  }

  Future<void> _saveResult(AssessmentResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = [
      result,
      ...savedResults.where((item) => item.id != result.id),
    ];
    await prefs.setString(
      _resultsStorageKey,
      jsonEncode(updated.map((item) => item.toJson()).toList()),
    );
    if (mounted) {
      setState(() {
        savedResults
          ..clear()
          ..addAll(updated);
      });
    }
  }

  final List<Classroom> classrooms = [
    Classroom(
      name: 'Computer Science 101',
      subject: 'Computer Science',
      room: 'Room 204',
      roster: [
        Student(
          name: 'Aarav Sharma',
          rollNumber: 'CS001',
          studentId: 'CV-CS-001',
        ),
        Student(
          name: 'Ananya Reddy',
          rollNumber: 'CS002',
          studentId: 'CV-CS-002',
        ),
        Student(
          name: 'Ishaan Mehta',
          rollNumber: 'CS003',
          studentId: 'CV-CS-003',
        ),
        Student(
          name: 'Diya Patel',
          rollNumber: 'CS004',
          studentId: 'CV-CS-004',
        ),
        Student(name: 'Kabir Rao', rollNumber: 'CS005', studentId: 'CV-CS-005'),
      ],
      color: const Color(0xFF3157D5),
    ),
    Classroom(
      name: 'Artificial Intelligence',
      subject: 'AI & Machine Learning',
      room: 'Lab 03',
      roster: [
        Student(
          name: 'Meera Nair',
          rollNumber: 'AI001',
          studentId: 'CV-AI-001',
        ),
        Student(name: 'Arjun Das', rollNumber: 'AI002', studentId: 'CV-AI-002'),
        Student(name: 'Sana Khan', rollNumber: 'AI003', studentId: 'CV-AI-003'),
      ],
      color: const Color(0xFF16A477),
    ),
    Classroom(
      name: 'Data Structures',
      subject: 'Computer Science',
      room: 'Room 108',
      roster: [
        Student(
          name: 'Rohan Verma',
          rollNumber: 'DS001',
          studentId: 'CV-DS-001',
        ),
        Student(name: 'Tara Iyer', rollNumber: 'DS002', studentId: 'CV-DS-002'),
        Student(
          name: 'Vivaan Shah',
          rollNumber: 'DS003',
          studentId: 'CV-DS-003',
        ),
        Student(name: 'Aditi Rao', rollNumber: 'DS004', studentId: 'CV-DS-004'),
      ],
      color: const Color(0xFFE9A23B),
    ),
  ];

  final List<Assessment> assessments = [
    Assessment(
      title: 'Data Structures Quiz',
      className: 'Computer Science 101',
      questions: 10,
      dateLabel: 'Today',
      average: 86,
    ),
    Assessment(
      title: 'Python Fundamentals',
      className: 'Artificial Intelligence',
      questions: 15,
      dateLabel: 'Yesterday',
      average: 78,
    ),
    Assessment(
      title: 'Database Management',
      className: 'Computer Science 101',
      questions: 20,
      dateLabel: '12 Nov',
      average: 91,
    ),
  ];

  void showNotice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void addClass(String name, String subject, String room) {
    setState(() {
      classrooms.add(
        Classroom(
          name: name,
          subject: subject,
          room: room,
          roster: [],
          color: AppColors.primary,
        ),
      );
    });
  }

  void addAssessment(String title, String className, int questions) {
    setState(() {
      assessments.insert(
        0,
        Assessment(
          title: title,
          className: className,
          questions: questions,
          dateLabel: 'Just created',
        ),
      );
    });
  }

  void openScannerSetup() {
    if (classrooms.isEmpty) {
      showNotice('Create a class and add students before scanning.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ScanSetupPage(
          classrooms: classrooms,
          assessments: assessments,
          onComplete: _saveResult,
        ),
      ),
    );
  }

  void openCreateClass() {
    showDialog<void>(
      context: context,
      builder: (_) => CreateClassDialog(onCreate: addClass),
    );
  }

  void openCreateAssessment() {
    if (classrooms.isEmpty) {
      showNotice('Create a class before building an assessment.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AssessmentBuilderPage(
          classNames: classrooms.map((item) => item.name).toList(),
          onSave: (assessment) {
            setState(() => assessments.insert(0, assessment));
          },
        ),
      ),
    );
  }

  void openAssessment(Assessment assessment) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AssessmentDetailsPage(
          assessment: assessment,
          onEditAssessment: () => openEditAssessment(assessment),
          onChanged: () => setState(() {}),
        ),
      ),
    );
  }

  Future<void> openEditAssessment(Assessment assessment) async {
    if (classrooms.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AssessmentBuilderPage(
          classNames: classrooms.map((item) => item.name).toList(),
          initialAssessment: assessment,
          onSave: (updated) {
            setState(() {
              assessment
                ..title = updated.title
                ..className = updated.className
                ..questions = updated.questions
                ..questionItems = updated.questionItems
                ..marksPerQuestion = updated.marksPerQuestion
                ..negativeMarks = updated.negativeMarks
                ..dateLabel = 'Edited just now';
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        classrooms: classrooms,
        assessments: assessments,
        onClassesTap: () => setState(() => selectedIndex = 1),
        onAssessmentsTap: () => setState(() => selectedIndex = 2),
        onCreateAssessment: openCreateAssessment,
        onScanTap: openScannerSetup,
      ),
      ClassesPage(
        classrooms: classrooms,
        onAddClass: openCreateClass,
        onOpenClass: (classroom) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ClassDetailsPage(
                classroom: classroom,
                onChanged: () => setState(() {}),
              ),
            ),
          );
        },
      ),
      AssessmentsPage(
        assessments: assessments,
        onCreateAssessment: openCreateAssessment,
        onOpenAssessment: openAssessment,
        onEditAssessment: openEditAssessment,
      ),
      ResultsPage(results: savedResults),
      const ProfilePage(),
    ];

    final content = IndexedStack(index: selectedIndex, children: pages);

    // Mobile-first navigation: all five destinations remain available in the
    // bottom bar. Existing page instances and callbacks are preserved.
    return Scaffold(
      body: SafeArea(child: content),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          height: 68,
          elevation: 0,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.softPrimary,
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() => selectedIndex = index);
          },
          destinations: [
            for (final item in _navItems)
              NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon, color: AppColors.primary),
                label: item.label,
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

const _navItems = [
  _NavItem(Icons.grid_view_rounded, Icons.grid_view_rounded, 'Home'),
  _NavItem(Icons.groups_outlined, Icons.groups_rounded, 'Classes'),
  _NavItem(Icons.assignment_outlined, Icons.assignment_rounded, 'Assessments'),
  _NavItem(Icons.insights_outlined, Icons.insights_rounded, 'Results'),
  _NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
];

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.classrooms,
    required this.assessments,
    required this.onClassesTap,
    required this.onAssessmentsTap,
    required this.onCreateAssessment,
    required this.onScanTap,
  });

  final List<Classroom> classrooms;
  final List<Assessment> assessments;
  final VoidCallback onClassesTap;
  final VoidCallback onAssessmentsTap;
  final VoidCallback onCreateAssessment;
  final VoidCallback onScanTap;

  @override
  Widget build(BuildContext context) {
    final totalStudents = classrooms.fold<int>(0, (sum, item) => sum + item.students);
    final completed = assessments.where((item) => item.average != null).length;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF4B73E8), AppColors.primary]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.visibility_rounded, color: Colors.white, size: 23),
                  ),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Classroom Vision', style: TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                      SizedBox(height: 2),
                      Text('TEACHER WORKSPACE', style: TextStyle(color: AppColors.muted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
                    ]),
                  ),
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: AppColors.border)),
                    child: IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, size: 21, color: AppColors.ink), tooltip: 'Notifications'),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text('$greeting 👋', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: AppColors.ink, letterSpacing: -0.8)),
              const SizedBox(height: 5),
              const Text('Ready to make today’s learning count?', style: TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 22),
              _HomeStartCard(onTap: onScanTap),
              const SizedBox(height: 25),
              Row(children: [
                const Expanded(child: Text('Your workspace', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink, letterSpacing: -0.4))),
                TextButton(onPressed: onClassesTap, child: const Text('Manage')),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _HomeStatCard(icon: Icons.groups_2_outlined, label: 'Students', value: '$totalStudents', tint: AppColors.softPrimary, accent: AppColors.primary)),
                const SizedBox(width: 10),
                Expanded(child: _HomeStatCard(icon: Icons.menu_book_outlined, label: 'Classes', value: '${classrooms.length}', tint: const Color(0xFFEAF4FC), accent: const Color(0xFF3685C8))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _HomeStatCard(icon: Icons.assignment_outlined, label: 'Assessments', value: '${assessments.length}', tint: const Color(0xFFE6F6F0), accent: AppColors.green)),
                const SizedBox(width: 10),
                Expanded(child: _HomeStatCard(icon: Icons.insights_outlined, label: 'Graded', value: '$completed', tint: const Color(0xFFFDF3E1), accent: AppColors.orange)),
              ]),
              const SizedBox(height: 26),
              const Text('Quick access', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink, letterSpacing: -0.4)),
              const SizedBox(height: 11),
              _HomeActionTile(icon: Icons.groups_2_rounded, title: 'My classes', subtitle: 'Manage students and QR placards', color: AppColors.primary, onTap: onClassesTap),
              const SizedBox(height: 9),
              _HomeActionTile(icon: Icons.assignment_rounded, title: 'Assessments', subtitle: 'Create and manage MCQ assessments', color: AppColors.green, onTap: onAssessmentsTap),
              const SizedBox(height: 9),
              _HomeActionTile(icon: Icons.add_circle_outline_rounded, title: 'Create assessment', subtitle: 'Set questions and answer key', color: AppColors.orange, onTap: onCreateAssessment),
              const SizedBox(height: 26),
              Row(children: [
                const Expanded(child: Text('Recent assessments', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink, letterSpacing: -0.4))),
                TextButton(onPressed: onAssessmentsTap, child: const Text('See all')),
              ]),
              const SizedBox(height: 8),
              if (assessments.isEmpty)
                const _HomeEmptyCard(icon: Icons.assignment_outlined, title: 'Nothing here yet', message: 'Your assessments will appear here once you create one.')
              else
                ...assessments.take(2).map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: AssessmentTile(assessment: item, onTap: onAssessmentsTap),
                )),
              const SizedBox(height: 8),
              if (classrooms.isEmpty)
                const _HomeEmptyCard(icon: Icons.school_outlined, title: 'Add your first class', message: 'Create a class and add students to get started.')
              else
                TextButton.icon(onPressed: onClassesTap, icon: const Icon(Icons.arrow_forward_rounded, size: 17), label: Text('View all ${classrooms.length} classes'), style: TextButton.styleFrom(alignment: Alignment.centerLeft)),
            ]),
          ),
        ),
      ],
    );
  }
}

class _HomeStartCard extends StatelessWidget {
  const _HomeStartCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF3157D5), Color(0xFF203FAD)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(23),
      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.20), blurRadius: 22, offset: const Offset(0, 10))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(30)), child: const Text('CLASSROOM ASSESSMENT', style: TextStyle(color: Color(0xFFDCE6FF), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.0))),
      const SizedBox(height: 15),
      const Text('Turn every response\ninto insight.', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800, height: 1.16, letterSpacing: -0.6)),
      const SizedBox(height: 7),
      const Text('Capture student answers, review scans and grade your class.', style: TextStyle(color: Color(0xFFDCE6FF), fontSize: 12, height: 1.45)),
      const SizedBox(height: 18),
      SizedBox(height: 45, child: FilledButton.icon(
        onPressed: onTap,
        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
        icon: const Icon(Icons.document_scanner_rounded, size: 18),
        label: const Text('Start classroom scan', style: TextStyle(fontWeight: FontWeight.w800)),
      )),
    ]),
  );
}

class _HomeStatCard extends StatelessWidget {
  const _HomeStatCard({required this.icon, required this.label, required this.value, required this.tint, required this.accent});
  final IconData icon;
  final String label;
  final String value;
  final Color tint;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: AppColors.border)),
    child: Row(children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: accent, size: 19)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.ink, height: 1.1)), const SizedBox(height: 3), Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)])),
    ]),
  );
}

class _HomeActionTile extends StatelessWidget {
  const _HomeActionTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 21)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ink)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.muted))])),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ]),
      ),
    ),
  );
}

class _HomeEmptyCard extends StatelessWidget {
  const _HomeEmptyCard({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Row(children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: AppColors.muted)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ink)), const SizedBox(height: 3), Text(message, style: const TextStyle(fontSize: 11, color: AppColors.muted))])),
    ]),
  );
}


class ClassesPage extends StatelessWidget {
  const ClassesPage({
    super.key,
    required this.classrooms,
    required this.onAddClass,
    required this.onOpenClass,
  });

  final List<Classroom> classrooms;
  final VoidCallback onAddClass;
  final ValueChanged<Classroom> onOpenClass;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              PageHeader(
                eyebrow: 'TEACHING SPACE',
                title: 'My classes',
                subtitle: 'Organise classrooms and student rosters.',
                action: IconButton.filled(
                  onPressed: onAddClass,
                  icon: const Icon(Icons.add_rounded),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softPrimary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Your class list is currently stored on this device as demo data.',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              ...classrooms.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClassTile(
                    classroom: item,
                    onTap: () => onOpenClass(item),
                  ),
                ),
              ),
              if (classrooms.isEmpty)
                const EmptyState(
                  icon: Icons.groups_outlined,
                  title: 'No classes added',
                  message: 'Use the plus button to create your first class.',
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

class AssessmentsPage extends StatelessWidget {
  const AssessmentsPage({
    super.key,
    required this.assessments,
    required this.onCreateAssessment,
    required this.onOpenAssessment,
    required this.onEditAssessment,
  });

  final List<Assessment> assessments;
  final VoidCallback onCreateAssessment;
  final ValueChanged<Assessment> onOpenAssessment;
  final ValueChanged<Assessment> onEditAssessment;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              PageHeader(
                eyebrow: 'ASSESSMENT CENTRE',
                title: 'Assessments',
                subtitle: 'Create quizzes and review classroom activity.',
                action: IconButton.filled(
                  onPressed: onCreateAssessment,
                  icon: const Icon(Icons.add_rounded),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      color: AppColors.primary,
                      size: 25,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Create an MCQ assessment, define its answer key, then use the classroom scanner to capture responses.',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ALL ASSESSMENTS',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              if (assessments.isEmpty)
                const EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'Nothing here yet',
                  message: 'Create an assessment to begin.',
                )
              else
                ...assessments.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: AssessmentTile(
                      assessment: item,
                      onTap: () => onOpenAssessment(item),
                      onEdit: () => onEditAssessment(item),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _QuestionDraft {
  _QuestionDraft()
    : prompt = TextEditingController(),
      options = List.generate(4, (_) => TextEditingController());

  final TextEditingController prompt;
  final List<TextEditingController> options;
  int correctOption = 0;

  void dispose() {
    prompt.dispose();
    for (final option in options) {
      option.dispose();
    }
  }
}

class AssessmentBuilderPage extends StatefulWidget {
  const AssessmentBuilderPage({
    super.key,
    required this.classNames,
    required this.onSave,
    this.initialAssessment,
  });

  final List<String> classNames;
  final ValueChanged<Assessment> onSave;
  final Assessment? initialAssessment;

  @override
  State<AssessmentBuilderPage> createState() => _AssessmentBuilderPageState();
}

class _AssessmentBuilderPageState extends State<AssessmentBuilderPage> {
  final titleController = TextEditingController();
  final marksController = TextEditingController(text: '1');
  final negativeController = TextEditingController(text: '0');
  final List<_QuestionDraft> drafts = [_QuestionDraft()];
  String? selectedClass;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialAssessment;
    selectedClass =
        existing?.className ??
        (widget.classNames.isEmpty ? null : widget.classNames.first);
    if (existing != null) {
      titleController.text = existing.title;
      marksController.text = existing.marksPerQuestion.toString();
      negativeController.text = existing.negativeMarks.toString();
      for (final draft in drafts) {
        draft.dispose();
      }
      drafts.clear();
      if (existing.questionItems.isEmpty) {
        drafts.add(_QuestionDraft());
      } else {
        for (final question in existing.questionItems) {
          final draft = _QuestionDraft();
          draft.prompt.text = question.prompt;
          for (var i = 0; i < 4; i++) {
            draft.options[i].text = question.options[i];
          }
          draft.correctOption = question.correctOption;
          drafts.add(draft);
        }
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    marksController.dispose();
    negativeController.dispose();
    for (final draft in drafts) {
      draft.dispose();
    }
    super.dispose();
  }

  void addQuestion() {
    if (drafts.length >= 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('An assessment can contain up to 50 questions.'),
        ),
      );
      return;
    }
    setState(() => drafts.add(_QuestionDraft()));
  }

  void removeQuestion(int index) {
    if (drafts.length == 1) return;
    setState(() {
      drafts.removeAt(index).dispose();
    });
  }

  void saveAssessment() {
    final title = titleController.text.trim();
    final marks = int.tryParse(marksController.text.trim());
    final negative = double.tryParse(negativeController.text.trim());

    if (title.isEmpty || selectedClass == null) {
      _showError('Enter an assessment title and select a class.');
      return;
    }
    if (marks == null || marks < 1 || negative == null || negative < 0) {
      _showError('Enter valid marks. Negative marking cannot be below zero.');
      return;
    }

    final questions = <AssessmentQuestion>[];
    for (var i = 0; i < drafts.length; i++) {
      final draft = drafts[i];
      final prompt = draft.prompt.text.trim();
      final options = draft.options.map((c) => c.text.trim()).toList();
      if (prompt.isEmpty || options.any((option) => option.isEmpty)) {
        _showError('Complete the question and all four options for Q${i + 1}.');
        return;
      }
      questions.add(
        AssessmentQuestion(
          prompt: prompt,
          options: options,
          correctOption: draft.correctOption,
        ),
      );
    }

    widget.onSave(
      Assessment(
        title: title,
        className: selectedClass!,
        questions: questions.length,
        dateLabel: widget.initialAssessment == null
            ? 'Draft • just created'
            : widget.initialAssessment!.dateLabel,
        questionItems: questions,
        marksPerQuestion: marks,
        negativeMarks: negative,
      ),
    );
    Navigator.pop(context);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          widget.initialAssessment == null
              ? 'Assessment builder'
              : 'Edit assessment',
        ),
        actions: [
          TextButton.icon(
            onPressed: saveAssessment,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ASSESSMENT DETAILS',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Assessment title',
                    hintText: 'e.g. Data Structures Unit Test',
                    prefixIcon: Icon(Icons.assignment_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedClass,
                  decoration: const InputDecoration(
                    labelText: 'Class',
                    prefixIcon: Icon(Icons.groups_outlined),
                  ),
                  items: widget.classNames
                      .map(
                        (name) => DropdownMenuItem(
                          value: name,
                          child: Text(name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => selectedClass = value),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: marksController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Marks per question',
                          prefixIcon: Icon(Icons.star_outline_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: negativeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Negative marks',
                          prefixIcon: Icon(Icons.remove_circle_outline),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'QUESTIONS',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '${drafts.length}/50',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (drafts.length / 50).clamp(0.0, 1.0).toDouble(),
              minHeight: 5,
              backgroundColor: AppColors.border,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(drafts.length, (index) {
            final draft = drafts[index];
            return Container(
              key: ValueKey(draft),
              margin: const EdgeInsets.only(bottom: 13),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'QUESTION ${index + 1}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      if (drafts.length > 1)
                        IconButton(
                          tooltip: 'Remove question',
                          onPressed: () => removeQuestion(index),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.red,
                          ),
                        ),
                    ],
                  ),
                  TextField(
                    controller: draft.prompt,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Enter question',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'OPTIONS  •  SELECT THE CORRECT ANSWER',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5,
                    ),
                  ),
                  const SizedBox(height: 7),
                  RadioGroup<int>(
                    groupValue: draft.correctOption,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => draft.correctOption = value);
                      }
                    },
                    child: Column(
                      children: List.generate(
                        4,
                        (optionIndex) => AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          margin: const EdgeInsets.only(bottom: 7),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: draft.correctOption == optionIndex
                                ? AppColors.softPrimary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: draft.correctOption == optionIndex
                                  ? AppColors.primary.withValues(alpha: 0.35)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Radio<int>(
                                value: optionIndex,
                                activeColor: AppColors.primary,
                              ),
                              Container(
                                width: 25,
                                height: 25,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF0FF),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Text(
                                  String.fromCharCode(65 + optionIndex),
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: draft.options[optionIndex],
                                  decoration: InputDecoration(
                                    hintText:
                                        'Option ${String.fromCharCode(65 + optionIndex)}',
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'The selected radio button is the answer key for this question.',
                    style: TextStyle(color: AppColors.muted, fontSize: 10),
                  ),
                ],
              ),
            );
          }),
          OutlinedButton.icon(
            onPressed: addQuestion,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add another question'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: saveAssessment,
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: Text(
              widget.initialAssessment == null
                  ? 'Save assessment'
                  : 'Save changes',
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class AssessmentDetailsPage extends StatefulWidget {
  const AssessmentDetailsPage({
    super.key,
    required this.assessment,
    required this.onEditAssessment,
    required this.onChanged,
  });
  final Assessment assessment;
  final Future<void> Function() onEditAssessment;
  final VoidCallback onChanged;

  @override
  State<AssessmentDetailsPage> createState() => _AssessmentDetailsPageState();
}

class _AssessmentDetailsPageState extends State<AssessmentDetailsPage> {
  Assessment get assessment => widget.assessment;

  Future<void> _editQuestion(int index) async {
    final original = assessment.questionItems[index];
    final result = await showDialog<AssessmentQuestion>(
      context: context,
      builder: (_) => QuestionEditDialog(question: original, number: index + 1),
    );
    if (result != null) {
      setState(() => assessment.questionItems[index] = result);
      widget.onChanged();
    }
  }

  Future<void> _addQuestion() async {
    if (assessment.questionItems.length >= 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('An assessment can contain up to 50 questions.'),
        ),
      );
      return;
    }
    final result = await showDialog<AssessmentQuestion>(
      context: context,
      builder: (_) =>
          QuestionEditDialog(number: assessment.questionItems.length + 1),
    );
    if (result != null) {
      setState(() {
        assessment.questionItems.add(result);
        assessment.questions = assessment.questionItems.length;
      });
      widget.onChanged();
    }
  }

  void _deleteQuestion(int index) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete question?'),
        content: Text('Remove question ${index + 1} from this assessment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                assessment.questionItems.removeAt(index);
                assessment.questions = assessment.questionItems.length;
              });
              widget.onChanged();
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['A', 'B', 'C', 'D'];
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Assessment overview'),
        actions: [
          IconButton(
            tooltip: 'Edit assessment',
            onPressed: () async {
              await widget.onEditAssessment();
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: heroDecoration(radius: 19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ASSESSMENT',
                  style: TextStyle(
                    color: Color(0xFFC9D8FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  assessment.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  assessment.className,
                  style: const TextStyle(color: Color(0xFFDCE6FF)),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: [
                    _AssessmentStat(
                      value: '${assessment.questions}',
                      label: 'Questions',
                    ),
                    _AssessmentStat(
                      value: '${assessment.totalMarks}',
                      label: 'Total marks',
                    ),
                    _AssessmentStat(
                      value: assessment.negativeMarks.toString(),
                      label: 'Negative',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'ANSWER KEY',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          if (assessment.questionItems.isEmpty)
            const EmptyState(
              icon: Icons.info_outline,
              title: 'No question details',
              message:
                  'This assessment was created before the full builder was added.',
            )
          else
            ...List.generate(assessment.questionItems.length, (index) {
              final question = assessment.questionItems[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Q${index + 1}. ${question.prompt}',
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Edit question',
                          onPressed: () => _editQuestion(index),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Delete question',
                          onPressed: () => _deleteQuestion(index),
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppColors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ...List.generate(
                      4,
                      (optionIndex) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Icon(
                              optionIndex == question.correctOption
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              size: 16,
                              color: optionIndex == question.correctOption
                                  ? AppColors.green
                                  : AppColors.muted,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${labels[optionIndex]}. ${question.options[optionIndex]}',
                                style: TextStyle(
                                  color: optionIndex == question.correctOption
                                      ? AppColors.green
                                      : AppColors.muted,
                                  fontWeight:
                                      optionIndex == question.correctOption
                                      ? FontWeight.w800
                                      : FontWeight.normal,
                                  fontSize: 12,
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
            }),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addQuestion,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add question'),
          ),
        ],
      ),
    );
  }
}

class QuestionEditDialog extends StatefulWidget {
  const QuestionEditDialog({super.key, this.question, required this.number});
  final AssessmentQuestion? question;
  final int number;

  @override
  State<QuestionEditDialog> createState() => _QuestionEditDialogState();
}

class _QuestionEditDialogState extends State<QuestionEditDialog> {
  late final prompt = TextEditingController(
    text: widget.question?.prompt ?? '',
  );
  late final options = List.generate(
    4,
    (i) => TextEditingController(text: widget.question?.options[i] ?? ''),
  );
  int correct = 0;

  @override
  void initState() {
    super.initState();
    correct = widget.question?.correctOption ?? 0;
  }

  @override
  void dispose() {
    prompt.dispose();
    for (final option in options) {
      option.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.question == null
          ? 'Add question ${widget.number}'
          : 'Edit question ${widget.number}',
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: prompt,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Question text'),
          ),
          const SizedBox(height: 12),
          RadioGroup<int>(
            groupValue: correct,
            onChanged: (value) {
              if (value != null) setState(() => correct = value);
            },
            child: Column(
              children: List.generate(
                4,
                (i) => Row(
                  children: [
                    Radio<int>(value: i),
                    SizedBox(
                      width: 24,
                      child: Text(
                        String.fromCharCode(65 + i),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: options[i],
                        decoration: InputDecoration(
                          labelText: 'Option ${String.fromCharCode(65 + i)}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Select the radio button beside the correct answer.',
            style: TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final q = prompt.text.trim();
          final values = options.map((e) => e.text.trim()).toList();
          if (q.isEmpty || values.any((e) => e.isEmpty)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Enter the question and all four options.'),
              ),
            );
            return;
          }
          Navigator.pop(
            context,
            AssessmentQuestion(
              prompt: q,
              options: values,
              correctOption: correct,
            ),
          );
        },
        child: const Text('Save question'),
      ),
    ],
  );
}

class _AssessmentStat extends StatelessWidget {
  const _AssessmentStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w900,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: Color(0xFFDCE6FF), fontSize: 10),
      ),
    ],
  );
}

class ScanSetupPage extends StatefulWidget {
  const ScanSetupPage({
    super.key,
    required this.classrooms,
    required this.assessments,
    required this.onComplete,
  });

  final List<Classroom> classrooms;
  final List<Assessment> assessments;
  final Future<void> Function(AssessmentResult result) onComplete;

  @override
  State<ScanSetupPage> createState() => _ScanSetupPageState();
}

class _ScanSetupPageState extends State<ScanSetupPage> {
  late Classroom selectedClass;
  Assessment? selectedAssessment;

  List<Assessment> get availableAssessments => widget.assessments
      .where((assessment) => assessment.className == selectedClass.name)
      .toList();

  @override
  void initState() {
    super.initState();
    selectedClass = widget.classrooms.first;
    _selectFirstAssessment();
  }

  void _selectFirstAssessment() {
    final matches = availableAssessments;
    selectedAssessment = matches.isEmpty ? null : matches.first;
  }

  @override
  Widget build(BuildContext context) {
    final assessmentReady =
        selectedAssessment != null &&
        selectedAssessment!.questionItems.isNotEmpty &&
        selectedAssessment!.questionItems.length ==
            selectedAssessment!.questions;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Prepare classroom scan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: heroDecoration(radius: 22),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.white,
                  size: 32,
                ),
                SizedBox(height: 13),
                Text(
                  'LIVE CLASSROOM SCAN',
                  style: TextStyle(
                    color: Color(0xFFC9D8FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Get your camera ready',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Choose a class and an assessment with a completed answer key.',
                  style: TextStyle(
                    color: Color(0xFFDCE6FF),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'CLASSROOM',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<Classroom>(
            initialValue: selectedClass,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.groups_rounded),
            ),
            items: widget.classrooms
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(item.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                selectedClass = value;
                _selectFirstAssessment();
              });
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'ASSESSMENT',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<Assessment>(
            initialValue: selectedAssessment,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.assignment_rounded),
            ),
            hint: const Text('Select assessment'),
            items: availableAssessments
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(item.title, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => selectedAssessment = value),
          ),
          const SizedBox(height: 14),
          if (selectedAssessment == null)
            const _ScanInfoCard(
              icon: Icons.info_outline_rounded,
              message:
                  'No assessment is assigned to this class yet. Create an assessment first.',
            )
          else if (!assessmentReady)
            const _ScanInfoCard(
              icon: Icons.edit_note_rounded,
              message:
                  'This assessment has no complete answer key. Open it, add all questions and choose the correct answer for each one before scanning.',
            )
          else
            _ScanInfoCard(
              icon: Icons.check_circle_outline_rounded,
              message:
                  '${selectedAssessment!.questions} questions • ${selectedAssessment!.totalMarks} total marks • ${selectedClass.roster.length} students enrolled',
              success: true,
            ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: assessmentReady && selectedClass.roster.isNotEmpty
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => VideoCapturePage(
                        classroom: selectedClass,
                        assessment: selectedAssessment!,
                        onComplete: widget.onComplete,
                      ),
                    ),
                  )
                : null,
            icon: const Icon(Icons.videocam_rounded),
            label: const Text('Start video capture'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Record one continuous classroom sweep. Mark each question change as students raise their next placard. The recording and timing markers are saved locally for the video-processing module.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanInfoCard extends StatelessWidget {
  const _ScanInfoCard({
    required this.icon,
    required this.message,
    this.success = false,
  });
  final IconData icon;
  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: success ? const Color(0xFFE6F6F0) : const Color(0xFFEAF0FF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(icon, color: success ? AppColors.green : AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

class VideoCapturePage extends StatefulWidget {
  const VideoCapturePage({
    super.key,
    required this.classroom,
    required this.assessment,
    required this.onComplete,
  });

  final Classroom classroom;
  final Assessment assessment;
  final Future<void> Function(AssessmentResult result) onComplete;

  @override
  State<VideoCapturePage> createState() => _VideoCapturePageState();
}

class _VideoCapturePageState extends State<VideoCapturePage> {
  CameraController? _camera;
  bool _initializing = true;
  bool _recording = false;
  bool _saving = false;
  String? _cameraError;
  String? _savedVideoPath;
  String? _savedMetadataPath;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  int _questionIndex = 0;
  final List<Map<String, dynamic>> _markers = [];

  int get _questionCount => widget.assessment.questions;
  Duration get _elapsed => _stopwatch.elapsed;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (mounted) {
      setState(() {
        _initializing = true;
        _cameraError = null;
      });
    }
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw Exception('No camera was found on this device.');
      final rearCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        rearCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _initializing = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _cameraError = error.toString();
          _initializing = false;
        });
      }
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _startRecording() async {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized || _recording) return;
    try {
      await camera.startVideoRecording();
      _stopwatch
        ..reset()
        ..start();
      _markers
        ..clear()
        ..add({
          'question': 1,
          'elapsedMs': 0,
          'recordedAt': DateTime.now().toIso8601String(),
        });
      setState(() {
        _questionIndex = 0;
        _recording = true;
        _savedVideoPath = null;
        _savedMetadataPath = null;
      });
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } catch (error) {
      _showMessage('Could not start recording: $error');
    }
  }

  void _markNextQuestion() {
    if (!_recording || _questionIndex + 1 >= _questionCount) return;
    setState(() {
      _questionIndex++;
      _markers.add({
        'question': _questionIndex + 1,
        'elapsedMs': _elapsed.inMilliseconds,
        'recordedAt': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<void> _stopAndSave() async {
    final camera = _camera;
    if (camera == null || !_recording || _saving) return;
    setState(() => _saving = true);
    _ticker?.cancel();
    _stopwatch.stop();
    try {
      final recordedFile = await camera.stopVideoRecording();
      final documents = await getApplicationDocumentsDirectory();
      final folder = Directory('${documents.path}/classroom_videos');
      await folder.create(recursive: true);
      final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final videoFile = File('${folder.path}/classroom_$stamp.mp4');
      await File(recordedFile.path).copy(videoFile.path);
      final metadata = <String, dynamic>{
        'version': 1,
        'className': widget.classroom.name,
        'assessmentTitle': widget.assessment.title,
        'questionCount': _questionCount,
        'durationMs': _elapsed.inMilliseconds,
        'createdAt': DateTime.now().toIso8601String(),
        'videoPath': videoFile.path,
        'markers': _markers,
        'processingStatus': 'pending',
      };
      final metadataFile = File('${folder.path}/classroom_$stamp.json');
      await metadataFile.writeAsString(jsonEncode(metadata));
      if (!mounted) return;
      setState(() {
        _recording = false;
        _saving = false;
        _savedVideoPath = videoFile.path;
        _savedMetadataPath = metadataFile.path;
      });
      _showMessage('Video and question markers saved on this device.');
    } catch (error) {
      if (mounted) {
        setState(() {
          _recording = false;
          _saving = false;
        });
        _showMessage('Could not save recording: $error');
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<bool> _confirmLeave() async {
    if (!_recording) return true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recording in progress'),
        content: const Text('Stop and save the video before leaving this screen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Stop and save'),
          ),
        ],
      ),
    );
    if (leave != true) return false;
    await _stopAndSave();
    return !_recording;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _stopwatch.stop();
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    final saved = _savedVideoPath != null;
    final progress = _questionCount == 0
        ? 0.0
        : ((_questionIndex + 1) / _questionCount).clamp(0.0, 1.0).toDouble();
    final screenHeight = MediaQuery.sizeOf(context).height;
    return WillPopScope(
      onWillPop: _confirmLeave,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(title: const Text('Classroom video capture')),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _recording ? AppColors.red : AppColors.border,
                      width: _recording ? 2 : 1,
                    ),
                    boxShadow: AppShadows.card,
                  ),
                  child: _initializing
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : _cameraError != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  height: 64,
                                  width: 64,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.10),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.videocam_off_rounded,
                                    color: Colors.white70,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  _cameraError!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: _initializeCamera,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Retry camera'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            if (camera != null && camera.value.isInitialized)
                              CameraPreview(camera),
                            IgnorePointer(
                              child: CustomPaint(painter: _CaptureGridPainter()),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 3,
                                backgroundColor: Colors.white24,
                                color: Colors.white,
                              ),
                            ),
                            Positioned(
                              top: 14,
                              left: 14,
                              right: 14,
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _recording
                                          ? AppColors.red
                                          : Colors.black.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _recording
                                              ? Icons.fiber_manual_record
                                              : Icons.videocam,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          _recording
                                              ? 'REC  ${_formatDuration(_elapsed)}'
                                              : 'READY',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Q${_questionIndex + 1} / $_questionCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!_recording && !saved)
                              Positioned(
                                bottom: 16,
                                left: 16,
                                right: 16,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'Keep the full classroom in frame',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: screenHeight * 0.52),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                    border: Border(top: BorderSide(color: AppColors.border)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x14101828),
                        blurRadius: 24,
                        offset: Offset(0, -6),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 42,
                              width: 42,
                              decoration: BoxDecoration(
                                color: AppColors.softPrimary,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.videocam_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.classroom.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.assessment.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: saved
                                  ? 'Saved'
                                  : _recording
                                  ? 'Recording'
                                  : 'Ready',
                              color: saved
                                  ? AppColors.green
                                  : _recording
                                  ? AppColors.red
                                  : AppColors.primary,
                              icon: saved
                                  ? Icons.check_circle_rounded
                                  : _recording
                                  ? Icons.fiber_manual_record
                                  : Icons.videocam_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _captureStat(
                                  'QUESTIONS MARKED',
                                  '${_markers.length}',
                                ),
                              ),
                              Expanded(
                                child: _captureStat(
                                  'DURATION',
                                  _formatDuration(_elapsed),
                                ),
                              ),
                              Expanded(
                                child: _captureStat(
                                  'TOTAL QUESTIONS',
                                  '$_questionCount',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (saved) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.successSoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.green,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Recording saved. Question timing metadata is ready for video processing.',
                                    style: TextStyle(
                                      color: AppColors.ink,
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Video: $_savedVideoPath',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            'Markers: $_savedMetadataPath',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed:
                                  _savedVideoPath == null ||
                                      _savedMetadataPath == null
                                  ? null
                                  : () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => VideoProcessingPage(
                                          videoPath: _savedVideoPath!,
                                          metadataPath: _savedMetadataPath!,
                                          assessmentTitle:
                                              widget.assessment.title,
                                          classroom: widget.classroom,
                                          assessment: widget.assessment,
                                          onResultSaved: widget.onComplete,
                                        ),
                                      ),
                                    ),
                              icon: const Icon(Icons.video_file_rounded),
                              label: const Text('Process video & extract frames'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Back to assessment setup'),
                            ),
                          ),
                        ] else if (_recording) ...[
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _questionIndex + 1 < _questionCount
                                  ? _markNextQuestion
                                  : null,
                              icon: const Icon(Icons.skip_next_rounded),
                              label: Text(
                                _questionIndex + 1 < _questionCount
                                    ? 'Mark transition to Q${_questionIndex + 2}'
                                    : 'Last question reached',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.softPrimary,
                                foregroundColor: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _saving ? null : _stopAndSave,
                              icon: const Icon(Icons.stop_circle_rounded),
                              label: Text(
                                _saving
                                    ? 'Saving video…'
                                    : 'Stop and save recording',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.red,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ] else ...[
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed:
                                  camera != null &&
                                      camera.value.isInitialized &&
                                      !_saving
                                  ? _startRecording
                                  : null,
                              icon: const Icon(Icons.fiber_manual_record_rounded),
                              label: const Text('Start classroom recording'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.red,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Text(
                          'Silent video capture • Keep the phone steady and sweep slowly. Mark the question change immediately after students switch placards.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _captureStat(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    ],
  );
}


class VideoProcessingPage extends StatefulWidget {
  const VideoProcessingPage({
    super.key,
    required this.videoPath,
    required this.metadataPath,
    required this.assessmentTitle,
    required this.classroom,
    required this.assessment,
    required this.onResultSaved,
  });

  final Future<void> Function(AssessmentResult result) onResultSaved;
  final String videoPath;
  final String metadataPath;
  final String assessmentTitle;
  final Classroom classroom;
  final Assessment assessment;

  @override
  State<VideoProcessingPage> createState() => _VideoProcessingPageState();
}

class _VideoProcessingPageState extends State<VideoProcessingPage> {
  VideoPlayerController? _player;
  bool _loading = true;
  bool _processing = false;
  bool _complete = false;
  String? _error;
  int _fps = 10;
  int _processed = 0;
  int _total = 0;
  int _failed = 0;
  int _extracted = 0;
  int _durationMs = 0;
  String? _framesDirectory;
  List<Map<String, dynamic>> _markers = [];
  bool _scanningFrames = false;
  int _scanProcessed = 0;
  int _scanTotal = 0;
  int _scanFailed = 0;
  int _recognized = 0;
  int _unknown = 0;
  int _conflicts = 0;
  String? _scanReportPath;
  final Map<String, Map<String, String>> _frameResponses = {};
  final Map<String, Map<String, Map<String, int>>> _responseVotes = {};
  final Set<String> _seenPayloads = {};
  final TextEditingController _macServerController = TextEditingController(text: 'http://192.168.1.10:8765');
  bool _uploadingToMac = false;
  String? _macUploadMessage;
  late final MobileScannerController _imageScanner;

  double get _scanProgress => _scanTotal == 0 ? 0 : _scanProcessed / _scanTotal;
  double get _progress => _total == 0 ? 0 : _processed / _total;

  @override
  void initState() {
    super.initState();
    _imageScanner = MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
    );
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final metadataFile = File(widget.metadataPath);
      final metadata = jsonDecode(await metadataFile.readAsString()) as Map<String, dynamic>;
      _markers = (metadata['markers'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList()
        ..sort((a, b) => (a['elapsedMs'] as num).compareTo(b['elapsedMs'] as num));
      final player = VideoPlayerController.file(File(widget.videoPath));
      await player.initialize();
      _durationMs = player.value.duration.inMilliseconds;
      if (_durationMs <= 0) throw Exception('The saved video has no readable duration.');
      if (!mounted) {
        await player.dispose();
        return;
      }
      setState(() {
        _player = player;
        _loading = false;
      });
    } catch (error) {
      if (mounted) setState(() { _error = error.toString(); _loading = false; });
    }
  }

  int _questionAt(int timeMs) {
    var question = 1;
    for (final marker in _markers) {
      final markerTime = (marker['elapsedMs'] as num?)?.toInt() ?? 0;
      if (markerTime <= timeMs) {
        question = (marker['question'] as num?)?.toInt() ?? question;
      } else {
        break;
      }
    }
    return question;
  }

  Future<void> _extractFrames() async {
    if (_processing || _durationMs <= 0) return;
    setState(() {
      _processing = true;
      _complete = false;
      _error = null;
      _processed = 0;
      _failed = 0;
      _extracted = 0;
    });
    try {
      final video = File(widget.videoPath);
      if (!await video.exists()) throw Exception('The saved video file cannot be found.');
      final videoFolder = video.parent;
      final baseName = video.uri.pathSegments.last.replaceAll('.mp4', '');
      // Never delete a previous extraction: keep earlier outputs safe and create
      // a timestamped folder when this recording has already been processed.
      var framesDir = Directory('${videoFolder.path}/${baseName}_frames');
      if (await framesDir.exists()) {
        final stamp = DateTime.now().toIso8601String().replaceAll(RegExp(r'[:.]'), '-');
        framesDir = Directory('${videoFolder.path}/${baseName}_frames_$stamp');
      }
      await framesDir.create(recursive: true);

      final intervalMs = (1000 / _fps).round();
      final total = (_durationMs / intervalMs).ceil();
      setState(() { _total = total; _framesDirectory = framesDir.path; });
      final frameRecords = <Map<String, dynamic>>[];

      for (var index = 0; index < total; index++) {
        if (!mounted) return;
        final timeMs = index * intervalMs;
        if (timeMs >= _durationMs) break;
        try {
          final framePath = await vt.VideoThumbnail.thumbnailFile(
            video: widget.videoPath,
            thumbnailPath: framesDir.path,
            imageFormat: vt.ImageFormat.JPEG,
            maxWidth: 1600,
            timeMs: timeMs,
            quality: 90,
          );
          if (framePath == null || framePath.isEmpty) {
            _failed++;
          } else {
            final source = File(framePath);
            final targetPath = '${framesDir.path}/frame_${(index + 1).toString().padLeft(6, '0')}.jpg';
            if (source.path != targetPath) await source.rename(targetPath);
            frameRecords.add({
              'index': index,
              'timeMs': timeMs,
              'question': _questionAt(timeMs),
              'path': targetPath,
            });
          }
        } catch (_) {
          _failed++;
        }
        if (mounted) setState(() => _processed = index + 1);
      }

      _extracted = frameRecords.length;
      final manifest = <String, dynamic>{
        'version': 1,
        'videoPath': widget.videoPath,
        'assessmentTitle': widget.assessmentTitle,
        'durationMs': _durationMs,
        'sampleRateFps': _fps,
        'frameIntervalMs': intervalMs,
        'totalFramesAttempted': _processed,
        'framesExtracted': frameRecords.length,
        'framesFailed': _failed,
        'framesDirectory': framesDir.path,
        'frames': frameRecords,
      };
      final manifestFile = File('${framesDir.path}/frames_manifest.json');
      await manifestFile.writeAsString(const JsonEncoder.withIndent('  ').convert(manifest));

      final metadataFile = File(widget.metadataPath);
      final metadata = jsonDecode(await metadataFile.readAsString()) as Map<String, dynamic>;
      metadata['processingStatus'] = 'frames_extracted';
      metadata['frameExtraction'] = {
        'sampleRateFps': _fps,
        'framesDirectory': framesDir.path,
        'manifestPath': manifestFile.path,
        'framesExtracted': frameRecords.length,
        'framesFailed': _failed,
        'completedAt': DateTime.now().toIso8601String(),
      };
      await metadataFile.writeAsString(const JsonEncoder.withIndent('  ').convert(metadata));
      if (mounted) setState(() { _processing = false; _complete = true; });
    } catch (error) {
      if (mounted) setState(() { _processing = false; _error = error.toString(); });
    }
  }


  String? _matchFramePlacard(String payload) {
    for (final student in widget.classroom.roster) {
      for (final option in const ['A', 'B', 'C', 'D']) {
        if (placardToken(widget.classroom, student, option) == payload) {
          return '${student.studentId}|$option';
        }
      }
    }
    return null;
  }

  Future<bool> _reviewDetectedResponses() async {
    final rows = <({Student student, int question})>[];
    for (final student in widget.classroom.roster) {
      for (var question = 0; question < widget.assessment.questions; question++) {
        rows.add((student: student, question: question));
      }
    }
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refreshDialog) => AlertDialog(
          title: const Text('Review detected answers'),
          content: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.sizeOf(dialogContext).height * 0.6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Check the detected answer for each student. Correct uncertain results before grading. “No response” leaves that answer blank.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final row = rows[index];
                      final questionKey = '${row.question}';
                      final current = _frameResponses[questionKey]?[row.student.studentId] ?? '';
                      final votes = _responseVotes[questionKey]?[row.student.studentId];
                      final needsReview = votes != null && votes.length > 1;
                      void choose(String value) {
                        final answers = _frameResponses.putIfAbsent(
                          questionKey,
                          () => <String, String>{},
                        );
                        if (value.isEmpty) {
                          answers.remove(row.student.studentId);
                        } else {
                          answers[row.student.studentId] = value;
                        }
                        refreshDialog(() {});
                      }

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: needsReview
                              ? AppColors.warningSoft
                              : AppColors.canvas,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: needsReview
                                ? AppColors.orange.withValues(alpha: 0.45)
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    row.student.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusBadge(
                                  label: 'Q${row.question + 1}',
                                  color: AppColors.primary,
                                ),
                                if (needsReview) ...[
                                  const SizedBox(width: 6),
                                  const StatusBadge(
                                    label: 'Conflict',
                                    color: AppColors.orange,
                                    icon: Icons.flag_rounded,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              row.student.rollNumber,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final option in const ['A', 'B', 'C', 'D'])
                                  InkWell(
                                    onTap: () => choose(option),
                                    borderRadius: BorderRadius.circular(12),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 140),
                                      height: 44,
                                      width: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: current == option
                                            ? AppColors.primary
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: current == option
                                              ? AppColors.primary
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        option,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: current == option
                                              ? Colors.white
                                              : AppColors.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                                InkWell(
                                  onTap: () => choose(''),
                                  borderRadius: BorderRadius.circular(12),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 140),
                                    height: 44,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: current.isEmpty
                                          ? AppColors.ink
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: current.isEmpty
                                            ? AppColors.ink
                                            : AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      'No response',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: current.isEmpty
                                            ? Colors.white
                                            : AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel grading'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Confirm answers'),
            ),
          ],
        ),
      ),
    );
    return confirmed == true;
  }

  Future<void> _scanExtractedFrames() async {
    if (_scanningFrames || _framesDirectory == null) return;
    setState(() {
      _scanningFrames = true;
      _scanProcessed = 0;
      _scanFailed = 0;
      _recognized = 0;
      _unknown = 0;
      _conflicts = 0;
      _scanReportPath = null;
      _frameResponses.clear();
      _responseVotes.clear();
      _seenPayloads.clear();
    });
    try {
      final manifestFile = File('$_framesDirectory/frames_manifest.json');
      if (!await manifestFile.exists()) {
        throw Exception('Frame manifest not found. Extract frames first.');
      }
      final manifest = jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>;
      final frames = (manifest['frames'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      _scanTotal = frames.length;
      if (frames.isEmpty) {
        throw Exception('No extracted frames were found in the manifest. Extract frames again before scanning.');
      }
      if (mounted) setState(() {});
      for (final frame in frames) {
        if (!mounted) return;
        final path = frame['path'] as String?;
        final questionNumber = (frame['question'] as num?)?.toInt() ?? 1;
        final questionIndex = questionNumber - 1;
        final validFrame = path != null &&
            questionIndex >= 0 &&
            questionIndex < widget.assessment.questions &&
            await File(path).exists();
        if (validFrame) {
          try {
            final capture = await _imageScanner.analyzeImage(
              path,
              formats: const [BarcodeFormat.qrCode],
            );
            for (final barcode in capture?.barcodes ?? const <Barcode>[]) {
              final payload = barcode.rawValue;
              if (payload == null || payload.isEmpty) continue;
              final match = _matchFramePlacard(payload);
              if (match == null) {
                if (_seenPayloads.add(payload)) _unknown++;
                continue;
              }
              final parts = match.split('|');
              final studentId = parts[0];
              final option = parts[1];
              final questionKey = '$questionIndex';
              final questionVotes = _responseVotes.putIfAbsent(questionKey, () => {});
              final studentVotes = questionVotes.putIfAbsent(studentId, () => <String, int>{});
              studentVotes[option] = (studentVotes[option] ?? 0) + 1;
            }
          } catch (_) {
            // A damaged or unreadable frame is skipped; remaining frames continue.
            _scanFailed++;
          }
        } else {
          _scanFailed++;
        }
        _scanProcessed++;
        if (_scanProcessed % 5 == 0 || _scanProcessed == _scanTotal) {
          if (mounted) setState(() {});
        }
      }

      // Consolidate repeated sightings using per-question majority voting.
      // A tie is deliberately left unanswered for teacher review.
      _frameResponses.clear();
      _recognized = 0;
      _conflicts = 0;
      for (final questionEntry in _responseVotes.entries) {
        final resolved = <String, String>{};
        for (final studentEntry in questionEntry.value.entries) {
          final votes = studentEntry.value;
          final ranked = votes.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final hasMultipleOptions = ranked.length > 1;
          final hasTie = ranked.length > 1 && ranked[0].value == ranked[1].value;
          if (hasMultipleOptions) _conflicts++;
          if (ranked.isNotEmpty && !hasTie) {
            resolved[studentEntry.key] = ranked.first.key;
            _recognized++;
          } else {
            // Tied evidence is deliberately withheld rather than guessed.
            if (!hasMultipleOptions) _conflicts++;
          }
        }
        _frameResponses[questionEntry.key] = resolved;
      }

      if (!await _reviewDetectedResponses()) {
        throw Exception('Grading cancelled. You can scan the extracted frames again when ready.');
      }

      final answerKey = widget.assessment.questionItems
          .map((question) => ['A', 'B', 'C', 'D'][question.correctOption.clamp(0, 3).toInt()])
          .toList();
      final report = <String, dynamic>{
        'version': 1,
        'assessmentTitle': widget.assessment.title,
        'className': widget.classroom.name,
        'processedAt': DateTime.now().toIso8601String(),
        'framesScanned': _scanProcessed,
        'framesFailedOrMissing': _scanFailed,
        'recognizedPlacardFrames': _recognized,
        'unknownQrPayloads': _unknown,
        'conflictingResponses': _conflicts,
        'answerKey': answerKey,
        'roster': widget.classroom.roster.map((student) => {
          'studentId': student.studentId,
          'name': student.name,
          'rollNumber': student.rollNumber,
        }).toList(),
        'responses': _frameResponses,
        'responseVoteEvidence': _responseVotes,
        'questionCoverage': List.generate(widget.assessment.questions, (index) {
          final values = (_frameResponses['$index'] ?? <String, String>{}).values;
          return {
            'question': index + 1,
            'answerKey': answerKey[index],
            'responses': values.length,
            'correctResponses': values.where((answer) => answer == answerKey[index]).length,
          };
        }),
        'limitations': [
          'Frames are scanned independently; no multi-frame object tracking is performed.',
          'Repeated matching placards are consolidated by student and question.',
          'Repeated detections are consolidated by majority vote; tied votes are withheld for teacher review.',
          'This report does not automatically grade or confirm absence.',
        ],
      };
      final reportFile = File('$_framesDirectory/qr_scan_report.json');
      await reportFile.writeAsString(const JsonEncoder.withIndent('  ').convert(report));
      final metadataFile = File(widget.metadataPath);
      final metadata = jsonDecode(await metadataFile.readAsString()) as Map<String, dynamic>;
      metadata['processingStatus'] = 'qr_frames_scanned';
      metadata['qrFrameScan'] = {
        'reportPath': reportFile.path,
        'framesScanned': _scanProcessed,
        'recognizedPlacardFrames': _recognized,
        'unknownQrPayloads': _unknown,
        'conflictingResponses': _conflicts,
        'completedAt': DateTime.now().toIso8601String(),
      };
      await metadataFile.writeAsString(const JsonEncoder.withIndent('  ').convert(metadata));

      final gradedResult = AssessmentResult(
        id: '${widget.assessment.title}_${DateTime.now().microsecondsSinceEpoch}',
        title: widget.assessment.title,
        className: widget.classroom.name,
        completedAt: DateTime.now().toIso8601String(),
        questionCount: widget.assessment.questions,
        marksPerQuestion: widget.assessment.marksPerQuestion,
        negativeMarks: widget.assessment.negativeMarks,
        anomalies: _unknown + _conflicts,
        roster: widget.classroom.roster.map((student) => {
          'studentId': student.studentId,
          'name': student.name,
          'rollNumber': student.rollNumber,
        }).toList(),
        responses: _frameResponses.map(
          (question, answers) => MapEntry(question, Map<String, String>.from(answers)),
        ),
        answerKey: answerKey,
      );
      await widget.onResultSaved(gradedResult);

      final questionCoverage = List.generate(widget.assessment.questions, (index) {
        final questionResponses = _frameResponses['$index'] ?? <String, String>{};
        final counts = <String, int>{'A': 0, 'B': 0, 'C': 0, 'D': 0};
        for (final answer in questionResponses.values) {
          if (counts.containsKey(answer)) counts[answer] = counts[answer]! + 1;
        }
        return {
          'question': index + 1,
          'answerKey': answerKey[index],
          'responses': questionResponses.length,
          'options': counts,
          'correctResponses': questionResponses.values.where((answer) => answer == answerKey[index]).length,
        };
      });
      final gradedJson = {
        ...gradedResult.toJson(),
        'questionCoverage': questionCoverage,
        'processingDiagnostics': {
          'framesAvailable': _scanTotal,
          'framesScanned': _scanProcessed,
          'framesFailedOrMissing': _scanFailed,
          'unknownQrPayloads': _unknown,
          'conflictingResponses': _conflicts,
          'reviewRequired': _unknown > 0 || _conflicts > 0,
        },
        'summary': {
          'capturedStudents': gradedResult.capturedStudents,
          'rosterSize': gradedResult.roster.length,
          'averagePercentage': gradedResult.averagePercentage,
          'maximumScore': gradedResult.maximumScore,
          'totalResponses': gradedResult.totalResponses,
        },
        'studentResults': gradedResult.roster.map((student) {
          final id = student['studentId']!;
          return {
            ...student,
            'present': gradedResult.isPresent(id),
            'correct': gradedResult.correctCount(id),
            'incorrect': gradedResult.wrongCount(id),
            'unanswered': gradedResult.unansweredCount(id),
            'score': gradedResult.score(id),
            'percentage': gradedResult.maximumScore == 0
                ? 0
                : gradedResult.score(id) / gradedResult.maximumScore * 100,
          };
        }).toList(),
      };
      final gradedFile = File('$_framesDirectory/graded_results.json');
      await gradedFile.writeAsString(const JsonEncoder.withIndent('  ').convert(gradedJson));
      final diagnosticsFile = File('$_framesDirectory/scan_diagnostics.json');
      await diagnosticsFile.writeAsString(const JsonEncoder.withIndent('  ').convert({
        'createdAt': DateTime.now().toIso8601String(),
        'framesAvailable': _scanTotal,
        'framesScanned': _scanProcessed,
        'recognizedStudentQuestionPairs': _recognized,
        'unknownQrPayloads': _unknown,
        'conflictingOrTiedPairs': _conflicts,
        'voteEvidence': _responseVotes,
        'note': 'Majority voting improves repeat consistency but does not replace visual tracking or guarantee detection of obscured, blurred or distant placards.',
      }));

      if (mounted) {
        setState(() {
          _scanReportPath = reportFile.path;
          _scanningFrames = false;
        });
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AssessmentResultsPage(
              result: gradedResult,
              reportPath: gradedFile.path,
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _scanningFrames = false);
      if (mounted) setState(() => _error = 'QR frame scan failed: $error');
    }
  }

  Future<void> _exportJsonToMac() async {
    if (_uploadingToMac || _framesDirectory == null) return;
    final base = _macServerController.text.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(base);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      setState(() => _macUploadMessage = 'Enter the Mac receiver address, e.g. http://192.168.1.25:8765');
      return;
    }
    setState(() { _uploadingToMac = true; _macUploadMessage = null; });
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final names = [
        'frames_manifest.json',
        'qr_scan_report.json',
        'graded_results.json',
        'scan_diagnostics.json',
      ];
      var sent = 0;
      for (final name in names) {
        final file = File('$_framesDirectory/$name');
        if (!await file.exists()) continue;
        final request = await client.postUrl(Uri.parse('$base/upload/$name'));
        request.headers.contentType = ContentType.json;
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        request.add(await file.readAsBytes());
        final response = await request.close();
        final body = await response.transform(utf8.decoder).join();
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception('$name: HTTP ${response.statusCode} $body');
        }
        sent++;
      }
      if (mounted) setState(() => _macUploadMessage = '$sent JSON files exported to your Mac.');
    } catch (error) {
      if (mounted) setState(() => _macUploadMessage = 'Export failed: $error');
    } finally {
      client.close(force: true);
      if (mounted) setState(() => _uploadingToMac = false);
    }
  }

  String _durationLabel(int milliseconds) {
    final duration = Duration(milliseconds: milliseconds);
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _player?.dispose();
    _imageScanner.dispose();
    _macServerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Video processing')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && player == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 60,
                      width: 60,
                      decoration: const BoxDecoration(
                        color: AppColors.errorSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.red,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.ink, height: 1.4),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                if (player != null && player.value.isInitialized)
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppShadows.card,
                    ),
                    child: AspectRatio(
                      aspectRatio: player.value.aspectRatio,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          VideoPlayer(player),
                          IconButton.filledTonal(
                            onPressed: () => setState(
                              () => player.value.isPlaying
                                  ? player.pause()
                                  : player.play(),
                            ),
                            iconSize: 34,
                            icon: Icon(
                              player.value.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  widget.assessmentTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Duration ${_durationLabel(_durationMs)} • ${_markers.length} question markers',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _StepCard(
                  step: 1,
                  done: _complete,
                  title: 'FRAME EXTRACTION RATE',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: _fps,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.speed_rounded),
                        ),
                        items: const [5, 10, 15]
                            .map(
                              (fps) => DropdownMenuItem(
                                value: fps,
                                child: Text('$fps frames per second'),
                              ),
                            )
                            .toList(),
                        onChanged: _processing
                            ? null
                            : (value) => setState(() => _fps = value ?? 10),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Estimated frames: ${(_durationMs / 1000 * _fps).ceil()} • Frames are saved as JPEG files and tagged with the question active at each timestamp.',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                      if (_processing || _complete) ...[
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _processing ? _progress : 1,
                            minHeight: 8,
                            backgroundColor: AppColors.border,
                            color: _complete ? AppColors.green : AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$_processed / $_total frames processed',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                            fontSize: 13,
                          ),
                        ),
                        if (_complete) ...[
                          const SizedBox(height: 8),
                          StatusBadge(
                            label: 'Extracted $_extracted frames • $_failed failed',
                            color: _failed > 0
                                ? AppColors.orange
                                : AppColors.green,
                            icon: Icons.check_circle_rounded,
                          ),
                          if (_framesDirectory != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Saved to: $_framesDirectory',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ],
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppColors.errorSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: AppColors.red,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: AppColors.red,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _processing ? null : _extractFrames,
                          icon: Icon(
                            _complete
                                ? Icons.refresh_rounded
                                : Icons.image_search_rounded,
                          ),
                          label: Text(
                            _processing
                                ? 'Extracting frames…'
                                : _complete
                                ? 'Extract again'
                                : 'Extract frames',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _StepCard(
                  step: 2,
                  done: _scanReportPath != null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: (!_complete || _scanningFrames)
                              ? null
                              : _scanExtractedFrames,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          label: Text(
                            _scanningFrames
                                ? 'Scanning QR frames…'
                                : 'Scan QR codes in frames',
                          ),
                        ),
                      ),
                      if (_scanningFrames || _scanReportPath != null) ...[
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _scanningFrames ? _scanProgress : 1,
                            minHeight: 8,
                            backgroundColor: AppColors.border,
                            color: _scanningFrames
                                ? AppColors.primary
                                : AppColors.green,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$_scanProcessed / $_scanTotal frames scanned',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                label: 'Recognized',
                                value: '$_recognized',
                                color: AppColors.green,
                                tint: AppColors.successSoft,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniStat(
                                label: 'Failed frames',
                                value: '$_scanFailed',
                                color: _scanFailed > 0
                                    ? AppColors.red
                                    : AppColors.ink,
                                tint: _scanFailed > 0
                                    ? AppColors.errorSoft
                                    : AppColors.canvas,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                label: 'Unknown QR',
                                value: '$_unknown',
                                color: _unknown > 0
                                    ? AppColors.orange
                                    : AppColors.ink,
                                tint: _unknown > 0
                                    ? AppColors.warningSoft
                                    : AppColors.canvas,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniStat(
                                label: 'Conflicts',
                                value: '$_conflicts',
                                color: _conflicts > 0
                                    ? AppColors.red
                                    : AppColors.ink,
                                tint: _conflicts > 0
                                    ? AppColors.errorSoft
                                    : AppColors.canvas,
                              ),
                            ),
                          ],
                        ),
                        if (_scanReportPath != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            'QR report saved: $_scanReportPath',
                            style: const TextStyle(
                              color: AppColors.green,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                if (_scanReportPath != null) ...[
                  const SizedBox(height: 12),
                  _StepCard(
                    step: 3,
                    title: 'EXPORT JSON TO YOUR MAC',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _macServerController,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.computer_rounded),
                            labelText: 'Mac receiver URL',
                            hintText: 'http://192.168.1.25:8765',
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.tonalIcon(
                            onPressed: _uploadingToMac ? null : _exportJsonToMac,
                            icon: _uploadingToMac
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.cloud_upload_outlined),
                            label: Text(
                              _uploadingToMac
                                  ? 'Exporting to Mac…'
                                  : 'Export JSON files to Mac',
                            ),
                          ),
                        ),
                        if (_macUploadMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _macUploadMessage!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        const Text(
                          'Your Mac and iPhone must be on the same Wi-Fi network, and the Python receiver must be running.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                const Text(
                  'Classroom scan: extracts higher-resolution frames, detects multiple QR codes per frame, and consolidates repeated sightings with majority voting. Tied responses are withheld for review; visual tracking is not yet implemented.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ],
            ),
    );
  }
}



class AssessmentResultsPage extends StatelessWidget {
  const AssessmentResultsPage({
    super.key,
    required this.result,
    required this.reportPath,
  });

  final AssessmentResult result;
  final String reportPath;

  Future<void> _exportPdf(BuildContext context) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text('Classroom Vision — Assessment Report',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Text(result.title),
          pw.Text('Class: ${result.className}'),
          pw.Text('Generated: ${DateTime.tryParse(result.completedAt)?.toLocal() ?? result.completedAt}'),
          pw.SizedBox(height: 14),
          pw.Table.fromTextArray(
            headers: ['Metric', 'Value'],
            data: [
              ['Students detected', '${result.capturedStudents}/${result.roster.length}'],
              ['Class average', '${result.averagePercentage.toStringAsFixed(1)}%'],
              ['Responses detected', '${result.totalResponses}'],
              ['Review flags', '${result.anomalies}'],
              ['Maximum marks', result.maximumScore.toStringAsFixed(1)],
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text('Student-wise results',
              style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table.fromTextArray(
            headers: ['Student', 'Status', 'Correct', 'Wrong', 'Unanswered', 'Score'],
            data: result.roster.map((student) {
              final id = student['studentId']!;
              return [
                '${student['name']} (${student['rollNumber']})',
                result.isPresent(id) ? 'Detected' : 'No response detected',
                '${result.correctCount(id)}',
                '${result.wrongCount(id)}',
                '${result.unansweredCount(id)}',
                '${result.score(id).toStringAsFixed(1)}/${result.maximumScore.toStringAsFixed(1)}',
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 14),
          pw.Text('Answer key: ${result.answerKey.asMap().entries.map((e) => 'Q${e.key + 1}: ${e.value}').join('  •  ')}'),
          pw.SizedBox(height: 8),
          pw.Text('No response detected is not confirmation of absence. Review flagged/conflicting scans before finalizing grades.',
              style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
    await Printing.layoutPdf(onLayout: (_) async => document.save());
  }

  @override
  Widget build(BuildContext context) {
    final detected = result.capturedStudents;
    final average = result.averagePercentage;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Assessment results'),
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            onPressed: () => _exportPdf(context),
            icon: const Icon(Icons.picture_as_pdf_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(18),
            radius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StatusBadge(
                  label: 'ASSESSMENT COMPLETE',
                  color: AppColors.green,
                  icon: Icons.check_circle_rounded,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _ScoreRing(percent: average, size: 92),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            result.className,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        label: 'Detected',
                        value: '$detected/${result.roster.length}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniStat(
                        label: 'Class average',
                        value: '${average.toStringAsFixed(1)}%',
                        color: scoreColor(average),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniStat(
                        label: 'Responses',
                        value: '${result.totalResponses}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ResultStatCard(
                  label: 'Review flags',
                  value: '${result.anomalies}',
                  icon: Icons.flag_outlined,
                  accent: result.anomalies > 0
                      ? AppColors.orange
                      : AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultStatCard(
                  label: 'Max marks',
                  value: result.maximumScore.toStringAsFixed(1),
                  icon: Icons.grade_outlined,
                  accent: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _QuestionAccuracyCard(result: result),
          const SizedBox(height: 22),
          const SectionHeading(
            title: 'STUDENT PERFORMANCE',
            subtitle: 'Correct, wrong and unanswered responses per student',
          ),
          const SizedBox(height: 12),
          ...result.roster.map((student) {
            final id = student['studentId']!;
            final present = result.isPresent(id);
            final score = result.score(id);
            final percentage = result.maximumScore == 0
                ? 0.0
                : score / result.maximumScore * 100;
            final name = student['name'] ?? 'Student';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: AppColors.softPrimary,
                          child: Text(
                            name.isEmpty ? '?' : name[0].toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                student['rollNumber'] ?? '',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        present
                            ? StatusBadge(
                                label:
                                    '${score.toStringAsFixed(1)}/${result.maximumScore.toStringAsFixed(1)}',
                                color: scoreColor(percentage),
                              )
                            : const StatusBadge(
                                label: 'No response',
                                color: AppColors.orange,
                                icon: Icons.help_outline_rounded,
                              ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (present)
                      _SegmentBar(
                        correct: result.correctCount(id),
                        wrong: result.wrongCount(id),
                        unanswered: result.unansweredCount(id),
                      ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        _LegendDot(
                          color: AppColors.green,
                          label: 'Correct ${result.correctCount(id)}',
                        ),
                        _LegendDot(
                          color: AppColors.red,
                          label: 'Wrong ${result.wrongCount(id)}',
                        ),
                        _LegendDot(
                          color: const Color(0xFFC9D1DE),
                          label: 'Unanswered ${result.unansweredCount(id)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          SelectableText(
            'Detailed JSON: $reportPath',
            style: const TextStyle(fontSize: 10, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _exportPdf(context),
              icon: const Icon(Icons.download_rounded),
              label: const Text('Export class report as PDF'),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warningSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.orange,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Grades are calculated from the first detected placard per student and question. Conflicts and missed detections should be reviewed before treating results as final.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.ink,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultStatCard extends StatelessWidget {
  const _ResultStatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.accent = AppColors.primary,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppColors.ink,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: AppColors.muted, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CaptureGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .35)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final guide = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * .72,
      height: size.height * .48,
    );
    final cornerPaint = Paint()
      ..color = Colors.white.withValues(alpha: .85)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(RRect.fromRectAndRadius(guide, const Radius.circular(14)), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LiveScannerPage extends StatefulWidget {
  const LiveScannerPage({
    super.key,
    required this.classroom,
    required this.assessment,
    required this.onComplete,
  });

  final Classroom classroom;
  final Assessment assessment;
  final Future<void> Function(AssessmentResult result) onComplete;

  @override
  State<LiveScannerPage> createState() => _LiveScannerPageState();
}

class _LiveScannerPageState extends State<LiveScannerPage> {
  late final MobileScannerController controller;
  int questionIndex = 0;
  bool paused = false;
  bool finished = false;
  bool completing = false;
  int anomalyCount = 0;
  int unknownCount = 0;
  final Map<int, Map<String, String>> responses = {};
  final Set<String> unknownPayloads = {};
  final Set<String> conflictKeys = {};

  int get questionCount => widget.assessment.questions;
  Map<String, String> get currentResponses =>
      responses.putIfAbsent(questionIndex, () => <String, String>{});

  @override
  void initState() {
    super.initState();
    controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      formats: const [BarcodeFormat.qrCode],
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String? _matchPlacard(String payload) {
    for (final student in widget.classroom.roster) {
      for (final option in ['A', 'B', 'C', 'D']) {
        if (placardToken(widget.classroom, student, option) == payload) {
          return '${student.studentId}|$option';
        }
      }
    }
    return null;
  }

  void _onDetect(BarcodeCapture capture) {
    if (paused || finished) return;
    var changed = false;
    for (final barcode in capture.barcodes) {
      final payload = barcode.rawValue;
      if (payload == null || payload.isEmpty) continue;
      final match = _matchPlacard(payload);
      if (match == null) {
        if (unknownPayloads.add(payload)) {
          unknownCount++;
          changed = true;
        }
        continue;
      }
      final parts = match.split('|');
      final studentId = parts[0];
      final option = parts[1];
      final existing = currentResponses[studentId];
      if (existing == null) {
        currentResponses[studentId] = option;
        changed = true;
      } else if (existing != option) {
        final key = '$questionIndex|$studentId';
        if (conflictKeys.add(key)) {
          anomalyCount++;
          changed = true;
        }
      }
    }
    if (changed && mounted) setState(() {});
  }

  Future<void> _togglePause() async {
    if (paused) {
      await controller.start();
    } else {
      await controller.stop();
    }
    if (mounted) setState(() => paused = !paused);
  }

  Future<void> _completeScan() async {
    if (finished || completing) return;
    completing = true;
    await controller.stop();
    final result = AssessmentResult(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: widget.assessment.title,
      className: widget.classroom.name,
      completedAt: DateTime.now().toIso8601String(),
      questionCount: questionCount,
      marksPerQuestion: widget.assessment.marksPerQuestion,
      negativeMarks: widget.assessment.negativeMarks,
      anomalies: anomalyCount,
      roster: widget.classroom.roster
          .map(
            (student) => {
              'name': student.name,
              'rollNumber': student.rollNumber,
              'studentId': student.studentId,
            },
          )
          .toList(),
      responses: responses.map(
        (key, value) => MapEntry('$key', Map<String, String>.from(value)),
      ),
      answerKey: widget.assessment.questionItems
          .map((question) => ['A', 'B', 'C', 'D'][question.correctOption])
          .toList(),
    );
    await widget.onComplete(result);
    if (mounted) setState(() => finished = true);
  }

  Future<void> _advanceQuestion() async {
    if (questionIndex + 1 >= questionCount) {
      await _completeScan();
      return;
    }
    setState(() {
      questionIndex++;
      paused = false;
    });
    await controller.start();
  }

  Future<void> _finishNow() async {
    await _completeScan();
  }

  @override
  Widget build(BuildContext context) {
    final detected = currentResponses.length;
    if (finished) return _buildSummary();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Live classroom scanner'),
        actions: [
          IconButton(
            tooltip: 'Torch',
            onPressed: () => controller.toggleTorch(),
            icon: const Icon(Icons.flashlight_on_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  _LiveCounter(
                    label: 'DETECTED',
                    value: '$detected/${widget.classroom.roster.length}',
                    icon: Icons.groups_rounded,
                  ),
                  const SizedBox(width: 8),
                  _LiveCounter(
                    label: 'ANOMALIES',
                    value: '$anomalyCount',
                    icon: Icons.warning_amber_rounded,
                    warning: anomalyCount > 0,
                  ),
                  const SizedBox(width: 8),
                  _LiveCounter(
                    label: 'UNKNOWN',
                    value: '$unknownCount',
                    icon: Icons.qr_code_2_rounded,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.card,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(controller: controller, onDetect: _onDetect),
                    const IgnorePointer(
                      child: CustomPaint(painter: _ScannerGridPainter()),
                    ),
                    Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.78,
                        child: AspectRatio(
                          aspectRatio: 1.5,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Center(
                              child: Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  'ALIGN QR PLACARDS INSIDE THIS AREA',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (paused)
                      Container(
                        color: Colors.black54,
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.pause_circle_filled_rounded,
                                color: Colors.white,
                                size: 54,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'SCANNER PAUSED',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                border: Border(top: BorderSide(color: AppColors.border)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14101828),
                    blurRadius: 24,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.assessment.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: 'Q${questionIndex + 1} / $questionCount',
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.classroom.name} • Pan slowly across the room',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _togglePause,
                          icon: Icon(
                            paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                          ),
                          label: Text(paused ? 'Resume' : 'Pause'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: _advanceQuestion,
                          icon: Icon(
                            questionIndex + 1 == questionCount
                                ? Icons.stop_circle_outlined
                                : Icons.skip_next_rounded,
                          ),
                          label: Text(
                            questionIndex + 1 == questionCount
                                ? 'Finish scan'
                                : 'Next question',
                          ),
                        ),
                      ),
                    ],
                  ),
                  Center(
                    child: TextButton(
                      onPressed: _finishNow,
                      child: const Text(
                        'Stop scanning now',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    final totalCaptured = responses.values.fold<int>(
      0,
      (sum, map) => sum + map.length,
    );
    final uniqueStudents = <String>{};
    for (final question in responses.values) {
      uniqueStudents.addAll(question.keys);
    }
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Scan summary'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: heroDecoration(radius: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CAPTURE SESSION COMPLETE',
                  style: TextStyle(
                    color: Color(0xFFC9D8FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  widget.assessment.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _SummaryMetric(
                      value: '${uniqueStudents.length}',
                      label: 'Students seen',
                    ),
                    const SizedBox(width: 22),
                    _SummaryMetric(value: '$totalCaptured', label: 'Responses'),
                    const SizedBox(width: 22),
                    _SummaryMetric(value: '$anomalyCount', label: 'Anomalies'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'QUESTION CAPTURE',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 9),
          ...List.generate(questionCount, (index) {
            final data = responses[index] ?? {};
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: const Color(0xFFEAF0FF),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'Question ${index + 1}',
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    '${data.length}/${widget.classroom.roster.length} captured',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          const _ScanInfoCard(
            icon: Icons.check_circle_outline_rounded,
            message:
                'Results have been graded and saved on this device. Open the Results tab to view class performance and each student’s score.',
            success: true,
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: const Text('Back to dashboard'),
          ),
        ],
      ),
    );
  }
}

class _LiveCounter extends StatelessWidget {
  const _LiveCounter({
    required this.label,
    required this.value,
    required this.icon,
    this.warning = false,
  });
  final String label;
  final String value;
  final IconData icon;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final accent = warning ? AppColors.orange : AppColors.primary;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(
          color: warning ? AppColors.warningSoft : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: warning
                ? AppColors.orange.withValues(alpha: 0.4)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 23,
          fontWeight: FontWeight.w900,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: Color(0xFFDCE6FF), fontSize: 10),
      ),
    ],
  );
}

class _ScannerGridPainter extends CustomPainter {
  const _ScannerGridPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.20)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (var i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key, required this.results});
  final List<AssessmentResult> results;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      children: [
        const PageHeader(
          eyebrow: 'PERFORMANCE',
          title: 'Assessment results',
          subtitle: 'Review class performance and individual student scores.',
        ),
        const SizedBox(height: 20),
        if (results.isEmpty)
          const EmptyState(
            icon: Icons.analytics_outlined,
            title: 'No results yet',
            message:
                'Complete a classroom scan to generate grades and analytics.',
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: _ResultOverviewCard(
                  label: 'Completed scans',
                  value: '${results.length}',
                  icon: Icons.assignment_turned_in_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultOverviewCard(
                  label: 'Average class score',
                  value:
                      '${(results.fold<double>(0, (sum, item) => sum + item.averagePercentage) / results.length).round()}%',
                  icon: Icons.insights_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'RESULT HISTORY',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          ...results.map(
            (result) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.white,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 7,
                ),
                leading: Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF0FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.bar_chart_rounded,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(
                  result.title,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  '${result.className} • ${result.completedAt.substring(0, 10)} • ${result.capturedStudents}/${result.roster.length} present',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 10),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${result.averagePercentage.round()}%',
                      style: TextStyle(
                        color: scoreColor(result.averagePercentage),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const Text(
                      'class avg.',
                      style: TextStyle(color: AppColors.muted, fontSize: 9),
                    ),
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ResultDetailPage(result: result),
                  ),
                ),
              ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ResultOverviewCard extends StatelessWidget {
  const _ResultOverviewCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
      boxShadow: AppShadows.soft,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 34,
          width: 34,
          decoration: BoxDecoration(
            color: AppColors.softPrimary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(height: 14),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    ),
  );
}

class ResultDetailPage extends StatelessWidget {
  const ResultDetailPage({super.key, required this.result});
  final AssessmentResult result;


  Future<void> _saveResultsPdf(BuildContext context) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pdfContext) => [
          pw.Text(
            'Classroom Vision — Assessment Results',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Assessment: ${result.title}'),
          pw.Text('Class: ${result.className}'),
          pw.Text('Completed: ${result.completedAt}'),
          pw.SizedBox(height: 14),
          pw.Table.fromTextArray(
            headers: ['Metric', 'Result'],
            data: [
              ['Class average', '${result.averagePercentage.toStringAsFixed(1)}%'],
              ['Students with responses', '${result.capturedStudents}/${result.roster.length}'],
              ['Responses captured', '${result.totalResponses}'],
              ['Review flags', '${result.anomalies}'],
              ['Maximum marks', result.maximumScore.toStringAsFixed(1)],
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Student-wise performance',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Table.fromTextArray(
            headers: ['Student', 'Status', 'Correct', 'Wrong', 'Unanswered', 'Score'],
            data: result.roster.map((student) {
              final id = student['studentId']!;
              final seen = result.isPresent(id);
              return [
                '${student['name']} (${student['rollNumber']})',
                seen ? 'Response detected' : 'No response detected',
                '${result.correctCount(id)}',
                '${result.wrongCount(id)}',
                '${result.unansweredCount(id)}',
                '${result.score(id).toStringAsFixed(1)}/${result.maximumScore.toStringAsFixed(1)}',
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Question-wise responses',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Table.fromTextArray(
            headers: ['Question', 'Answer key', 'Responses detected'],
            data: List.generate(result.questionCount, (index) {
              final answers = result.responses['$index'] ?? {};
              return [
                'Q${index + 1}',
                result.answerKey[index],
                '${answers.length}',
              ];
            }),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'A student with no detected response is not automatically confirmed absent. Review scan flags and conflicting detections before finalizing grades.',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
    await Printing.layoutPdf(
      name: 'Classroom_Vision_${result.title.replaceAll(RegExp(r"[^A-Za-z0-9_-]"), "_")}.pdf',
      onLayout: (_) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final present = result.roster
        .where((s) => result.isPresent(s['studentId']!))
        .length;
    final absent = result.roster.length - present;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Class performance'),
        actions: [
          IconButton(
            tooltip: 'Save results as PDF',
            onPressed: () => _saveResultsPdf(context),
            icon: const Icon(Icons.picture_as_pdf_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: heroDecoration(radius: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.className.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFC9D8FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  result.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _SummaryMetric(
                      value: '${result.averagePercentage.round()}%',
                      label: 'Class average',
                    ),
                    const SizedBox(width: 24),
                    _SummaryMetric(value: '$present', label: 'Present'),
                    const SizedBox(width: 24),
                    _SummaryMetric(value: '$absent', label: 'Absent'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _ResultOverviewCard(
                  label: 'Responses captured',
                  value: '${result.totalResponses}',
                  icon: Icons.qr_code_2_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultOverviewCard(
                  label: 'Scan anomalies',
                  value: '${result.anomalies}',
                  icon: Icons.warning_amber_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _QuestionAccuracyCard(result: result),
          const SizedBox(height: 22),
          const Text(
            'STUDENT PERFORMANCE',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          ...result.roster.map((student) {
            final id = student['studentId']!;
            final isPresent = result.isPresent(id);
            final score = result.score(id);
            final percent = result.maximumScore == 0
                ? 0
                : (score / result.maximumScore * 100).clamp(0, 100).round();
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student['name']!,
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              student['rollNumber']!,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        isPresent
                            ? '${score.toStringAsFixed(1)} / ${result.maximumScore}'
                            : 'Absent',
                        style: TextStyle(
                          color: isPresent
                              ? AppColors.primary
                              : AppColors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (isPresent) ...[
                    _SegmentBar(
                      correct: result.correctCount(id),
                      wrong: result.wrongCount(id),
                      unanswered: result.unansweredCount(id),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _TinyStat(
                          label: 'Correct',
                          value: '${result.correctCount(id)}',
                        ),
                        _TinyStat(
                          label: 'Wrong',
                          value: '${result.wrongCount(id)}',
                        ),
                        _TinyStat(
                          label: 'Unanswered',
                          value: '${result.unansweredCount(id)}',
                        ),
                        _TinyStat(label: 'Score', value: '$percent%'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: List.generate(result.questionCount, (i) {
                        final answer = result.responses['$i']?[id];
                        final correct = result.answerKey[i];
                        final color = answer == null
                            ? AppColors.muted
                            : answer == correct
                            ? AppColors.green
                            : AppColors.red;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            'Q${i + 1}: ${answer ?? '—'}',
                            style: TextStyle(
                              color: color,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        );
                      }),
                    ),
                  ] else
                    const Text(
                      'No placard responses were captured for this student.',
                      style: TextStyle(color: AppColors.muted, fontSize: 10),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _saveResultsPdf(context),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('Save results as PDF'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Scoring: correct answers earn the configured marks; incorrect answers receive the configured negative mark; unanswered questions score zero.',
            style: TextStyle(color: AppColors.muted, fontSize: 10, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _TinyStat extends StatelessWidget {
  const _TinyStat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Text(
    '$label: $value',
    style: const TextStyle(
      color: AppColors.muted,
      fontSize: 9,
      fontWeight: FontWeight.w700,
    ),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      children: [
        const PageHeader(
          eyebrow: 'ACCOUNT',
          title: 'Your profile',
          subtitle: 'Manage your teacher workspace.',
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            children: [
              Container(
                height: 76,
                width: 76,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF5C84EE), AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Teacher account',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Profile details and authentication will be connected later.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const _ProfileOption(
          icon: Icons.person_outline_rounded,
          title: 'Personal information',
        ),
        const _ProfileOption(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications',
        ),
        const _ProfileOption(
          icon: Icons.shield_outlined,
          title: 'Privacy and security',
        ),
        const _ProfileOption(
          icon: Icons.help_outline_rounded,
          title: 'Help and support',
        ),
        const SizedBox(height: 14),
        const Text(
          'CLASSROOM VISION  •  MVP BUILD',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: AppColors.softPrimary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = Colors.white,
    this.radius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(borderRadius: shape, boxShadow: AppShadows.soft),
      child: Material(
        color: color,
        borderRadius: shape,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: shape,
              border: Border.all(color: AppColors.border),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.child,
    this.title,
    this.done = false,
  });

  final int step;
  final String? title;
  final bool done;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final accent = done ? AppColors.green : AppColors.primary;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 28,
            width: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: done
                ? Icon(Icons.check_rounded, size: 16, color: accent)
                : Text(
                    '$step',
                    style: TextStyle(
                      color: accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      title!,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.color = AppColors.ink,
    this.tint = AppColors.canvas,
  });

  final String label;
  final String value;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 8,
          width: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 11.5),
        ),
      ],
    );
  }
}

class _SegmentBar extends StatelessWidget {
  const _SegmentBar({
    required this.correct,
    required this.wrong,
    required this.unanswered,
  });

  final int correct;
  final int wrong;
  final int unanswered;

  @override
  Widget build(BuildContext context) {
    final segments = <MapEntry<int, Color>>[
      if (correct > 0) MapEntry(correct, AppColors.green),
      if (wrong > 0) MapEntry(wrong, AppColors.red),
      if (unanswered > 0) MapEntry(unanswered, const Color(0xFFC9D1DE)),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 8,
        child: segments.isEmpty
            ? Container(color: AppColors.border)
            : Row(
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: segments[i].key,
                      child: Container(color: segments[i].value),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.percent, this.size = 88});

  final double percent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = (percent / 100).clamp(0.0, 1.0).toDouble();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(value: value, color: scoreColor(percent)),
          ),
          Text(
            '${percent.round()}%',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: size * 0.24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final track = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 6.2831853, false, track);
    if (value > 0) {
      canvas.drawArc(rect, -1.5707963, 6.2831853 * value, false, arc);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class _QuestionAccuracyCard extends StatelessWidget {
  const _QuestionAccuracyCard({required this.result});

  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final presentIds = result.roster
        .map((s) => s['studentId']!)
        .where((id) => result.isPresent(id))
        .toList();
    final rates = List<double>.generate(result.questionCount, (i) {
      if (presentIds.isEmpty) return 0.0;
      final correctAnswer = result.answerKey[i];
      final correct = presentIds
          .where((id) => result.responses['$i']?[id] == correctAnswer)
          .length;
      return correct / presentIds.length;
    });
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Question-wise accuracy',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Share of detected students who answered each question correctly',
            style: TextStyle(color: AppColors.muted, fontSize: 11.5),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: rates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final rate = rates[i];
                return SizedBox(
                  width: 30,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${(rate * 100).round()}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 12 + 70 * rate,
                        decoration: BoxDecoration(
                          color: scoreColor(rate * 100),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Q${i + 1}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 28,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 18),
              ),
              const Spacer(),
              Container(
                height: 6,
                width: 6,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 28,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class QuickActionCard extends StatelessWidget {
  const QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(icon, color: color, size: 22),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.north_east_rounded,
                      color: color.withValues(alpha: 0.7),
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ClassTile extends StatelessWidget {
  const ClassTile({super.key, required this.classroom, this.onTap});

  final Classroom classroom;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        classroom.color.withValues(alpha: 0.16),
                        classroom.color.withValues(alpha: 0.07),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(Icons.school_rounded, color: classroom.color),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        classroom.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${classroom.subject}  •  ${classroom.room}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softPrimary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${classroom.students} students',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AssessmentTile extends StatelessWidget {
  const AssessmentTile({
    super.key,
    required this.assessment,
    this.onTap,
    this.onEdit,
  });

  final Assessment assessment;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final isGraded = assessment.average != null;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: AppColors.softPrimary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.assignment_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assessment.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${assessment.className}  •  ${assessment.questions} questions',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        assessment.dateLabel,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (onEdit != null)
                  IconButton(
                    tooltip: 'Edit assessment',
                    visualDensity: VisualDensity.compact,
                    onPressed: onEdit,
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ),
                if (isGraded)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scoreColor(
                        assessment.average!,
                      ).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${assessment.average}%',
                      style: TextStyle(
                        color: scoreColor(assessment.average!),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                else
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.muted,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: const BoxDecoration(
              color: AppColors.softPrimary,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class ClassDetailsPage extends StatefulWidget {
  const ClassDetailsPage({
    super.key,
    required this.classroom,
    required this.onChanged,
  });
  final Classroom classroom;
  final VoidCallback onChanged;

  @override
  State<ClassDetailsPage> createState() => _ClassDetailsPageState();
}

class _ClassDetailsPageState extends State<ClassDetailsPage> {
  final searchController = TextEditingController();
  String query = '';
  Classroom get classroom => widget.classroom;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void refreshRoster() {
    setState(() {});
    widget.onChanged();
  }

  String? validateStudent(
    String name,
    String roll,
    String id, {
    Student? editing,
  }) {
    if (name.trim().isEmpty || roll.trim().isEmpty || id.trim().isEmpty) {
      return 'Please complete all three fields.';
    }
    if (classroom.roster.length >= 50 && editing == null) {
      return 'This class has reached its 50-student limit.';
    }
    final duplicate = classroom.roster.any(
      (s) =>
          !identical(s, editing) &&
          (s.rollNumber.toLowerCase() == roll.toLowerCase() ||
              s.studentId.toLowerCase() == id.toLowerCase()),
    );
    return duplicate ? 'Roll number or student ID already exists.' : null;
  }

  void showStudentForm({Student? student}) {
    showDialog<void>(
      context: context,
      builder: (_) => StudentFormDialog(
        student: student,
        onSave: (name, roll, id) {
          final error = validateStudent(name, roll, id, editing: student);
          if (error != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error)));
            return false;
          }
          if (student == null) {
            classroom.roster.add(
              Student(name: name, rollNumber: roll, studentId: id),
            );
          } else {
            student
              ..name = name
              ..rollNumber = roll
              ..studentId = id;
          }
          refreshRoster();
          return true;
        },
      ),
    );
  }

  void removeStudent(Student student) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove student?'),
        content: Text('Remove ${student.name} from this class?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () {
              classroom.roster.remove(student);
              Navigator.pop(dialogContext);
              refreshRoster();
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void importCsv() {
    showDialog<void>(
      context: context,
      builder: (_) => CsvImportDialog(
        onImport: (rows) {
          var added = 0;
          var skipped = 0;
          for (final row in rows) {
            final name = row[0].trim();
            final roll = row[1].trim();
            final id = row[2].trim();
            final error = validateStudent(name, roll, id);
            if (error != null) {
              skipped++;
              continue;
            }
            classroom.roster.add(
              Student(name: name, rollNumber: roll, studentId: id),
            );
            added++;
          }
          refreshRoster();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$added imported • $skipped skipped')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final students = classroom.roster.where((s) {
      final q = query.toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.rollNumber.toLowerCase().contains(q) ||
          s.studentId.toLowerCase().contains(q);
    }).toList();
    final fill = (classroom.students / 50).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Class details')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showStudentForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add student'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: heroDecoration(radius: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CLASS ROSTER',
                  style: TextStyle(
                    color: Color(0xFFC9D8FF),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  classroom.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${classroom.subject} • ${classroom.room}',
                  style: const TextStyle(color: Color(0xFFDCE6FF)),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _RosterNumber(
                      value: '${classroom.students}',
                      label: 'Students',
                    ),
                    const SizedBox(width: 28),
                    const _RosterNumber(value: '50', label: 'Maximum'),
                    const Spacer(),
                    Text(
                      '${50 - classroom.students} spaces left',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: fill,
                    minHeight: 5,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: classroom.roster.isEmpty
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PlacardGeneratorPage(classroom: classroom),
                      ),
                    ),
              icon: const Icon(Icons.qr_code_2_rounded),
              label: const Text('Generate student QR placards'),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: (v) => setState(() => query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search students',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Import CSV',
                onPressed: importCsv,
                style: IconButton.styleFrom(
                  minimumSize: const Size(52, 52),
                  backgroundColor: AppColors.softPrimary,
                  foregroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.upload_file_rounded),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'STUDENT ROSTER',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
              StatusBadge(
                label: '${students.length} shown',
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (students.isEmpty)
            EmptyState(
              icon: Icons.groups_outlined,
              title: query.isEmpty ? 'No students yet' : 'No matching students',
              message: query.isEmpty
                  ? 'Add a student or import a CSV roster.'
                  : 'Try another search term.',
            )
          else
            ...students.map(
              (student) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Material(
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                    leading: CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.softPrimary,
                      child: Text(
                        student.name.isEmpty
                            ? '?'
                            : student.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(
                      student.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      '${student.rollNumber} • ${student.studentId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11.5,
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) => v == 'edit'
                          ? showStudentForm(student: student)
                          : removeStudent(student),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Remove')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'CSV columns: Name, Roll Number, Student ID',
            style: TextStyle(color: AppColors.muted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

String placardToken(Classroom classroom, Student student, String option) {
  final source = 'CV1|${classroom.name}|${student.studentId}|$option';
  final digest = sha256.convert(utf8.encode(source)).toString();
  return 'CV1|$option|$digest';
}

class PlacardGeneratorPage extends StatelessWidget {
  const PlacardGeneratorPage({super.key, required this.classroom});
  final Classroom classroom;

  Future<void> _exportPdf(BuildContext context) async {
    final document = pw.Document();
    for (final student in classroom.roster) {
      final options = ['A', 'B', 'C', 'D'];
      pw.Widget card(String option) => pw.Container(
        height: 350,
        padding: const pw.EdgeInsets.all(18),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey600, width: 1.5),
          borderRadius: pw.BorderRadius.circular(12),
        ),
        child: pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Text(
              classroom.name,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text(student.name, style: const pw.TextStyle(fontSize: 12)),
            pw.Text(
              'Roll: ${student.rollNumber}',
              style: const pw.TextStyle(fontSize: 10),
            ),
            pw.SizedBox(height: 12),
            pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data: placardToken(classroom, student, option),
              width: 145,
              height: 145,
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              option,
              style: pw.TextStyle(fontSize: 52, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Hold this card clearly above your head',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      );
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(22),
          build: (_) => pw.Column(
            children: [
              pw.Expanded(
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    pw.Expanded(child: card(options[0])),
                    pw.SizedBox(width: 12),
                    pw.Expanded(child: card(options[1])),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Expanded(
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    pw.Expanded(child: card(options[2])),
                    pw.SizedBox(width: 12),
                    pw.Expanded(child: card(options[3])),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    await Printing.layoutPdf(
      onLayout: (_) async => document.save(),
      name:
          'ClassroomVision_${classroom.name.replaceAll(' ', '_')}_placards.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final placardCount = classroom.roster.length * 4;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('QR placard generator')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PRINT-READY STUDENT CARDS',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  classroom.name,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${classroom.roster.length} students • $placardCount unique placards',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _exportPdf(context),
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text('Export all placards as PDF'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'PREVIEW',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          ...classroom.roster.map(
            (student) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${student.rollNumber} • ${student.studentId}',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: ['A', 'B', 'C', 'D']
                        .map(
                          (option) => Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              padding: const EdgeInsets.symmetric(
                                vertical: 9,
                                horizontal: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  QrImageView(
                                    data: placardToken(
                                      classroom,
                                      student,
                                      option,
                                    ),
                                    size: 62,
                                    padding: EdgeInsets.zero,
                                  ),
                                  Text(
                                    option,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const Text(
            'Each QR contains a versioned, hashed token rather than the student ID itself. '
            'The app can match it against this class roster; server-side signing and persistent '
            'token storage will be added with backend integration.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _RosterNumber extends StatelessWidget {
  const _RosterNumber({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: Color(0xFFDCE6FF), fontSize: 10),
      ),
    ],
  );
}

class StudentFormDialog extends StatefulWidget {
  const StudentFormDialog({super.key, required this.onSave, this.student});
  final Student? student;
  final bool Function(String name, String roll, String id) onSave;

  @override
  State<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<StudentFormDialog> {
  late final name = TextEditingController(text: widget.student?.name ?? '');
  late final roll = TextEditingController(
    text: widget.student?.rollNumber ?? '',
  );
  late final id = TextEditingController(text: widget.student?.studentId ?? '');

  @override
  void dispose() {
    name.dispose();
    roll.dispose();
    id.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.student == null ? 'Add student' : 'Edit student'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: roll,
            decoration: const InputDecoration(labelText: 'Roll number'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: id,
            decoration: const InputDecoration(labelText: 'Unique student ID'),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (widget.onSave(
            name.text.trim(),
            roll.text.trim(),
            id.text.trim(),
          )) {
            Navigator.pop(context);
          }
        },
        child: const Text('Save student'),
      ),
    ],
  );
}

class CsvImportDialog extends StatefulWidget {
  const CsvImportDialog({super.key, required this.onImport});
  final ValueChanged<List<List<String>>> onImport;

  @override
  State<CsvImportDialog> createState() => _CsvImportDialogState();
}

class _CsvImportDialogState extends State<CsvImportDialog> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Import students'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paste one student per line: Name, Roll Number, Student ID',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            minLines: 5,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText:
                  'Aarav Sharma,CS001,CV-CS-001\\nAnanya Reddy,CS002,CV-CS-002',
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final rows = <List<String>>[];
          for (final line in controller.text.split(RegExp(r'\r?\n'))) {
            final parts = line.trim().split(',');
            if (parts.length >= 3 && parts[0].trim().toLowerCase() != 'name') {
              rows.add(parts.take(3).toList());
            }
          }
          widget.onImport(rows);
          Navigator.pop(context);
        },
        child: const Text('Import'),
      ),
    ],
  );
}

class CreateClassDialog extends StatefulWidget {
  const CreateClassDialog({super.key, required this.onCreate});

  final void Function(String name, String subject, String room) onCreate;

  @override
  State<CreateClassDialog> createState() => _CreateClassDialogState();
}

class _CreateClassDialogState extends State<CreateClassDialog> {
  final nameController = TextEditingController();
  final subjectController = TextEditingController();
  final roomController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    subjectController.dispose();
    roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create a class'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Class name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: roomController,
              decoration: const InputDecoration(labelText: 'Room (optional)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = nameController.text.trim();
            final subject = subjectController.text.trim();
            final room = roomController.text.trim();
            if (name.isEmpty || subject.isEmpty) return;
            widget.onCreate(name, subject, room.isEmpty ? 'Not set' : room);
            Navigator.pop(context);
          },
          child: const Text('Create class'),
        ),
      ],
    );
  }
}

class CreateAssessmentDialog extends StatefulWidget {
  const CreateAssessmentDialog({
    super.key,
    required this.classNames,
    required this.onCreate,
  });

  final List<String> classNames;
  final void Function(String title, String className, int questions) onCreate;

  @override
  State<CreateAssessmentDialog> createState() => _CreateAssessmentDialogState();
}

class _CreateAssessmentDialogState extends State<CreateAssessmentDialog> {
  final titleController = TextEditingController();
  String? selectedClass;
  int questionCount = 10;

  @override
  void initState() {
    super.initState();
    if (widget.classNames.isNotEmpty) {
      selectedClass = widget.classNames.first;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New assessment'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Assessment name',
                hintText: 'e.g. Operating Systems Quiz',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: selectedClass,
              decoration: const InputDecoration(labelText: 'Select class'),
              items: widget.classNames
                  .map(
                    (name) => DropdownMenuItem(
                      value: name,
                      child: Text(name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => selectedClass = value),
            ),
            const SizedBox(height: 15),
            Text(
              'Number of questions: $questionCount',
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            Slider(
              value: questionCount.toDouble(),
              min: 1,
              max: 50,
              divisions: 49,
              label: '$questionCount',
              onChanged: (value) {
                setState(() => questionCount = value.round());
              },
            ),
            const Text(
              'The answer key and placard scanning workflow will be configured in the next assessment module.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final title = titleController.text.trim();
            if (title.isEmpty || selectedClass == null) return;
            widget.onCreate(title, selectedClass!, questionCount);
            Navigator.pop(context);
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}