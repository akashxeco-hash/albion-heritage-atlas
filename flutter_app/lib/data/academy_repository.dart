import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AcademyCourse {
  final String id;
  final String deptId;
  final String deptName;
  final String title;
  final String level;
  final String image;
  final String period;
  final String intro;
  final String history;
  final String explanation;
  final String personalities;
  final String significance;
  final String example;
  final List<String> books;
  final List<String> recipe;
  final String docTitle;
  final String docUrl;
  final String quizQuestion;
  final List<String> quizOptions;
  final int quizAnswer;
  final String quizExplanation;
  final String refLabel;
  final String refUrl;

  const AcademyCourse({
    required this.id,
    required this.deptId,
    required this.deptName,
    required this.title,
    required this.level,
    required this.image,
    required this.period,
    required this.intro,
    required this.history,
    required this.explanation,
    required this.personalities,
    required this.significance,
    required this.example,
    required this.books,
    required this.recipe,
    required this.docTitle,
    required this.docUrl,
    required this.quizQuestion,
    required this.quizOptions,
    required this.quizAnswer,
    required this.quizExplanation,
    required this.refLabel,
    required this.refUrl,
  });

  factory AcademyCourse.fromJson(
      Map<String, dynamic> j, String deptId, String deptName) {
    final doc = (j['documentary'] as Map<String, dynamic>?) ?? {};
    final q = (j['quiz'] as Map<String, dynamic>?) ?? {};
    final ref = (j['furtherReading'] as Map<String, dynamic>?) ?? {};
    return AcademyCourse(
      id: j['id'] as String? ?? '',
      deptId: deptId,
      deptName: deptName,
      title: j['title'] as String? ?? '',
      level: j['level'] as String? ?? 'Beginner',
      image: j['image'] as String? ?? 'assets/images/hero_cathedral.jpg',
      period: j['period'] as String? ?? '',
      intro: j['intro'] as String? ?? '',
      history: j['history'] as String? ?? '',
      explanation: j['explanation'] as String? ?? '',
      personalities: j['personalities'] as String? ?? '',
      significance: j['significance'] as String? ?? '',
      example: j['example'] as String? ?? '',
      books: ((j['books'] as List?) ?? []).cast<String>(),
      recipe: ((j['recipe'] as List?) ?? []).cast<String>(),
      docTitle: doc['title'] as String? ?? '',
      docUrl: doc['url'] as String? ?? '',
      quizQuestion: q['question'] as String? ?? '',
      quizOptions: ((q['options'] as List?) ?? []).cast<String>(),
      quizAnswer: (q['answer'] as num?)?.toInt() ?? 0,
      quizExplanation: q['explanation'] as String? ?? '',
      refLabel: ref['label'] as String? ?? '',
      refUrl: ref['url'] as String? ?? '',
    );
  }
}

class AcademyDepartment {
  final String id;
  final String code;
  final String name;
  final String subtitle;
  final String heroImage;
  final String description;
  final List<AcademyCourse> courses;

  const AcademyDepartment({
    required this.id,
    required this.code,
    required this.name,
    required this.subtitle,
    required this.heroImage,
    required this.description,
    required this.courses,
  });

  factory AcademyDepartment.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String? ?? '';
    final name = j['name'] as String? ?? '';
    final courses = ((j['courses'] as List?) ?? [])
        .map((e) => AcademyCourse.fromJson(e as Map<String, dynamic>, id, name))
        .toList();
    return AcademyDepartment(
      id: id,
      code: j['code'] as String? ?? '',
      name: name,
      subtitle: j['subtitle'] as String? ?? '',
      heroImage:
          j['heroImage'] as String? ?? 'assets/images/hero_cathedral.jpg',
      description: j['description'] as String? ?? '',
      courses: courses,
    );
  }
}

class AcademyData {
  final List<AcademyDepartment> departments;
  final List<Map<String, dynamic>> documentaries;
  final List<Map<String, dynamic>> academicLibrary;
  final String disclaimer;

  const AcademyData({
    required this.departments,
    required this.documentaries,
    required this.academicLibrary,
    required this.disclaimer,
  });

  List<AcademyCourse> get allCourses =>
      departments.expand((d) => d.courses).toList();

  int countByLevel(String level) =>
      allCourses.where((c) => c.level == level).length;
}

class AcademyRepository {
  static const _completedKey = 'academy_completed_v4';
  static const _quizPassKey = 'academy_quiz_passed_v4';

  Future<AcademyData> load() async {
    final raw =
        await rootBundle.loadString('assets/data/academy_curriculum.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final depts = ((map['departments'] as List?) ?? [])
        .map((e) => AcademyDepartment.fromJson(e as Map<String, dynamic>))
        .toList();
    final docs =
        ((map['documentaries'] as List?) ?? []).cast<Map<String, dynamic>>();
    final lib =
        ((map['academicLibrary'] as List?) ?? []).cast<Map<String, dynamic>>();
    final disclaimer =
        ((map['meta'] as Map<String, dynamic>?)?['disclaimer'] as String?) ??
            '';
    return AcademyData(
      departments: depts,
      documentaries: docs,
      academicLibrary: lib,
      disclaimer: disclaimer,
    );
  }

  Future<Set<String>> loadCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_completedKey) ?? const []).toSet();
  }

  Future<void> saveCompleted(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_completedKey, ids.toList());
  }

  Future<Set<String>> loadQuizPassed() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_quizPassKey) ?? const []).toSet();
  }

  Future<void> saveQuizPassed(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_quizPassKey, ids.toList());
  }
}
