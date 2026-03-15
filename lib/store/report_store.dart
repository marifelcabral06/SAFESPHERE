import 'package:flutter/material.dart';
import '../models/report.dart';

class ReportStore extends ChangeNotifier {
  static final ReportStore _instance = ReportStore._internal();
  factory ReportStore() => _instance;
  ReportStore._internal();

  final List<Report> _reports = [
    Report(
      id: '1',
      title: 'Broken Streetlight on Purok 3',
      description: 'The streetlight near the basketball court has been broken for 2 weeks. Residents cannot walk safely at night.',
      location: 'Purok 3, Near Basketball Court',
      status: ReportStatus.inProgress,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      submittedBy: 'resident',
      category: 'Streetlight',
    ),
    Report(
      id: '2',
      title: 'Deep Pothole on Main Road',
      description: 'Large pothole causing danger to vehicles and pedestrians. Already caused 2 motorcycle accidents.',
      location: 'Main Road, Brgy. San Jose',
      status: ReportStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      submittedBy: 'resident',
      category: 'Pothole',
    ),
    Report(
      id: '3',
      title: 'Overflowing Garbage Bin',
      description: 'The garbage bin near the market has been overflowing for days, causing foul smell and health hazard.',
      location: 'Public Market Entrance',
      status: ReportStatus.resolved,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      submittedBy: 'resident',
      category: 'Garbage',
    ),
    Report(
      id: '4',
      title: 'Broken Sidewalk Tiles',
      description: 'Multiple broken tiles on the sidewalk, dangerous for elderly and children walking to school.',
      location: 'Rizal St., near Elementary School',
      status: ReportStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      submittedBy: 'resident',
      category: 'Sidewalk',
    ),
    Report(
      id: '5',
      title: 'Street Flooding After Rain',
      description: 'The drainage on Mabini St. is clogged, causing severe flooding after every rain.',
      location: 'Mabini St., Brgy. Center',
      status: ReportStatus.inProgress,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      submittedBy: 'resident',
      category: 'Flooding',
    ),
  ];

  List<Report> get reports => List.unmodifiable(_reports);

  int get pendingCount => _reports.where((r) => r.status == ReportStatus.pending).length;
  int get inProgressCount => _reports.where((r) => r.status == ReportStatus.inProgress).length;
  int get resolvedCount => _reports.where((r) => r.status == ReportStatus.resolved).length;

  void addReport(Report report) {
    _reports.add(report);
    notifyListeners();
  }

  void updateReport(Report updated) {
    final idx = _reports.indexWhere((r) => r.id == updated.id);
    if (idx != -1) { _reports[idx] = updated; notifyListeners(); }
  }

  void updateStatus(String id, ReportStatus status) {
    final idx = _reports.indexWhere((r) => r.id == id);
    if (idx != -1) { _reports[idx].status = status; notifyListeners(); }
  }

  void deleteReport(String id) {
    _reports.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}