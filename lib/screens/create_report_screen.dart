// File: lib/screens/create_report_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/report.dart';
import '../store/report_store.dart';

class CreateReportScreen extends StatefulWidget {
  final Report? existing;
  const CreateReportScreen({super.key, this.existing});
  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _locCtrl   = TextEditingController();
  final _store     = ReportStore();
  String _category = 'General';
  bool _hasImage = false, _isLoading = false;
  bool get _isEdit => widget.existing != null;

  static const _cats = [
    {'label': 'General',    'icon': Icons.report_problem_outlined, 'color': 0xFF7BA7CC},
    {'label': 'Streetlight','icon': Icons.light_mode_outlined,     'color': 0xFFFFAB00},
    {'label': 'Pothole',    'icon': Icons.warning_amber_rounded,   'color': 0xFF8D6E63},
    {'label': 'Garbage',    'icon': Icons.delete_outline_rounded,  'color': 0xFF00E5A0},
    {'label': 'Sidewalk',   'icon': Icons.directions_walk_rounded, 'color': 0xFF0A84FF},
    {'label': 'Flooding',   'icon': Icons.water_drop_outlined,     'color': 0xFF00D4FF},
    {'label': 'Noise',      'icon': Icons.volume_up_outlined,      'color': 0xFFFF6B35},
  ];

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _titleCtrl.text = widget.existing!.title;
      _descCtrl.text  = widget.existing!.description;
      _locCtrl.text   = widget.existing!.location;
      _category       = widget.existing!.category;
      _hasImage       = widget.existing!.imagePath != null;
    }
  }

  @override
  void dispose() { _titleCtrl.dispose(); _descCtrl.dispose(); _locCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty || _descCtrl.text.trim().isEmpty || _locCtrl.text.trim().isEmpty) {
      _snack('Please fill in all required fields.', isError: true); return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (_isEdit) {
      widget.existing!
        ..title       = _titleCtrl.text.trim()
        ..description = _descCtrl.text.trim()
        ..location    = _locCtrl.text.trim()
        ..category    = _category
        ..imagePath   = _hasImage ? 'mock' : null;
      _store.updateReport(widget.existing!);
    } else {
      _store.addReport(Report(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(), description: _descCtrl.text.trim(),
        location: _locCtrl.text.trim(), category: _category,
        createdAt: DateTime.now(), submittedBy: 'resident',
        imagePath: _hasImage ? 'mock' : null,
      ));
    }
    setState(() => _isLoading = false);
    if (mounted) {
      _snack(_isEdit ? 'Report updated successfully!' : 'Report submitted successfully!');
      Navigator.pop(context);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.montserrat(fontSize: 13)),
      backgroundColor: isError ? const Color(0xFFFF3B5C) : const Color(0xFF00E5A0),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030912),
      appBar: AppBar(
        backgroundColor: const Color(0xFF060F1A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEdit ? 'Edit Report' : 'New Report',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 16)),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFF0D2137)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0A84FF).withOpacity(0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF0A84FF).withOpacity(0.18)),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded, color: Color(0xFF0A84FF), size: 16),
              const SizedBox(width: 10),
              Expanded(child: Text('Your report will be reviewed by barangay officials.',
                style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF0A84FF)))),
            ]),
          ),
          const SizedBox(height: 22),

          // Category
          _label('Issue Category'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _cats.map((c) {
              final active = _category == c['label'];
              final color  = Color(c['color'] as int);
              final icon   = c['icon'] as IconData;
              final lbl    = c['label'] as String;
              return GestureDetector(
                onTap: () => setState(() => _category = lbl),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 170),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? color.withOpacity(0.15) : const Color(0xFF060F1A),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: active ? color : const Color(0xFF0D2137)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(icon, size: 14, color: active ? color : const Color(0xFF3A5A78)),
                    const SizedBox(width: 6),
                    Text(lbl, style: GoogleFonts.montserrat(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: active ? color : const Color(0xFF3A5A78))),
                  ]),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),

          // Title
          _label('Report Title *'),
          const SizedBox(height: 8),
          _field(controller: _titleCtrl, hint: 'e.g. Broken streetlight on Purok 3',
            icon: Icons.title_rounded),
          const SizedBox(height: 18),

          // Description
          _label('Description *'),
          const SizedBox(height: 8),
          _field(controller: _descCtrl, hint: 'Describe the issue in detail...',
            icon: Icons.notes_rounded, maxLines: 4),
          const SizedBox(height: 18),

          // Location
          _label('Location *'),
          const SizedBox(height: 8),
          _field(controller: _locCtrl, hint: 'e.g. Purok 3, near the basketball court',
            icon: Icons.location_on_outlined),
          const SizedBox(height: 18),

          // Photo
          _label('Attach Photo (Optional)'),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => setState(() => _hasImage = !_hasImage),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 100,
              decoration: BoxDecoration(
                color: _hasImage
                  ? const Color(0xFF00E5A0).withOpacity(0.05)
                  : const Color(0xFF060F1A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _hasImage ? const Color(0xFF00E5A0).withOpacity(0.3) : const Color(0xFF0D2137),
                  width: _hasImage ? 1.5 : 1,
                ),
              ),
              child: _hasImage
                ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF00E5A0), size: 28),
                    const SizedBox(height: 6),
                    Text('Photo attached — tap to remove',
                      style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF00E5A0), fontWeight: FontWeight.w600)),
                  ])
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 28, color: const Color(0xFF1A3A5C)),
                    const SizedBox(height: 6),
                    Text('Tap to attach a photo',
                      style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF3A5A78))),
                    Text('Camera or Gallery',
                      style: GoogleFonts.montserrat(fontSize: 10, color: const Color(0xFF1A3A5C))),
                  ]),
            ),
          ),
          const SizedBox(height: 28),

          // Submit
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A84FF),
                disabledBackgroundColor: const Color(0xFF0A84FF).withOpacity(0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: _isLoading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(_isEdit ? Icons.save_rounded : Icons.send_rounded, size: 18, color: Colors.white),
                    const SizedBox(width: 10),
                    Text(_isEdit ? 'Save Changes' : 'Submit Report',
                      style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                  ]),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _label(String t) => Text(t,
    style: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.w700,
      color: const Color(0xFF5A7FA0), letterSpacing: 0.2));

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF060F1A),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFF0D2137)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: GoogleFonts.montserrat(fontSize: 13, color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF1A3A5C)),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(top: 0),
            child: Icon(icon, color: const Color(0xFF3A5A78), size: 18)),
          prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}