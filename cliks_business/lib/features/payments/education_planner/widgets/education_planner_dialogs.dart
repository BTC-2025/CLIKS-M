import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../logic/education_calculators.dart';
import '../models/education_planner_models.dart';
import '../state/education_planner_controller.dart';

Future<bool> showEducationConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Confirm Delete',
  Color confirmColor = const Color(0xFFDC2626),
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(LucideIcons.alertTriangle, size: 20, color: confirmColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 13.5, color: AppColors.darkText),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor,
            foregroundColor: Colors.white,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return res ?? false;
}

class EducationPlanFormDialog extends StatefulWidget {
  final EducationPlan? existing;
  final EducationPlannerNotifier notifier;

  const EducationPlanFormDialog({
    super.key,
    this.existing,
    required this.notifier,
  });

  @override
  State<EducationPlanFormDialog> createState() =>
      _EducationPlanFormDialogState();
}

class _EducationPlanFormDialogState extends State<EducationPlanFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _studentCtrl;
  late final TextEditingController _institutionCtrl;
  late final TextEditingController _courseCtrl;
  late final TextEditingController _deptCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _semestersCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _tuitionCtrl;

  late CourseLevel _courseLevel;
  late AcademicPlanStatus _status;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _autoGenerateSemesters = true;
  String? _dateError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _studentCtrl = TextEditingController(text: e?.studentName ?? '');
    _institutionCtrl = TextEditingController(text: e?.institutionName ?? '');
    _courseCtrl = TextEditingController(text: e?.courseName ?? '');
    _deptCtrl = TextEditingController(text: e?.department ?? '');
    _yearCtrl = TextEditingController(text: e?.academicYear ?? '2026–2030');
    _durationCtrl = TextEditingController(
      text: e != null ? e.courseDurationYears.toStringAsFixed(0) : '4',
    );
    _semestersCtrl = TextEditingController(
      text: e != null ? '${e.totalSemesters}' : '8',
    );
    _locationCtrl = TextEditingController(text: e?.location ?? '');
    _tuitionCtrl = TextEditingController();
    _courseLevel = e?.courseLevel ?? CourseLevel.undergraduate;
    _status = e?.academicStatus ?? AcademicPlanStatus.currentlyStudying;
    _startDate = e?.startDate ?? DateTime(2026, 6, 1);
    _endDate = e?.expectedEndDate ?? DateTime(2030, 5, 31);
  }

  @override
  void dispose() {
    _studentCtrl.dispose();
    _institutionCtrl.dispose();
    _courseCtrl.dispose();
    _deptCtrl.dispose();
    _yearCtrl.dispose();
    _durationCtrl.dispose();
    _semestersCtrl.dispose();
    _locationCtrl.dispose();
    _tuitionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2045),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
        _dateError = _endDate.isAfter(_startDate)
            ? null
            : 'Expected completion date must be after start date.';
      });
    }
  }

  void _submit() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!_endDate.isAfter(_startDate)) {
      setState(() {
        _dateError = 'Expected completion date must be after start date.';
      });
      return;
    }
    if (!valid) return;

    final duration = double.tryParse(_durationCtrl.text.trim()) ?? 4.0;
    final semesters = int.tryParse(_semestersCtrl.text.trim()) ?? 8;
    final annualTuition = double.tryParse(_tuitionCtrl.text.trim()) ?? 0.0;

    if (widget.existing == null) {
      widget.notifier.createPlan(
        studentName: _studentCtrl.text,
        institutionName: _institutionCtrl.text,
        courseName: _courseCtrl.text,
        courseLevel: _courseLevel,
        department: _deptCtrl.text,
        academicYear: _yearCtrl.text,
        startDate: _startDate,
        expectedEndDate: _endDate,
        courseDurationYears: duration,
        totalSemesters: semesters,
        location: _locationCtrl.text,
        academicStatus: _status,
        autoGenerateSemesters: _autoGenerateSemesters,
        estimatedAnnualTuition: annualTuition,
      );
    } else {
      widget.notifier.updatePlan(
        widget.existing!.copyWith(
          studentName: _studentCtrl.text.trim(),
          institutionName: _institutionCtrl.text.trim(),
          courseName: _courseCtrl.text.trim(),
          courseLevel: _courseLevel,
          department: _deptCtrl.text.trim(),
          academicYear: _yearCtrl.text.trim(),
          startDate: _startDate,
          expectedEndDate: _endDate,
          courseDurationYears: duration,
          totalSemesters: semesters,
          location: _locationCtrl.text.trim(),
          academicStatus: _status,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHeader(
              icon: LucideIcons.graduationCap,
              title: isEdit ? 'Edit Education Plan' : 'Create Education Plan',
              subtitle:
                  'Plan is stored locally in memory for forecasting and tracking.',
              onClose: () => Navigator.of(context).pop(),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _twoCol(
                        TextFormField(
                          controller: _studentCtrl,
                          decoration: _fieldDeco('Student Name *'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Student name is required'
                              : null,
                        ),
                        TextFormField(
                          controller: _institutionCtrl,
                          decoration: _fieldDeco(
                            'Institution / College Name *',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Institution name is required'
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _courseCtrl,
                        decoration: _fieldDeco(
                          'Course / Programme Name *',
                          hint:
                              'e.g. B.Tech Artificial Intelligence & Data Science',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Course name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        DropdownButtonFormField<CourseLevel>(
                          initialValue: _courseLevel,
                          isExpanded: true,
                          decoration: _fieldDeco('Course Level'),
                          items: CourseLevel.values
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(
                                    c.label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _courseLevel = v);
                          },
                        ),
                        TextFormField(
                          controller: _deptCtrl,
                          decoration: _fieldDeco(
                            'Department / Specialization',
                            hint: 'e.g. Computer Science',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        TextFormField(
                          controller: _academicYearCtrlSafe(),
                          decoration: _fieldDeco(
                            'Academic Year',
                            hint: 'e.g. 2026–2030',
                          ),
                        ),
                        DropdownButtonFormField<AcademicPlanStatus>(
                          initialValue: _status,
                          isExpanded: true,
                          decoration: _fieldDeco('Academic Status'),
                          items: AcademicPlanStatus.values
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    s.label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _status = v);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        TextFormField(
                          controller: _durationCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: _fieldDeco('Course Duration (Years) *'),
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            if (n == null || n <= 0) {
                              return 'Enter valid years (> 0)';
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: _semestersCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _fieldDeco('Number of Semesters *'),
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            if (n == null || n <= 0) {
                              return 'Positive integer required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        _DatePickerField(
                          label: 'Course Start Date *',
                          value: formatEduDate(_startDate),
                          onTap: () => _pickDate(isStart: true),
                        ),
                        _DatePickerField(
                          label: 'Expected Completion Date *',
                          value: formatEduDate(_endDate),
                          onTap: () => _pickDate(isStart: false),
                        ),
                      ),
                      if (_dateError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _dateError!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFDC2626),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _locationCtrl,
                        decoration: _fieldDeco('Location / Campus (Optional)'),
                      ),
                      if (!isEdit) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: SwitchListTile.adaptive(
                                  contentPadding: EdgeInsets.zero,
                                  value: _autoGenerateSemesters,
                                  activeTrackColor: AppColors.primaryGreen,
                                  title: const Text(
                                    'Auto-generate semester schedule',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'Creates numbered semesters matching the duration & count above',
                                    style: TextStyle(fontSize: 11.5),
                                  ),
                                  onChanged: (v) => setState(
                                    () => _autoGenerateSemesters = v,
                                  ),
                                ),
                              ),
                              if (_autoGenerateSemesters) ...[
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _tuitionCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: _fieldDeco(
                                    'Estimated Annual Tuition (₹, Optional)',
                                    hint:
                                        'e.g. 150000 (auto-splits across semesters)',
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return null;
                                    }
                                    final n = double.tryParse(v.trim());
                                    if (n == null || n < 0) {
                                      return 'Must be zero or greater';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            _DialogFooter(
              cancelLabel: 'Cancel',
              confirmLabel: isEdit
                  ? 'Save Plan Changes'
                  : 'Create Education Plan',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _submit,
            ),
          ],
        ),
      ),
    );
  }

  TextEditingController _academicYearCtrlSafe() => _yearCtrl;
}

class SemesterFormDialog extends StatefulWidget {
  final String planId;
  final EducationSemester? existing;
  final int nextSemesterNumber;
  final EducationPlannerNotifier notifier;

  const SemesterFormDialog({
    super.key,
    required this.planId,
    this.existing,
    required this.nextSemesterNumber,
    required this.notifier,
  });

  @override
  State<SemesterFormDialog> createState() => _SemesterFormDialogState();
}

class _SemesterFormDialogState extends State<SemesterFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _numCtrl;
  late DateTime _start;
  late DateTime _end;
  late DateTime _due;
  late SemesterAcademicStatus _status;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _numCtrl = TextEditingController(
      text: '${e?.semesterNumber ?? widget.nextSemesterNumber}',
    );
    _nameCtrl = TextEditingController(
      text: e?.semesterName ?? 'Semester ${widget.nextSemesterNumber}',
    );
    _yearCtrl = TextEditingController(
      text:
          '${e?.academicYearNumber ?? ((widget.nextSemesterNumber - 1) ~/ 2) + 1}',
    );
    _start = e?.startDate ?? DateTime(2026, 6, 1);
    _end = e?.endDate ?? DateTime(2026, 11, 30);
    _due = e?.feeDueDate ?? DateTime(2026, 6, 15);
    _status = e?.academicStatus ?? SemesterAcademicStatus.upcoming;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _yearCtrl.dispose();
    _numCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick(int target) async {
    final init = target == 0 ? _start : (target == 1 ? _end : _due);
    final p = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: DateTime(2015),
      lastDate: DateTime(2045),
    );
    if (p != null) {
      setState(() {
        if (target == 0) _start = p;
        if (target == 1) _end = p;
        if (target == 2) _due = p;
      });
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_end.isAfter(_start)) {
      setState(() => _error = 'Semester end date must be after start date.');
      return;
    }
    final numVal = int.parse(_numCtrl.text.trim());
    final yrVal = int.parse(_yearCtrl.text.trim());

    String? err;
    if (widget.existing == null) {
      err = widget.notifier.addSemester(
        planId: widget.planId,
        academicYearNumber: yrVal,
        semesterName: _nameCtrl.text,
        semesterNumber: numVal,
        startDate: _start,
        endDate: _end,
        feeDueDate: _due,
        academicStatus: _status,
      );
    } else {
      err = widget.notifier.updateSemester(
        widget.existing!.copyWith(
          academicYearNumber: yrVal,
          academicYearLabel: 'Year $yrVal',
          semesterNumber: numVal,
          semesterName: _nameCtrl.text.trim(),
          startDate: _start,
          endDate: _end,
          feeDueDate: _due,
          academicStatus: _status,
        ),
      );
    }
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHeader(
              icon: LucideIcons.layers,
              title: widget.existing == null ? 'Add Semester' : 'Edit Semester',
              onClose: () => Navigator.of(context).pop(),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _twoCol(
                      TextFormField(
                        controller: _numCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDeco('Semester # *'),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          return (n == null || n <= 0)
                              ? 'Positive integer'
                              : null;
                        },
                      ),
                      TextFormField(
                        controller: _yearCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDeco('Academic Year # *'),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          return (n == null || n <= 0)
                              ? 'Positive integer'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: _fieldDeco('Semester Name *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<SemesterAcademicStatus>(
                      initialValue: _status,
                      decoration: _fieldDeco('Academic / Fee Stage'),
                      items: SemesterAcademicStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    _twoCol(
                      _DatePickerField(
                        label: 'Start Date',
                        value: formatEduDate(_start),
                        onTap: () => _pick(0),
                      ),
                      _DatePickerField(
                        label: 'End Date',
                        value: formatEduDate(_end),
                        onTap: () => _pick(1),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DatePickerField(
                      label: 'Default Fee Due Date',
                      value: formatEduDate(_due),
                      onTap: () => _pick(2),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _DialogFooter(
              cancelLabel: 'Cancel',
              confirmLabel: widget.existing == null
                  ? 'Add Semester'
                  : 'Save Semester',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class FeeFormDialog extends StatefulWidget {
  final String planId;
  final List<EducationSemester> semesters;
  final String? initialSemesterId;
  final EducationFee? existing;
  final EducationPlannerNotifier notifier;

  const FeeFormDialog({
    super.key,
    required this.planId,
    required this.semesters,
    this.initialSemesterId,
    this.existing,
    required this.notifier,
  });

  @override
  State<FeeFormDialog> createState() => _FeeFormDialogState();
}

class _FeeFormDialogState extends State<FeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _customCatCtrl;
  late final TextEditingController _notesCtrl;

  late FeeCategory _category;
  late String _semesterId;
  late DateTime _dueDate;
  late bool _isMandatory;
  late bool _isRecurring;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.feeName ?? '');
    _amountCtrl = TextEditingController(
      text: e != null ? e.amount.toStringAsFixed(0) : '',
    );
    _customCatCtrl = TextEditingController(text: e?.customCategoryLabel ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _category = e?.feeCategory ?? FeeCategory.tuition;
    _semesterId =
        e?.semesterId ?? widget.initialSemesterId ?? widget.semesters.first.id;
    final matchingSem = widget.semesters
        .where((s) => s.id == _semesterId)
        .firstOrNull;
    _dueDate = e?.dueDate ?? matchingSem?.feeDueDate ?? DateTime.now();
    _isMandatory = e?.isMandatory ?? true;
    _isRecurring = e?.isRecurring ?? (_category == FeeCategory.tuition);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _customCatCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2015),
      lastDate: DateTime(2045),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountCtrl.text.trim());
    final sem = widget.semesters.firstWhere((s) => s.id == _semesterId);

    if (widget.existing == null) {
      widget.notifier.addFee(
        planId: widget.planId,
        semesterId: _semesterId,
        academicYearNumber: sem.academicYearNumber,
        feeName: _nameCtrl.text,
        feeCategory: _category,
        customCategoryLabel: _category == FeeCategory.other
            ? _customCatCtrl.text
            : '',
        amount: amount,
        dueDate: _dueDate,
        isMandatory: _isMandatory,
        isRecurring: _isRecurring,
        notes: _notesCtrl.text,
      );
    } else {
      widget.notifier.updateFee(
        widget.existing!.copyWith(
          semesterId: _semesterId,
          academicYearNumber: sem.academicYearNumber,
          feeName: _nameCtrl.text.trim(),
          feeCategory: _category,
          customCategoryLabel: _category == FeeCategory.other
              ? _customCatCtrl.text.trim()
              : '',
          amount: amount,
          dueDate: _dueDate,
          isMandatory: _isMandatory,
          isRecurring: _isRecurring,
          notes: _notesCtrl.text.trim(),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 650),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHeader(
              icon: LucideIcons.receiptText,
              title: widget.existing == null
                  ? 'Add Fee Component'
                  : 'Edit Fee Component',
              onClose: () => Navigator.of(context).pop(),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: _fieldDeco(
                          'Fee Name *',
                          hint: 'e.g. Semester Tuition Fee',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        DropdownButtonFormField<FeeCategory>(
                          initialValue: _category,
                          isExpanded: true,
                          decoration: _fieldDeco('Fee Category'),
                          items: FeeCategory.values
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(
                                    c.label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _category = v);
                          },
                        ),
                        DropdownButtonFormField<String>(
                          initialValue: _semesterId,
                          isExpanded: true,
                          decoration: _fieldDeco('Assigned Semester'),
                          items: widget.semesters
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(
                                    '${s.semesterName} (${s.academicYearLabel})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _semesterId = v);
                          },
                        ),
                      ),
                      if (_category == FeeCategory.other) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _customCatCtrl,
                          decoration: _fieldDeco(
                            'Custom Category Name (Optional)',
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _twoCol(
                        TextFormField(
                          controller: _amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: _fieldDeco('Amount (₹) *'),
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            if (n == null || n < 0) {
                              return 'Must be zero or greater';
                            }
                            return null;
                          },
                        ),
                        _DatePickerField(
                          label: 'Due Date *',
                          value: formatEduDate(_dueDate),
                          onTap: _pickDue,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: _isMandatory,
                        activeTrackColor: AppColors.primaryGreen,
                        title: const Text(
                          'Mandatory Fee',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onChanged: (v) => setState(() => _isMandatory = v),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: _isRecurring,
                        activeTrackColor: AppColors.primaryGreen,
                        title: const Text(
                          'Recurring Academic Fee',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Subject to annual fee escalation when forecast rate > 0%',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        onChanged: (v) => setState(() => _isRecurring = v),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _notesCtrl,
                        decoration: _fieldDeco('Notes (Optional)'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _DialogFooter(
              cancelLabel: 'Cancel',
              confirmLabel: widget.existing == null
                  ? 'Save Fee'
                  : 'Save Changes',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class RecordPaymentDialog extends StatefulWidget {
  final FeeObligationSummary obligation;
  final EducationPayment? existing;
  final EducationPlannerNotifier notifier;

  const RecordPaymentDialog({
    super.key,
    required this.obligation,
    this.existing,
    required this.notifier,
  });

  @override
  State<RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _refCtrl;
  late final TextEditingController _notesCtrl;
  late DateTime _paymentDate;
  late PaymentMethodType _method;
  late EducationPaymentRecordStatus _status;
  late bool _allowOverpayment;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amountCtrl = TextEditingController(
      text: e != null
          ? e.amount.toStringAsFixed(0)
          : (widget.obligation.remainingAmount > 0
                ? widget.obligation.remainingAmount.toStringAsFixed(0)
                : ''),
    );
    _refCtrl = TextEditingController(text: e?.referenceNumber ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _paymentDate = e?.paymentDate ?? DateTime.now();
    _method = e?.paymentMethod ?? PaymentMethodType.netBanking;
    _status = e?.status ?? EducationPaymentRecordStatus.confirmed;
    _allowOverpayment = e?.allowOverpaymentCredit ?? false;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2015),
      lastDate: DateTime(2045),
    );
    if (p != null) setState(() => _paymentDate = p);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountCtrl.text.trim());
    String? err;
    if (widget.existing == null) {
      err = widget.notifier.recordPayment(
        fee: widget.obligation.fee,
        amount: amount,
        paymentDate: _paymentDate,
        paymentMethod: _method,
        referenceNumber: _refCtrl.text,
        status: _status,
        allowOverpaymentCredit: _allowOverpayment,
        notes: _notesCtrl.text,
      );
    } else {
      err = widget.notifier.updatePayment(
        fee: widget.obligation.fee,
        updated: widget.existing!.copyWith(
          amount: amount,
          paymentDate: _paymentDate,
          paymentMethod: _method,
          referenceNumber: _refCtrl.text.trim(),
          status: _status,
          allowOverpaymentCredit: _allowOverpayment,
          notes: _notesCtrl.text.trim(),
        ),
      );
    }
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHeader(
              icon: LucideIcons.wallet,
              title: widget.existing == null
                  ? 'Record Manual Fee Payment'
                  : 'Edit Payment Entry',
              subtitle:
                  '${widget.obligation.fee.feeName} • Outstanding: ${formatEduInr(widget.obligation.remainingAmount)}',
              onClose: () => Navigator.of(context).pop(),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: const Text(
                          'Manual record-keeping only. Saving an entry updates in-memory planner totals and does not initiate any bank payment.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        TextFormField(
                          controller: _amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: _fieldDeco('Payment Amount (₹) *'),
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            if (n == null || n <= 0) return 'Must be > 0';
                            return null;
                          },
                        ),
                        _DatePickerField(
                          label: 'Payment Date *',
                          value: formatEduDate(_paymentDate),
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _twoCol(
                        DropdownButtonFormField<PaymentMethodType>(
                          initialValue: _method,
                          isExpanded: true,
                          decoration: _fieldDeco('Payment Method'),
                          items: PaymentMethodType.values
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(
                                    m.label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _method = v);
                          },
                        ),
                        DropdownButtonFormField<EducationPaymentRecordStatus>(
                          initialValue: _status,
                          isExpanded: true,
                          decoration: _fieldDeco('Entry Status'),
                          items: EducationPaymentRecordStatus.values
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _status = v);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _refCtrl,
                        decoration: _fieldDeco('Reference Number (Optional)'),
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _allowOverpayment,
                        activeColor: AppColors.primaryGreen,
                        title: const Text(
                          'Record excess above due as overpayment credit',
                          style: TextStyle(fontSize: 12.5),
                        ),
                        onChanged: (v) =>
                            setState(() => _allowOverpayment = v ?? false),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFDC2626),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            _DialogFooter(
              cancelLabel: 'Cancel',
              confirmLabel: widget.existing == null
                  ? 'Save Payment Entry'
                  : 'Update Entry',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class LoanFormDialog extends StatefulWidget {
  final String planId;
  final EducationLoan? existing;
  final EducationPlannerNotifier notifier;

  const LoanFormDialog({
    super.key,
    required this.planId,
    this.existing,
    required this.notifier,
  });

  @override
  State<LoanFormDialog> createState() => _LoanFormDialogState();
}

class _LoanFormDialogState extends State<LoanFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _lenderCtrl;
  late final TextEditingController _refCtrl;
  late final TextEditingController _amtCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _notesCtrl;
  late DateTime _approvalDate;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _lenderCtrl = TextEditingController(text: e?.lenderName ?? '');
    _refCtrl = TextEditingController(text: e?.loanReference ?? '');
    _amtCtrl = TextEditingController(
      text: e != null ? e.approvedAmount.toStringAsFixed(0) : '',
    );
    _rateCtrl = TextEditingController(
      text: e?.interestRate != null ? e!.interestRate!.toStringAsFixed(2) : '',
    );
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _approvalDate = e?.approvalDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _lenderCtrl.dispose();
    _refCtrl.dispose();
    _amtCtrl.dispose();
    _rateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amtCtrl.text.trim());
    final rate = _rateCtrl.text.trim().isEmpty
        ? null
        : double.tryParse(_rateCtrl.text.trim());

    if (widget.existing == null) {
      widget.notifier.addLoan(
        planId: widget.planId,
        lenderName: _lenderCtrl.text,
        loanReference: _refCtrl.text,
        approvedAmount: amount,
        approvalDate: _approvalDate,
        interestRate: rate,
        notes: _notesCtrl.text,
      );
    } else {
      widget.notifier.updateLoan(
        widget.existing!.copyWith(
          lenderName: _lenderCtrl.text.trim(),
          loanReference: _refCtrl.text.trim(),
          approvedAmount: amount,
          approvalDate: _approvalDate,
          interestRate: rate,
          notes: _notesCtrl.text.trim(),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHeader(
              icon: LucideIcons.landmark,
              title: widget.existing == null
                  ? 'Add Education Loan'
                  : 'Edit Education Loan',
              onClose: () => Navigator.of(context).pop(),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _lenderCtrl,
                      decoration: _fieldDeco('Lender / Bank Name *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    _twoCol(
                      TextFormField(
                        controller: _amtCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _fieldDeco('Approved Loan Amount (₹) *'),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          return (n == null || n < 0) ? 'Must be >= 0' : null;
                        },
                      ),
                      TextFormField(
                        controller: _rateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _fieldDeco('Interest Rate (% p.a., Info)'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _twoCol(
                      TextFormField(
                        controller: _refCtrl,
                        decoration: _fieldDeco('Loan Reference'),
                      ),
                      _DatePickerField(
                        label: 'Approval Date',
                        value: formatEduDate(_approvalDate),
                        onTap: () async {
                          final p = await showDatePicker(
                            context: context,
                            initialDate: _approvalDate,
                            firstDate: DateTime(2015),
                            lastDate: DateTime(2045),
                          );
                          if (p != null) setState(() => _approvalDate = p);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _DialogFooter(
              cancelLabel: 'Cancel',
              confirmLabel: widget.existing == null ? 'Add Loan' : 'Save Loan',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class DisbursementFormDialog extends StatefulWidget {
  final String planId;
  final List<EducationLoan> loans;
  final List<EducationSemester> semesters;
  final LoanDisbursement? existing;
  final EducationPlannerNotifier notifier;

  const DisbursementFormDialog({
    super.key,
    required this.planId,
    required this.loans,
    required this.semesters,
    this.existing,
    required this.notifier,
  });

  @override
  State<DisbursementFormDialog> createState() => _DisbursementFormDialogState();
}

class _DisbursementFormDialogState extends State<DisbursementFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _amtCtrl;
  late final TextEditingController _refCtrl;
  late String _loanId;
  String? _semesterId;
  late DateTime _expectedDate;
  DateTime? _receivedDate;
  late DisbursementStatus _status;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.disbursementName ?? '');
    _amtCtrl = TextEditingController(
      text: e != null ? e.amount.toStringAsFixed(0) : '',
    );
    _refCtrl = TextEditingController(text: e?.referenceNumber ?? '');
    _loanId = e?.loanId ?? widget.loans.first.id;
    _semesterId = e?.semesterId;
    _expectedDate = e?.expectedDate ?? DateTime.now();
    _receivedDate = e?.receivedDate;
    _status = e?.status ?? DisbursementStatus.planned;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amtCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amtCtrl.text.trim());
    if (widget.existing == null) {
      widget.notifier.addDisbursement(
        planId: widget.planId,
        loanId: _loanId,
        semesterId: _semesterId,
        disbursementName: _nameCtrl.text,
        amount: amount,
        expectedDate: _expectedDate,
        receivedDate: _status == DisbursementStatus.received
            ? (_receivedDate ?? DateTime.now())
            : null,
        status: _status,
        referenceNumber: _refCtrl.text,
      );
    } else {
      widget.notifier.updateDisbursement(
        widget.existing!.copyWith(
          loanId: _loanId,
          semesterId: _semesterId,
          clearSemester: _semesterId == null,
          disbursementName: _nameCtrl.text.trim(),
          amount: amount,
          expectedDate: _expectedDate,
          receivedDate: _status == DisbursementStatus.received
              ? (_receivedDate ?? DateTime.now())
              : null,
          clearReceivedDate: _status != DisbursementStatus.received,
          status: _status,
          referenceNumber: _refCtrl.text.trim(),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHeader(
              icon: LucideIcons.banknote,
              title: widget.existing == null
                  ? 'Add Loan Disbursement'
                  : 'Edit Disbursement',
              onClose: () => Navigator.of(context).pop(),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: _fieldDeco(
                        'Disbursement Name *',
                        hint: 'e.g. Year 1 Disbursement',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    _twoCol(
                      DropdownButtonFormField<String>(
                        initialValue: _loanId,
                        isExpanded: true,
                        decoration: _fieldDeco('Education Loan'),
                        items: widget.loans
                            .map(
                              (l) => DropdownMenuItem(
                                value: l.id,
                                child: Text(
                                  l.lenderName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _loanId = v);
                        },
                      ),
                      DropdownButtonFormField<DisbursementStatus>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: _fieldDeco('Disbursement Status'),
                        items: DisbursementStatus.values
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.label),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    _twoCol(
                      TextFormField(
                        controller: _amtCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _fieldDeco('Amount (₹) *'),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          return (n == null || n < 0) ? 'Must be >= 0' : null;
                        },
                      ),
                      _DatePickerField(
                        label: 'Expected Date',
                        value: formatEduDate(_expectedDate),
                        onTap: () async {
                          final p = await showDatePicker(
                            context: context,
                            initialDate: _expectedDate,
                            firstDate: DateTime(2015),
                            lastDate: DateTime(2045),
                          );
                          if (p != null) setState(() => _expectedDate = p);
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: _semesterId,
                      isExpanded: true,
                      decoration: _fieldDeco('Associated Semester (Optional)'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Not tied to specific semester'),
                        ),
                        ...widget.semesters.map(
                          (s) => DropdownMenuItem<String?>(
                            value: s.id,
                            child: Text(
                              '${s.semesterName} (${s.academicYearLabel})',
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _semesterId = v),
                    ),
                  ],
                ),
              ),
            ),
            _DialogFooter(
              cancelLabel: 'Cancel',
              confirmLabel: widget.existing == null
                  ? 'Add Disbursement'
                  : 'Save',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class FundingFormDialog extends StatefulWidget {
  final String planId;
  final List<EducationSemester> semesters;
  final EducationFunding? existing;
  final EducationPlannerNotifier notifier;

  const FundingFormDialog({
    super.key,
    required this.planId,
    required this.semesters,
    this.existing,
    required this.notifier,
  });

  @override
  State<FundingFormDialog> createState() => _FundingFormDialogState();
}

class _FundingFormDialogState extends State<FundingFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _approvedCtrl;
  late final TextEditingController _receivedCtrl;
  late final TextEditingController _yearCtrl;
  late FundingSourceType _type;
  late FundingStatus _status;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.fundingName ?? '');
    _approvedCtrl = TextEditingController(
      text: e != null ? e.approvedAmount.toStringAsFixed(0) : '',
    );
    _receivedCtrl = TextEditingController(
      text: e != null ? e.receivedAmount.toStringAsFixed(0) : '0',
    );
    _yearCtrl = TextEditingController(text: '${e?.academicYearNumber ?? 1}');
    _type = e?.fundingType ?? FundingSourceType.governmentScholarship;
    _status = e?.status ?? FundingStatus.approved;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _approvedCtrl.dispose();
    _receivedCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final approved = double.parse(_approvedCtrl.text.trim());
    final received = double.tryParse(_receivedCtrl.text.trim()) ?? 0.0;
    final yr = int.tryParse(_yearCtrl.text.trim()) ?? 1;
    final expected = (approved - received).clamp(0.0, double.infinity);

    if (widget.existing == null) {
      widget.notifier.addFunding(
        planId: widget.planId,
        fundingName: _nameCtrl.text,
        fundingType: _type,
        approvedAmount: approved,
        expectedAmount: expected,
        receivedAmount: received,
        academicYearNumber: yr,
        status: _status,
      );
    } else {
      widget.notifier.updateFunding(
        widget.existing!.copyWith(
          fundingName: _nameCtrl.text.trim(),
          fundingType: _type,
          approvedAmount: approved,
          expectedAmount: expected,
          receivedAmount: received,
          academicYearNumber: yr,
          status: _status,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHeader(
              icon: LucideIcons.award,
              title: widget.existing == null
                  ? 'Add Scholarship / Funding'
                  : 'Edit Funding Record',
              onClose: () => Navigator.of(context).pop(),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: _fieldDeco('Funding Source Name *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    _twoCol(
                      DropdownButtonFormField<FundingSourceType>(
                        initialValue: _type,
                        isExpanded: true,
                        decoration: _fieldDeco('Funding Type'),
                        items: FundingSourceType.values
                            .map(
                              (t) => DropdownMenuItem(
                                value: t,
                                child: Text(
                                  t.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _type = v);
                        },
                      ),
                      DropdownButtonFormField<FundingStatus>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: _fieldDeco('Funding Status'),
                        items: FundingStatus.values
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.label),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    _twoCol(
                      TextFormField(
                        controller: _approvedCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _fieldDeco('Approved / Grant Amount (₹) *'),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          return (n == null || n < 0) ? 'Must be >= 0' : null;
                        },
                      ),
                      TextFormField(
                        controller: _receivedCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _fieldDeco('Confirmed Received (₹)'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          final n = double.tryParse(v.trim());
                          return (n == null || n < 0) ? 'Must be >= 0' : null;
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _yearCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _fieldDeco('Academic Year #'),
                    ),
                  ],
                ),
              ),
            ),
            _DialogFooter(
              cancelLabel: 'Cancel',
              confirmLabel: widget.existing == null ? 'Save Funding' : 'Update',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _save,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── SHARED DIALOG UI HELPERS ─────────────────────────────────────────────────

InputDecoration _fieldDeco(String label, {String? hint}) => InputDecoration(
  labelText: label,
  hintText: hint,
  isDense: true,
  filled: true,
  fillColor: Colors.white,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AppColors.border),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AppColors.primaryGreen, width: 1.5),
  ),
);

Widget _twoCol(Widget left, Widget right) {
  return LayoutBuilder(
    builder: (context, c) {
      if (c.maxWidth < 400) {
        return Column(children: [left, const SizedBox(height: 12), right]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      );
    },
  );
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DatePickerField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: _fieldDeco(label),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(value, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 6),
            const Icon(
              LucideIcons.calendar,
              size: 16,
              color: AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onClose;

  const _DialogHeader({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 14, 14),
      decoration: const BoxDecoration(
        color: Color(0xFFF0FDF4),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(LucideIcons.x, size: 18),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _DialogFooter extends StatelessWidget {
  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const _DialogFooter({
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(onPressed: onCancel, child: Text(cancelLabel)),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
}
