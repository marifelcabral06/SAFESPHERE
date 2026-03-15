import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ReportStatus { pending, inProgress, resolved }

class Report {
  String id, title, description, location, submittedBy, category;
  ReportStatus status;
  DateTime createdAt;
  String? imagePath;

  Report({
    required this.id, required this.title, required this.description,
    required this.location, required this.submittedBy, required this.category,
    required this.createdAt, this.status = ReportStatus.pending, this.imagePath,
  });

  String get statusLabel {
    switch (status) {
      case ReportStatus.pending:   return 'Pending';
      case ReportStatus.inProgress:return 'In Progress';
      case ReportStatus.resolved:  return 'Resolved';
    }
  }

  Color get statusColor {
    switch (status) {
      case ReportStatus.pending:   return AppTheme.warning;
      case ReportStatus.inProgress:return AppTheme.info;
      case ReportStatus.resolved:  return AppTheme.success;
    }
  }

  IconData get categoryIcon {
    switch (category) {
      case 'Streetlight': return Icons.light_outlined;
      case 'Pothole':     return Icons.warning_amber_outlined;
      case 'Garbage':     return Icons.delete_outline;
      case 'Sidewalk':    return Icons.directions_walk_outlined;
      case 'Flooding':    return Icons.water_outlined;
      case 'Noise':       return Icons.volume_up_outlined;
      default:            return Icons.report_problem_outlined;
    }
  }

  Color get categoryColor {
    switch (category) {
      case 'Streetlight': return const Color(0xFFFFAB00);
      case 'Pothole':     return const Color(0xFF8D6E63);
      case 'Garbage':     return const Color(0xFF00E5A0);
      case 'Sidewalk':    return const Color(0xFF0A84FF);
      case 'Flooding':    return const Color(0xFF00D4FF);
      case 'Noise':       return const Color(0xFFFF6B35);
      default:            return const Color(0xFF7BA7CC);
    }
  }

  String get assetImage {
    switch (category) {
      case 'Streetlight': return 'assets/images/broken_streetlight.png';
      case 'Pothole':     return 'assets/images/pothole.png';
      case 'Garbage':     return 'assets/images/garbage.png';
      case 'Sidewalk':    return 'assets/images/sidewalk.png';
      case 'Flooding':    return 'assets/images/flooding.png';
      default:            return 'assets/images/community.png';
    }
  }

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'].toString(),
      title: json['title'] ?? 'Untitled Report',
      description: json['body'] ?? '',
      location: 'Barangay ${json['userId'] ?? 1}, Angeles City',
      status: ReportStatus.pending,
      createdAt: DateTime.now(),
      submittedBy: 'resident_${json['userId'] ?? 1}',
      category: _categoryFromId(json['id'] ?? 1),
    );
  }

  static String _categoryFromId(int id) {
    const cats = ['Streetlight','Pothole','Garbage','Sidewalk','Flooding','Noise','General'];
    return cats[id % cats.length];
  }
}