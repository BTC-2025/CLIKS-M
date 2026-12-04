import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/education_calculators.dart';
import '../models/education_planner_models.dart';

class EducationPlannerNotifier extends StateNotifier<EducationPlannerState> {
  int _seq = 1;

  EducationPlannerNotifier([EducationPlannerState? initialState])
    : super(initialState ?? const EducationPlannerState());

  String _nextId(String prefix) {
    _seq++;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_seq';
  }

  void _logActivity({
    required String planId,
    required String title,
    required String subtitle,
    Color color = const Color(0xFF0F5B2E),
  }) {
    final item = EducationActivityItem(
      id: _nextId('act'),
      educationPlanId: planId,
      title: title,
      subtitle: subtitle,
      timestamp: DateTime.now(),
      accentColor: color,
    );
    state = state.copyWith(
      activities: [item, ...state.activities].take(40).toList(),
    );
  }

  // ─── PLANS CRUD ───────────────────────────────────────────────────────────

  void selectPlan(String planId) {
    if (state.plans.any((p) => p.id == planId)) {
      state = state.copyWith(selectedPlanId: planId);
    }
  }

  /// Creates a new education plan. When [autoGenerateSemesters] is true, creates
  /// `1..totalSemesters` distributed across years, and if [estimatedAnnualTuition] > 0,
  /// seeds per-semester recurring Tuition Fees evenly without duplicating totals.
  String createPlan({
    required String studentName,
    required String institutionName,
    required String courseName,
    required CourseLevel courseLevel,
    required String department,
    required String academicYear,
    required DateTime startDate,
    required DateTime expectedEndDate,
    required double courseDurationYears,
    required int totalSemesters,
    String location = '',
    required AcademicPlanStatus academicStatus,
    double annualFeeIncreasePercent = 0.0,
    bool autoGenerateSemesters = true,
    double estimatedAnnualTuition = 0.0,
  }) {
    final planId = _nextId('plan');
    final plan = EducationPlan(
      id: planId,
      studentName: studentName.trim(),
      institutionName: institutionName.trim(),
      courseName: courseName.trim(),
      courseLevel: courseLevel,
      department: department.trim(),
      academicYear: academicYear.trim(),
      startDate: startDate,
      expectedEndDate: expectedEndDate,
      courseDurationYears: courseDurationYears,
      totalSemesters: totalSemesters,
      location: location.trim(),
      academicStatus: academicStatus,
      annualFeeIncreasePercent: EducationProjectionCalculator.clampRate(
        annualFeeIncreasePercent,
      ),
    );

    final newSemesters = <EducationSemester>[];
    final newFees = <EducationFee>[];

    if (autoGenerateSemesters && totalSemesters > 0) {
      final totalMonths = math.max(
        totalSemesters,
        ((expectedEndDate.year - startDate.year) * 12) +
            (expectedEndDate.month - startDate.month),
      );
      final monthsPerSem = math.max(1, (totalMonths / totalSemesters).round());
      final yearsCount = math.max(1, courseDurationYears.ceil());
      final semsPerYear = math.max(1, (totalSemesters / yearsCount).ceil());
      final tuitionPerSem = estimatedAnnualTuition > 0
          ? (estimatedAnnualTuition / semsPerYear)
          : 0.0;

      for (int i = 0; i < totalSemesters; i++) {
        final semNum = i + 1;
        final yearNum = (i ~/ semsPerYear) + 1;
        final sStart = DateTime(
          startDate.year,
          startDate.month + (i * monthsPerSem),
          startDate.day,
        );
        final sEnd = DateTime(
          sStart.year,
          sStart.month + monthsPerSem,
          sStart.day,
        ).subtract(const Duration(days: 1));
        final due = DateTime(sStart.year, sStart.month, math.min(15, 28));
        final semId = _nextId('sem');

        newSemesters.add(
          EducationSemester(
            id: semId,
            educationPlanId: planId,
            academicYearNumber: yearNum,
            academicYearLabel: 'Year $yearNum',
            semesterNumber: semNum,
            semesterName: 'Semester $semNum',
            startDate: sStart,
            endDate: sEnd.isAfter(sStart)
                ? sEnd
                : sStart.add(const Duration(days: 120)),
            feeDueDate: due,
            academicStatus:
                semNum == 1 &&
                    academicStatus == AcademicPlanStatus.currentlyStudying
                ? SemesterAcademicStatus.inProgress
                : SemesterAcademicStatus.upcoming,
          ),
        );

        if (tuitionPerSem > 0) {
          newFees.add(
            EducationFee(
              id: _nextId('fee'),
              educationPlanId: planId,
              semesterId: semId,
              academicYearNumber: yearNum,
              feeName: 'Tuition Fee - Semester $semNum',
              feeCategory: FeeCategory.tuition,
              amount: double.parse(tuitionPerSem.toStringAsFixed(2)),
              dueDate: due,
              isMandatory: true,
              isRecurring: true,
              notes: 'Auto-estimated from annual tuition',
            ),
          );
        }
      }
    }

    state = state.copyWith(
      plans: [plan, ...state.plans],
      semesters: [...state.semesters, ...newSemesters],
      fees: [...state.fees, ...newFees],
      selectedPlanId: planId,
    );

    _logActivity(
      planId: planId,
      title: 'Education plan created',
      subtitle: '${plan.courseName} for ${plan.studentName}',
    );
    return planId;
  }

  void updatePlan(EducationPlan updated) {
    state = state.copyWith(
      plans: [
        for (final p in state.plans)
          if (p.id == updated.id)
            updated.copyWith(
              annualFeeIncreasePercent: EducationProjectionCalculator.clampRate(
                updated.annualFeeIncreasePercent,
              ),
            )
          else
            p,
      ],
    );
    _logActivity(
      planId: updated.id,
      title: 'Plan details updated',
      subtitle: '${updated.courseName} (${updated.academicStatus.label})',
      color: const Color(0xFF0D5BD7),
    );
  }

  void updateAnnualIncrease(String planId, double ratePercent) {
    final clamped = EducationProjectionCalculator.clampRate(ratePercent);
    state = state.copyWith(
      plans: [
        for (final p in state.plans)
          if (p.id == planId)
            p.copyWith(annualFeeIncreasePercent: clamped)
          else
            p,
      ],
    );
  }

  void updateReminderPreference(String planId, ReminderLeadDays leadDays) {
    state = state.copyWith(
      plans: [
        for (final p in state.plans)
          if (p.id == planId) p.copyWith(reminderLeadDays: leadDays) else p,
      ],
    );
  }

  void deletePlan(String planId) {
    final remainingPlans = state.plans.where((p) => p.id != planId).toList();
    state = state.copyWith(
      plans: remainingPlans,
      semesters: state.semesters
          .where((s) => s.educationPlanId != planId)
          .toList(),
      fees: state.fees.where((f) => f.educationPlanId != planId).toList(),
      payments: state.payments
          .where((p) => p.educationPlanId != planId)
          .toList(),
      loans: state.loans.where((l) => l.educationPlanId != planId).toList(),
      disbursements: state.disbursements
          .where((d) => d.educationPlanId != planId)
          .toList(),
      fundings: state.fundings
          .where((f) => f.educationPlanId != planId)
          .toList(),
      activities: state.activities
          .where((a) => a.educationPlanId != planId)
          .toList(),
      selectedPlanId: remainingPlans.isEmpty
          ? null
          : (state.selectedPlanId == planId
                ? remainingPlans.first.id
                : state.selectedPlanId),
      clearSelectedPlan: remainingPlans.isEmpty,
    );
  }

  // ─── SEMESTERS CRUD ───────────────────────────────────────────────────────

  String? addSemester({
    required String planId,
    required int academicYearNumber,
    required String semesterName,
    required int semesterNumber,
    required DateTime startDate,
    required DateTime endDate,
    required DateTime feeDueDate,
    required SemesterAcademicStatus academicStatus,
  }) {
    final duplicateNumber = state.semesters.any(
      (s) =>
          s.educationPlanId == planId &&
          (s.semesterNumber == semesterNumber ||
              s.semesterName.trim().toLowerCase() ==
                  semesterName.trim().toLowerCase()),
    );
    if (duplicateNumber) {
      return 'A semester with that number or name already exists in this plan.';
    }

    final semId = _nextId('sem');
    final sem = EducationSemester(
      id: semId,
      educationPlanId: planId,
      academicYearNumber: academicYearNumber,
      academicYearLabel: 'Year $academicYearNumber',
      semesterNumber: semesterNumber,
      semesterName: semesterName.trim(),
      startDate: startDate,
      endDate: endDate,
      feeDueDate: feeDueDate,
      academicStatus: academicStatus,
    );
    state = state.copyWith(semesters: [...state.semesters, sem]);
    _logActivity(
      planId: planId,
      title: 'Semester added',
      subtitle: '${sem.semesterName} (${sem.academicYearLabel})',
    );
    return null;
  }

  String? updateSemester(EducationSemester updated) {
    final duplicate = state.semesters.any(
      (s) =>
          s.educationPlanId == updated.educationPlanId &&
          s.id != updated.id &&
          (s.semesterNumber == updated.semesterNumber ||
              s.semesterName.trim().toLowerCase() ==
                  updated.semesterName.trim().toLowerCase()),
    );
    if (duplicate) {
      return 'Another semester already uses this number or name in this plan.';
    }

    state = state.copyWith(
      semesters: [
        for (final s in state.semesters)
          if (s.id == updated.id) updated else s,
      ],
    );
    _logActivity(
      planId: updated.educationPlanId,
      title: 'Semester updated',
      subtitle: '${updated.semesterName} • ${updated.academicStatus.label}',
      color: const Color(0xFF0D5BD7),
    );
    return null;
  }

  void deleteSemester(String semesterId) {
    final removedFees = state.fees
        .where((f) => f.semesterId == semesterId)
        .map((f) => f.id)
        .toSet();
    final target = state.semesters.where((s) => s.id == semesterId).firstOrNull;
    state = state.copyWith(
      semesters: state.semesters.where((s) => s.id != semesterId).toList(),
      fees: state.fees.where((f) => f.semesterId != semesterId).toList(),
      payments: state.payments
          .where(
            (p) => p.semesterId != semesterId && !removedFees.contains(p.feeId),
          )
          .toList(),
      disbursements: [
        for (final d in state.disbursements)
          if (d.semesterId == semesterId)
            d.copyWith(clearSemester: true)
          else
            d,
      ],
    );
    if (target != null) {
      _logActivity(
        planId: target.educationPlanId,
        title: 'Semester removed',
        subtitle: target.semesterName,
        color: const Color(0xFFE74C3C),
      );
    }
  }

  // ─── FEES CRUD ────────────────────────────────────────────────────────────

  void addFee({
    required String planId,
    required String semesterId,
    required int academicYearNumber,
    required String feeName,
    required FeeCategory feeCategory,
    String customCategoryLabel = '',
    required double amount,
    DateTime? dueDate,
    bool isMandatory = true,
    bool isRecurring = false,
    String notes = '',
  }) {
    final fee = EducationFee(
      id: _nextId('fee'),
      educationPlanId: planId,
      semesterId: semesterId,
      academicYearNumber: academicYearNumber,
      feeName: feeName.trim(),
      feeCategory: feeCategory,
      customCategoryLabel: customCategoryLabel.trim(),
      amount: math.max(0.0, amount),
      dueDate: dueDate,
      isMandatory: isMandatory,
      isRecurring: isRecurring,
      notes: notes.trim(),
    );
    state = state.copyWith(fees: [...state.fees, fee]);
    _logActivity(
      planId: planId,
      title: 'Fee component added',
      subtitle: '${fee.feeName} (${formatEduInr(fee.amount)})',
    );
  }

  void updateFee(EducationFee updated) {
    state = state.copyWith(
      fees: [
        for (final f in state.fees)
          if (f.id == updated.id) updated else f,
      ],
    );
    _logActivity(
      planId: updated.educationPlanId,
      title: 'Fee component updated',
      subtitle: '${updated.feeName} (${formatEduInr(updated.amount)})',
      color: const Color(0xFF0D5BD7),
    );
  }

  void deleteFee(String feeId) {
    final target = state.fees.where((f) => f.id == feeId).firstOrNull;
    state = state.copyWith(
      fees: state.fees.where((f) => f.id != feeId).toList(),
      payments: state.payments.where((p) => p.feeId != feeId).toList(),
    );
    if (target != null) {
      _logActivity(
        planId: target.educationPlanId,
        title: 'Fee record removed',
        subtitle: target.feeName,
        color: const Color(0xFFE74C3C),
      );
    }
  }

  // ─── PAYMENTS CRUD ────────────────────────────────────────────────────────

  String? recordPayment({
    required EducationFee fee,
    required double amount,
    required DateTime paymentDate,
    required PaymentMethodType paymentMethod,
    String referenceNumber = '',
    EducationPaymentRecordStatus status =
        EducationPaymentRecordStatus.confirmed,
    bool allowOverpaymentCredit = false,
    String notes = '',
  }) {
    final remaining = EducationPaymentCalculator.remainingAmount(
      fee,
      state.payments,
    );
    if (status == EducationPaymentRecordStatus.confirmed) {
      final err = EducationPaymentCalculator.validatePayment(
        amount: amount,
        remaining: remaining,
        allowOverpaymentCredit: allowOverpaymentCredit,
      );
      if (err != null) return err;
    } else if (!amount.isFinite || amount <= 0) {
      return 'Payment amount must be greater than zero.';
    }

    final refClean = referenceNumber.trim();
    if (refClean.isNotEmpty) {
      final duplicateRef = state.payments.any(
        (p) =>
            p.educationPlanId == fee.educationPlanId &&
            p.status != EducationPaymentRecordStatus.cancelled &&
            p.referenceNumber.trim().toLowerCase() == refClean.toLowerCase(),
      );
      if (duplicateRef) {
        return 'Reference number "$refClean" is already recorded in this plan.';
      }
    }

    final payment = EducationPayment(
      id: _nextId('pay'),
      educationPlanId: fee.educationPlanId,
      feeId: fee.id,
      semesterId: fee.semesterId,
      amount: amount,
      paymentDate: paymentDate,
      paymentMethod: paymentMethod,
      referenceNumber: refClean,
      status: status,
      allowOverpaymentCredit: allowOverpaymentCredit,
      notes: notes.trim(),
    );

    state = state.copyWith(payments: [payment, ...state.payments]);
    _logActivity(
      planId: fee.educationPlanId,
      title: 'Manual payment entry (${status.label})',
      subtitle: '${fee.feeName} • ${formatEduInr(amount)}',
      color: status == EducationPaymentRecordStatus.confirmed
          ? const Color(0xFF059669)
          : const Color(0xFFD97706),
    );
    return null;
  }

  String? updatePayment({
    required EducationFee fee,
    required EducationPayment updated,
  }) {
    if (!updated.amount.isFinite || updated.amount <= 0) {
      return 'Payment amount must be greater than zero.';
    }
    if (updated.status == EducationPaymentRecordStatus.confirmed) {
      final otherPayments = state.payments
          .where((p) => p.id != updated.id)
          .toList();
      final rem = EducationPaymentCalculator.remainingAmount(
        fee,
        otherPayments,
      );
      final err = EducationPaymentCalculator.validatePayment(
        amount: updated.amount,
        remaining: rem,
        allowOverpaymentCredit: updated.allowOverpaymentCredit,
      );
      if (err != null) return err;
    }

    final refClean = updated.referenceNumber.trim();
    if (refClean.isNotEmpty) {
      final duplicateRef = state.payments.any(
        (p) =>
            p.id != updated.id &&
            p.educationPlanId == fee.educationPlanId &&
            p.status != EducationPaymentRecordStatus.cancelled &&
            p.referenceNumber.trim().toLowerCase() == refClean.toLowerCase(),
      );
      if (duplicateRef) {
        return 'Reference number "$refClean" is already used by another entry.';
      }
    }

    state = state.copyWith(
      payments: [
        for (final p in state.payments)
          if (p.id == updated.id) updated else p,
      ],
    );
    return null;
  }

  void cancelPayment(String paymentId) {
    final target = state.payments.where((p) => p.id == paymentId).firstOrNull;
    state = state.copyWith(
      payments: [
        for (final p in state.payments)
          if (p.id == paymentId)
            p.copyWith(status: EducationPaymentRecordStatus.cancelled)
          else
            p,
      ],
    );
    if (target != null) {
      _logActivity(
        planId: target.educationPlanId,
        title: 'Payment entry cancelled',
        subtitle: formatEduInr(target.amount),
        color: const Color(0xFFE74C3C),
      );
    }
  }

  // ─── LOANS & DISBURSEMENTS ────────────────────────────────────────────────

  void addLoan({
    required String planId,
    required String lenderName,
    required String loanReference,
    required double approvedAmount,
    required DateTime approvalDate,
    double? interestRate,
    String notes = '',
  }) {
    final loan = EducationLoan(
      id: _nextId('loan'),
      educationPlanId: planId,
      lenderName: lenderName.trim(),
      loanReference: loanReference.trim(),
      approvedAmount: math.max(0.0, approvedAmount),
      approvalDate: approvalDate,
      interestRate: interestRate,
      notes: notes.trim(),
    );
    state = state.copyWith(loans: [...state.loans, loan]);
    _logActivity(
      planId: planId,
      title: 'Education loan added',
      subtitle: '${loan.lenderName} • ${formatEduInr(loan.approvedAmount)}',
      color: const Color(0xFF0D5BD7),
    );
  }

  void updateLoan(EducationLoan updated) {
    state = state.copyWith(
      loans: [
        for (final l in state.loans)
          if (l.id == updated.id) updated else l,
      ],
    );
  }

  void deleteLoan(String loanId) {
    state = state.copyWith(
      loans: state.loans.where((l) => l.id != loanId).toList(),
      disbursements: state.disbursements
          .where((d) => d.loanId != loanId)
          .toList(),
    );
  }

  void addDisbursement({
    required String planId,
    required String loanId,
    String? semesterId,
    required String disbursementName,
    required double amount,
    required DateTime expectedDate,
    DateTime? receivedDate,
    required DisbursementStatus status,
    FeeCategory? feeCategory,
    String referenceNumber = '',
  }) {
    final d = LoanDisbursement(
      id: _nextId('disb'),
      educationPlanId: planId,
      loanId: loanId,
      semesterId: semesterId,
      disbursementName: disbursementName.trim(),
      amount: math.max(0.0, amount),
      expectedDate: expectedDate,
      receivedDate: receivedDate,
      status: status,
      feeCategory: feeCategory,
      referenceNumber: referenceNumber.trim(),
    );
    state = state.copyWith(disbursements: [...state.disbursements, d]);
    _logActivity(
      planId: planId,
      title: 'Loan disbursement (${status.label})',
      subtitle: '${d.disbursementName} • ${formatEduInr(d.amount)}',
      color: const Color(0xFF0D5BD7),
    );
  }

  void updateDisbursement(LoanDisbursement updated) {
    state = state.copyWith(
      disbursements: [
        for (final d in state.disbursements)
          if (d.id == updated.id) updated else d,
      ],
    );
  }

  void deleteDisbursement(String id) {
    state = state.copyWith(
      disbursements: state.disbursements.where((d) => d.id != id).toList(),
    );
  }

  // ─── SCHOLARSHIPS & FUNDING ───────────────────────────────────────────────

  void addFunding({
    required String planId,
    required String fundingName,
    required FundingSourceType fundingType,
    required double approvedAmount,
    double expectedAmount = 0.0,
    double receivedAmount = 0.0,
    DateTime? approvalDate,
    DateTime? expectedReleaseDate,
    DateTime? actualReceiptDate,
    int academicYearNumber = 1,
    String? semesterId,
    required FundingStatus status,
    String notes = '',
  }) {
    final f = EducationFunding(
      id: _nextId('fund'),
      educationPlanId: planId,
      fundingName: fundingName.trim(),
      fundingType: fundingType,
      approvedAmount: math.max(0.0, approvedAmount),
      expectedAmount: math.max(0.0, expectedAmount),
      receivedAmount: math.max(0.0, receivedAmount),
      approvalDate: approvalDate,
      expectedReleaseDate: expectedReleaseDate,
      actualReceiptDate: actualReceiptDate,
      academicYearNumber: academicYearNumber,
      semesterId: semesterId,
      status: status,
      notes: notes.trim(),
    );
    state = state.copyWith(fundings: [...state.fundings, f]);
    _logActivity(
      planId: planId,
      title: 'Funding source recorded (${status.label})',
      subtitle: '${f.fundingName} • ${f.fundingType.label}',
      color: const Color(0xFF7B61FF),
    );
  }

  void updateFunding(EducationFunding updated) {
    state = state.copyWith(
      fundings: [
        for (final f in state.fundings)
          if (f.id == updated.id) updated else f,
      ],
    );
  }

  void deleteFunding(String fundingId) {
    state = state.copyWith(
      fundings: state.fundings.where((f) => f.id != fundingId).toList(),
    );
  }
}

final educationPlannerProvider =
    StateNotifierProvider<EducationPlannerNotifier, EducationPlannerState>((
      ref,
    ) {
      return EducationPlannerNotifier();
    });
