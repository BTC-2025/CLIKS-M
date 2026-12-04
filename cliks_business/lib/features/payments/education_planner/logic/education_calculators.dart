import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/education_planner_models.dart';

/// Formats an INR amount safely using Indian comma grouping (`₹1,50,000`).
String formatEduInr(double value) {
  if (!value.isFinite) return '₹0';
  final rounded = value.abs().round();
  final sign = value < 0 ? '-' : '';
  final s = rounded.toString();
  if (s.length <= 3) return '$sign₹$s';
  final lastThree = s.substring(s.length - 3);
  final rest = s.substring(0, s.length - 3);
  final buf = StringBuffer();
  for (int i = 0; i < rest.length; i++) {
    final posFromRight = rest.length - i;
    buf.write(rest[i]);
    if (posFromRight > 1 && posFromRight % 2 == 1) {
      buf.write(',');
    }
  }
  return '$sign₹${buf.toString()},$lastThree';
}

/// Compact INR label for tight chart axes (`₹75k`, `₹1.5L`, `₹1.2Cr`).
String formatCompactEduInr(double value) {
  if (!value.isFinite || value == 0) return '₹0';
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 10000000) {
    return '$sign₹${(abs / 10000000).toStringAsFixed(1)}Cr';
  }
  if (abs >= 100000) {
    final l = abs / 100000;
    return '$sign₹${l == l.roundToDouble() ? l.toStringAsFixed(0) : l.toStringAsFixed(1)}L';
  }
  if (abs >= 1000) {
    final k = abs / 1000;
    return '$sign₹${k == k.roundToDouble() ? k.toStringAsFixed(0) : k.toStringAsFixed(1)}k';
  }
  return formatEduInr(value);
}

String formatEduDate(DateTime? date) {
  if (date == null) return 'Not set';
  final dd = date.day.toString().padLeft(2, '0');
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '$dd ${months[date.month - 1]} ${date.year}';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class FeeObligationSummary {
  final EducationFee fee;
  final EducationSemester? semester;
  final double confirmedPaid;
  final double pendingAmount;
  final double remainingAmount;
  final double overpaymentCredit;
  final FeePaymentStatus status;
  final List<EducationPayment> history;

  const FeeObligationSummary({
    required this.fee,
    required this.semester,
    required this.confirmedPaid,
    required this.pendingAmount,
    required this.remainingAmount,
    required this.overpaymentCredit,
    required this.status,
    required this.history,
  });
}

class EducationPaymentCalculator {
  EducationPaymentCalculator._();

  static double confirmedPaidForFee(
    String feeId,
    List<EducationPayment> payments,
  ) {
    double sum = 0.0;
    for (final p in payments) {
      if (p.feeId == feeId &&
          p.status == EducationPaymentRecordStatus.confirmed) {
        if (p.amount.isFinite && p.amount > 0) {
          sum += p.amount;
        }
      }
    }
    return sum;
  }

  static double pendingForFee(String feeId, List<EducationPayment> payments) {
    double sum = 0.0;
    for (final p in payments) {
      if (p.feeId == feeId &&
          p.status == EducationPaymentRecordStatus.pending) {
        if (p.amount.isFinite && p.amount > 0) {
          sum += p.amount;
        }
      }
    }
    return sum;
  }

  static double remainingAmount(
    EducationFee fee,
    List<EducationPayment> payments,
  ) {
    if (fee.isCancelled) return 0.0;
    final paid = confirmedPaidForFee(fee.id, payments);
    final diff = fee.amount - paid;
    return diff > 0 ? diff : 0.0;
  }

  static double overpaymentCredit(
    EducationFee fee,
    List<EducationPayment> payments,
  ) {
    if (fee.isCancelled) return 0.0;
    final paid = confirmedPaidForFee(fee.id, payments);
    final excess = paid - fee.amount;
    return excess > 0 ? excess : 0.0;
  }

  static FeePaymentStatus deriveStatus({
    required EducationFee fee,
    required List<EducationPayment> payments,
    required DateTime now,
  }) {
    if (fee.isCancelled) return FeePaymentStatus.cancelled;
    final paid = confirmedPaidForFee(fee.id, payments);

    if (fee.amount <= 0 || paid >= fee.amount) {
      return FeePaymentStatus.paid;
    }

    if (paid > 0 && paid < fee.amount) {
      return FeePaymentStatus.partiallyPaid;
    }

    final due = fee.dueDate;
    if (due == null) {
      return FeePaymentStatus.planned;
    }

    final today = dateOnly(now);
    final dueDay = dateOnly(due);
    if (dueDay.isBefore(today)) {
      return FeePaymentStatus.overdue;
    }
    final daysUntilDue = dueDay.difference(today).inDays;
    if (daysUntilDue <= 7) {
      return FeePaymentStatus.due;
    }
    return FeePaymentStatus.upcoming;
  }

  static FeeObligationSummary summarizeFee({
    required EducationFee fee,
    EducationSemester? semester,
    required List<EducationPayment> payments,
    required DateTime now,
  }) {
    final matchingHistory = payments.where((p) => p.feeId == fee.id).toList()
      ..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

    final paid = confirmedPaidForFee(fee.id, matchingHistory);
    final pending = pendingForFee(fee.id, matchingHistory);
    final rem = fee.isCancelled ? 0.0 : math.max(0.0, fee.amount - paid);
    final credit = fee.isCancelled ? 0.0 : math.max(0.0, paid - fee.amount);

    return FeeObligationSummary(
      fee: fee,
      semester: semester,
      confirmedPaid: paid,
      pendingAmount: pending,
      remainingAmount: rem,
      overpaymentCredit: credit,
      status: deriveStatus(fee: fee, payments: matchingHistory, now: now),
      history: matchingHistory,
    );
  }

  /// Validates a candidate payment amount against remaining fee obligations.
  static String? validatePayment({
    required double amount,
    required double remaining,
    bool allowOverpaymentCredit = false,
  }) {
    if (!amount.isFinite || amount <= 0) {
      return 'Payment amount must be greater than zero.';
    }
    if (!allowOverpaymentCredit && amount > remaining) {
      return 'Payment exceeds remaining outstanding (${formatEduInr(remaining)}). Check overpayment credit to record excess.';
    }
    return null;
  }
}

class SemesterFinancialSummary {
  final EducationSemester semester;
  final double tuitionTotal;
  final double otherFeesTotal;
  final double totalFees;
  final double paidAmount;
  final double outstandingAmount;
  final FeePaymentStatus paymentStatus;

  const SemesterFinancialSummary({
    required this.semester,
    required this.tuitionTotal,
    required this.otherFeesTotal,
    required this.totalFees,
    required this.paidAmount,
    required this.outstandingAmount,
    required this.paymentStatus,
  });
}

class SemesterFeeCalculator {
  SemesterFeeCalculator._();

  static SemesterFinancialSummary summarizeSemester({
    required EducationSemester semester,
    required List<EducationFee> allPlanFees,
    required List<EducationPayment> allPlanPayments,
    required DateTime now,
  }) {
    final semFees = allPlanFees
        .where((f) => f.semesterId == semester.id && !f.isCancelled)
        .toList();

    double tuition = 0.0;
    double other = 0.0;
    double paid = 0.0;
    double outstanding = 0.0;
    bool hasOverdue = false;
    bool hasDue = false;
    bool hasPartial = false;

    for (final f in semFees) {
      if (f.feeCategory == FeeCategory.tuition) {
        tuition += f.amount;
      } else {
        other += f.amount;
      }
      final summary = EducationPaymentCalculator.summarizeFee(
        fee: f,
        semester: semester,
        payments: allPlanPayments,
        now: now,
      );
      paid += math.min(summary.confirmedPaid, f.amount);
      outstanding += summary.remainingAmount;
      if (summary.status == FeePaymentStatus.overdue) hasOverdue = true;
      if (summary.status == FeePaymentStatus.due) hasDue = true;
      if (summary.status == FeePaymentStatus.partiallyPaid) hasPartial = true;
    }

    final total = tuition + other;
    final FeePaymentStatus status;
    if (semFees.isEmpty) {
      status = FeePaymentStatus.planned;
    } else if (outstanding <= 0 && total >= 0) {
      status = FeePaymentStatus.paid;
    } else if (hasOverdue) {
      status = FeePaymentStatus.overdue;
    } else if (hasPartial) {
      status = FeePaymentStatus.partiallyPaid;
    } else if (hasDue) {
      status = FeePaymentStatus.due;
    } else {
      status = FeePaymentStatus.upcoming;
    }

    return SemesterFinancialSummary(
      semester: semester,
      tuitionTotal: tuition,
      otherFeesTotal: other,
      totalFees: total,
      paidAmount: paid,
      outstandingAmount: outstanding,
      paymentStatus: status,
    );
  }

  static List<SemesterFinancialSummary> summarizeAll({
    required List<EducationSemester> semesters,
    required List<EducationFee> allPlanFees,
    required List<EducationPayment> allPlanPayments,
    required DateTime now,
  }) {
    final sorted = [...semesters]
      ..sort((a, b) => a.semesterNumber.compareTo(b.semesterNumber));
    return sorted
        .map(
          (s) => summarizeSemester(
            semester: s,
            allPlanFees: allPlanFees,
            allPlanPayments: allPlanPayments,
            now: now,
          ),
        )
        .toList();
  }
}

class LoanDisbursementSummary {
  final double approvedLoanAmount;
  final double totalReceived;
  final double plannedFutureDisbursements;
  final double delayedDisbursements;
  final double remainingApprovedAmount;

  const LoanDisbursementSummary({
    required this.approvedLoanAmount,
    required this.totalReceived,
    required this.plannedFutureDisbursements,
    required this.delayedDisbursements,
    required this.remainingApprovedAmount,
  });
}

class LoanDisbursementCalculator {
  LoanDisbursementCalculator._();

  static LoanDisbursementSummary calculate({
    required List<EducationLoan> loans,
    required List<LoanDisbursement> disbursements,
  }) {
    final approved = loans.fold<double>(
      0.0,
      (sum, l) =>
          sum +
          (l.approvedAmount.isFinite ? math.max(0.0, l.approvedAmount) : 0.0),
    );

    double received = 0.0;
    double futurePlanned = 0.0;
    double delayed = 0.0;

    for (final d in disbursements) {
      if (!d.amount.isFinite || d.amount <= 0) continue;
      switch (d.status) {
        case DisbursementStatus.received:
          received += d.amount;
          break;
        case DisbursementStatus.planned:
        case DisbursementStatus.expected:
          futurePlanned += d.amount;
          break;
        case DisbursementStatus.delayed:
          delayed += d.amount;
          break;
        case DisbursementStatus.cancelled:
          break;
      }
    }

    final remaining = math.max(0.0, approved - received);

    return LoanDisbursementSummary(
      approvedLoanAmount: approved,
      totalReceived: received,
      plannedFutureDisbursements: futurePlanned,
      delayedDisbursements: delayed,
      remainingApprovedAmount: remaining,
    );
  }
}

class FundingSourceSummary {
  final double totalApproved;
  final double totalConfirmedReceived;
  final double expectedRemaining;
  final double scholarshipsReceived;
  final double familyContributionReceived;
  final double personalSavingsReceived;
  final double otherConfirmedReceived;

  const FundingSourceSummary({
    required this.totalApproved,
    required this.totalConfirmedReceived,
    required this.expectedRemaining,
    required this.scholarshipsReceived,
    required this.familyContributionReceived,
    required this.personalSavingsReceived,
    required this.otherConfirmedReceived,
  });
}

class EducationFundingCalculator {
  EducationFundingCalculator._();

  static double confirmedReceivedForRecord(EducationFunding f) {
    if (f.status == FundingStatus.rejected ||
        f.status == FundingStatus.cancelled ||
        f.status == FundingStatus.applied ||
        f.status == FundingStatus.underReview) {
      return 0.0;
    }
    if (f.receivedAmount > 0) {
      return math.max(0.0, f.receivedAmount);
    }
    if (f.status == FundingStatus.received) {
      return math.max(0.0, f.approvedAmount);
    }
    return 0.0;
  }

  static double expectedRemainingForRecord(EducationFunding f) {
    if (f.status == FundingStatus.rejected ||
        f.status == FundingStatus.cancelled ||
        f.status == FundingStatus.received) {
      return 0.0;
    }
    if (f.status == FundingStatus.applied ||
        f.status == FundingStatus.underReview) {
      return math.max(
        0.0,
        f.expectedAmount > 0 ? f.expectedAmount : f.approvedAmount,
      );
    }
    final rec = confirmedReceivedForRecord(f);
    final base = f.approvedAmount > 0 ? f.approvedAmount : f.expectedAmount;
    return math.max(0.0, base - rec);
  }

  static FundingSourceSummary calculate(List<EducationFunding> fundings) {
    double approved = 0.0;
    double received = 0.0;
    double expected = 0.0;
    double scholarships = 0.0;
    double family = 0.0;
    double savings = 0.0;
    double other = 0.0;

    for (final f in fundings) {
      if (f.status == FundingStatus.rejected ||
          f.status == FundingStatus.cancelled) {
        continue;
      }

      if (f.status == FundingStatus.approved ||
          f.status == FundingStatus.expected ||
          f.status == FundingStatus.received) {
        approved += math.max(0.0, f.approvedAmount);
      }

      final rec = confirmedReceivedForRecord(f);
      final exp = expectedRemainingForRecord(f);

      received += rec;
      expected += exp;

      if (f.fundingType.isScholarshipOrGrant) {
        scholarships += rec;
      } else if (f.fundingType == FundingSourceType.familyContribution) {
        family += rec;
      } else if (f.fundingType == FundingSourceType.personalSavings) {
        savings += rec;
      } else {
        other += rec;
      }
    }

    return FundingSourceSummary(
      totalApproved: approved,
      totalConfirmedReceived: received,
      expectedRemaining: expected,
      scholarshipsReceived: scholarships,
      familyContributionReceived: family,
      personalSavingsReceived: savings,
      otherConfirmedReceived: other,
    );
  }
}

class EducationProjectionCalculator {
  EducationProjectionCalculator._();

  static double clampRate(double ratePercent) {
    if (!ratePercent.isFinite) return 0.0;
    return ratePercent.clamp(0.0, 15.0);
  }

  /// Applies annual compound escalation ONLY to recurring fees, leaving one-time fees unescalated.
  static double projectedFeeAmount(
    EducationFee fee,
    double annualIncreasePercent,
  ) {
    if (fee.isCancelled) return 0.0;
    if (!fee.isRecurring) return math.max(0.0, fee.amount);
    final rate = clampRate(annualIncreasePercent) / 100.0;
    final yearOffset = math.max(0, fee.academicYearNumber - 1);
    return math.max(0.0, fee.amount) * math.pow(1.0 + rate, yearOffset);
  }

  /// Generates future annual fee estimates (`Year 1 .. Year N`) starting at [baseAnnualFee].
  static List<double> projectAnnualSeries({
    required double baseAnnualFee,
    required double annualIncreasePercent,
    required int years,
  }) {
    if (years <= 0 || !baseAnnualFee.isFinite) return const [];
    final rate = clampRate(annualIncreasePercent) / 100.0;
    return List<double>.generate(years, (index) {
      return math.max(0.0, baseAnnualFee) * math.pow(1.0 + rate, index);
    });
  }
}

class CostCategorySlice {
  final String label;
  final double amount;
  final double percentage;
  final Color color;

  const CostCategorySlice({
    required this.label,
    required this.amount,
    required this.percentage,
    required this.color,
  });
}

class AcademicYearOverviewRow {
  final int academicYearNumber;
  final double plannedFees;
  final double projectedFees;
  final double confirmedPaid;
  final double outstandingFees;
  final double upcomingDueAmount;
  final double confirmedFunding;
  final double expectedFunding;

  const AcademicYearOverviewRow({
    required this.academicYearNumber,
    required this.plannedFees,
    required this.projectedFees,
    required this.confirmedPaid,
    required this.outstandingFees,
    required this.upcomingDueAmount,
    required this.confirmedFunding,
    required this.expectedFunding,
  });
}

class PlanCostSnapshot {
  final EducationPlan plan;
  final double totalPlannedCourseCost;
  final double projectedCourseCost;
  final double escalationImpact;
  final double totalFeesPaid;
  final double totalOverpaymentCredit;
  final double outstandingCourseCost;
  final double upcoming30DaysAmount;
  final int upcoming30DaysCount;
  final int overdueCount;
  final double overdueAmount;
  final double confirmedAvailableFunding;
  final double expectedFutureFunding;
  final double estimatedFundingGap;
  final double fundingSurplus;
  final int completedSemesters;
  final int totalSemesters;
  final double completionPercentage;
  final LoanDisbursementSummary loanSummary;
  final FundingSourceSummary fundingSummary;
  final List<SemesterFinancialSummary> semesterSummaries;
  final List<AcademicYearOverviewRow> academicYearRows;
  final List<CostCategorySlice> categorySlices;
  final List<FeeObligationSummary> feeObligations;

  const PlanCostSnapshot({
    required this.plan,
    required this.totalPlannedCourseCost,
    required this.projectedCourseCost,
    required this.escalationImpact,
    required this.totalFeesPaid,
    required this.totalOverpaymentCredit,
    required this.outstandingCourseCost,
    required this.upcoming30DaysAmount,
    required this.upcoming30DaysCount,
    required this.overdueCount,
    required this.overdueAmount,
    required this.confirmedAvailableFunding,
    required this.expectedFutureFunding,
    required this.estimatedFundingGap,
    required this.fundingSurplus,
    required this.completedSemesters,
    required this.totalSemesters,
    required this.completionPercentage,
    required this.loanSummary,
    required this.fundingSummary,
    required this.semesterSummaries,
    required this.academicYearRows,
    required this.categorySlices,
    required this.feeObligations,
  });
}

class GlobalEducationSummary {
  final int planCount;
  final double totalPlannedCourseCost;
  final double totalPaid;
  final double totalOutstanding;
  final double totalUpcoming30Days;
  final double totalConfirmedFunding;
  final double totalExpectedFunding;

  const GlobalEducationSummary({
    required this.planCount,
    required this.totalPlannedCourseCost,
    required this.totalPaid,
    required this.totalOutstanding,
    required this.totalUpcoming30Days,
    required this.totalConfirmedFunding,
    required this.totalExpectedFunding,
  });
}

class EducationCourseCostCalculator {
  EducationCourseCostCalculator._();

  static const Map<String, Color> _chartPalette = {
    'Tuition': Color(0xFF0F5B2E),
    'Hostel': Color(0xFF2563EB),
    'Examination': Color(0xFFD97706),
    'Transport': Color(0xFF0D9488),
    'Books & Materials': Color(0xFF7C3AED),
    'Other Fees': Color(0xFF64748B),
  };

  static String _doughnutGroupFor(EducationFee fee) {
    switch (fee.feeCategory) {
      case FeeCategory.tuition:
        return 'Tuition';
      case FeeCategory.hostel:
        return 'Hostel';
      case FeeCategory.examination:
        return 'Examination';
      case FeeCategory.transport:
        return 'Transport';
      case FeeCategory.books:
        return 'Books & Materials';
      case FeeCategory.admission:
      case FeeCategory.registration:
      case FeeCategory.library:
      case FeeCategory.laboratory:
      case FeeCategory.development:
      case FeeCategory.uniformEquipment:
      case FeeCategory.other:
        return 'Other Fees';
    }
  }

  static PlanCostSnapshot calculatePlan({
    required EducationPlan plan,
    required List<EducationSemester> allSemesters,
    required List<EducationFee> allFees,
    required List<EducationPayment> allPayments,
    required List<EducationLoan> allLoans,
    required List<LoanDisbursement> allDisbursements,
    required List<EducationFunding> allFundings,
    required DateTime now,
  }) {
    final planSemesters =
        allSemesters.where((s) => s.educationPlanId == plan.id).toList()
          ..sort((a, b) => a.semesterNumber.compareTo(b.semesterNumber));

    final semesterById = {for (final s in planSemesters) s.id: s};

    final planFees = allFees
        .where((f) => f.educationPlanId == plan.id)
        .toList();
    final planPayments = allPayments
        .where((p) => p.educationPlanId == plan.id)
        .toList();
    final planLoans = allLoans
        .where((l) => l.educationPlanId == plan.id)
        .toList();
    final planDisbursements = allDisbursements
        .where((d) => d.educationPlanId == plan.id)
        .toList();
    final planFundings = allFundings
        .where((f) => f.educationPlanId == plan.id)
        .toList();

    final feeObligations = <FeeObligationSummary>[];
    double plannedTotal = 0.0;
    double projectedTotal = 0.0;
    double totalPaidApplied = 0.0;
    double totalOverpaymentCredit = 0.0;
    double upcoming30 = 0.0;
    int upcoming30Count = 0;
    double overdueTotal = 0.0;
    int overdueCount = 0;

    final groupTotals = <String, double>{
      'Tuition': 0.0,
      'Hostel': 0.0,
      'Examination': 0.0,
      'Transport': 0.0,
      'Books & Materials': 0.0,
      'Other Fees': 0.0,
    };

    final today = dateOnly(now);
    final windowEnd = today.add(const Duration(days: 30));

    for (final fee in planFees) {
      final sem = semesterById[fee.semesterId];
      final summary = EducationPaymentCalculator.summarizeFee(
        fee: fee,
        semester: sem,
        payments: planPayments,
        now: now,
      );
      feeObligations.add(summary);

      if (fee.isCancelled) continue;

      plannedTotal += fee.amount;
      projectedTotal += EducationProjectionCalculator.projectedFeeAmount(
        fee,
        plan.annualFeeIncreasePercent,
      );
      totalPaidApplied += math.min(summary.confirmedPaid, fee.amount);
      totalOverpaymentCredit += summary.overpaymentCredit;

      final group = _doughnutGroupFor(fee);
      groupTotals[group] = (groupTotals[group] ?? 0.0) + fee.amount;

      if (summary.remainingAmount > 0 && fee.dueDate != null) {
        final dueDay = dateOnly(fee.dueDate!);
        if (dueDay.isBefore(today)) {
          overdueCount++;
          overdueTotal += summary.remainingAmount;
        } else if (!dueDay.isAfter(windowEnd)) {
          upcoming30Count++;
          upcoming30 += summary.remainingAmount;
        }
      }
    }

    final outstanding = math.max(0.0, plannedTotal - totalPaidApplied);
    final loanSummary = LoanDisbursementCalculator.calculate(
      loans: planLoans,
      disbursements: planDisbursements,
    );
    final fundingSummary = EducationFundingCalculator.calculate(planFundings);

    final confirmedAvailableFunding =
        loanSummary.totalReceived + fundingSummary.totalConfirmedReceived;
    final expectedFutureFunding =
        loanSummary.plannedFutureDisbursements +
        fundingSummary.expectedRemaining;

    final estimatedGap = math.max(0.0, outstanding - confirmedAvailableFunding);
    final fundingSurplus = math.max(
      0.0,
      confirmedAvailableFunding - outstanding,
    );

    final completedSemesters = planSemesters
        .where((s) => s.academicStatus == SemesterAcademicStatus.completed)
        .length;
    final totalSemCount = math.max(plan.totalSemesters, planSemesters.length);
    final completionPct = totalSemCount <= 0
        ? 0.0
        : (completedSemesters / totalSemCount * 100.0).clamp(0.0, 100.0);

    final semesterSummaries = SemesterFeeCalculator.summarizeAll(
      semesters: planSemesters,
      allPlanFees: planFees,
      allPlanPayments: planPayments,
      now: now,
    );

    // Academic Year Overview rows
    final yearNumbers = <int>{
      ...planSemesters.map((s) => s.academicYearNumber),
      ...planFees.map((f) => f.academicYearNumber),
      ...planFundings.map((f) => f.academicYearNumber),
    }.where((y) => y > 0).toList()..sort();

    final yearRows = yearNumbers.map((yr) {
      double yrPlanned = 0.0;
      double yrProjected = 0.0;
      double yrPaid = 0.0;
      double yrOutstanding = 0.0;
      double yrUpcoming = 0.0;

      for (final ob in feeObligations) {
        if (ob.fee.isCancelled || ob.fee.academicYearNumber != yr) continue;
        yrPlanned += ob.fee.amount;
        yrProjected += EducationProjectionCalculator.projectedFeeAmount(
          ob.fee,
          plan.annualFeeIncreasePercent,
        );
        yrPaid += math.min(ob.confirmedPaid, ob.fee.amount);
        yrOutstanding += ob.remainingAmount;
        if (ob.remainingAmount > 0 && ob.fee.dueDate != null) {
          final d = dateOnly(ob.fee.dueDate!);
          if (!d.isBefore(today) && !d.isAfter(windowEnd)) {
            yrUpcoming += ob.remainingAmount;
          }
        }
      }

      double yrConfirmedFunding = 0.0;
      double yrExpectedFunding = 0.0;
      for (final f in planFundings) {
        if (f.academicYearNumber != yr) continue;
        yrConfirmedFunding +=
            EducationFundingCalculator.confirmedReceivedForRecord(f);
        yrExpectedFunding +=
            EducationFundingCalculator.expectedRemainingForRecord(f);
      }
      for (final d in planDisbursements) {
        final sem = d.semesterId == null ? null : semesterById[d.semesterId!];
        final disbYear = sem?.academicYearNumber ?? 1;
        if (disbYear != yr) continue;
        if (d.status == DisbursementStatus.received) {
          yrConfirmedFunding += d.amount;
        } else if (d.status == DisbursementStatus.planned ||
            d.status == DisbursementStatus.expected) {
          yrExpectedFunding += d.amount;
        }
      }

      return AcademicYearOverviewRow(
        academicYearNumber: yr,
        plannedFees: yrPlanned,
        projectedFees: yrProjected,
        confirmedPaid: yrPaid,
        outstandingFees: yrOutstanding,
        upcomingDueAmount: yrUpcoming,
        confirmedFunding: yrConfirmedFunding,
        expectedFunding: yrExpectedFunding,
      );
    }).toList();

    final slices = groupTotals.entries
        .where((e) => e.value > 0)
        .map(
          (e) => CostCategorySlice(
            label: e.key,
            amount: e.value,
            percentage: plannedTotal > 0
                ? (e.value / plannedTotal) * 100.0
                : 0.0,
            color: _chartPalette[e.key] ?? const Color(0xFF64748B),
          ),
        )
        .toList();

    return PlanCostSnapshot(
      plan: plan,
      totalPlannedCourseCost: plannedTotal,
      projectedCourseCost: projectedTotal,
      escalationImpact: math.max(0.0, projectedTotal - plannedTotal),
      totalFeesPaid: totalPaidApplied,
      totalOverpaymentCredit: totalOverpaymentCredit,
      outstandingCourseCost: outstanding,
      upcoming30DaysAmount: upcoming30,
      upcoming30DaysCount: upcoming30Count,
      overdueCount: overdueCount,
      overdueAmount: overdueTotal,
      confirmedAvailableFunding: confirmedAvailableFunding,
      expectedFutureFunding: expectedFutureFunding,
      estimatedFundingGap: estimatedGap,
      fundingSurplus: fundingSurplus,
      completedSemesters: completedSemesters,
      totalSemesters: totalSemCount,
      completionPercentage: completionPct,
      loanSummary: loanSummary,
      fundingSummary: fundingSummary,
      semesterSummaries: semesterSummaries,
      academicYearRows: yearRows,
      categorySlices: slices,
      feeObligations: feeObligations,
    );
  }

  static GlobalEducationSummary calculateGlobal({
    required EducationPlannerState state,
    required DateTime now,
  }) {
    double planned = 0.0;
    double paid = 0.0;
    double outstanding = 0.0;
    double upcoming30 = 0.0;
    double confirmedFunding = 0.0;
    double expectedFunding = 0.0;

    for (final plan in state.plans) {
      final snap = calculatePlan(
        plan: plan,
        allSemesters: state.semesters,
        allFees: state.fees,
        allPayments: state.payments,
        allLoans: state.loans,
        allDisbursements: state.disbursements,
        allFundings: state.fundings,
        now: now,
      );
      planned += snap.totalPlannedCourseCost;
      paid += snap.totalFeesPaid;
      outstanding += snap.outstandingCourseCost;
      upcoming30 += snap.upcoming30DaysAmount;
      confirmedFunding += snap.confirmedAvailableFunding;
      expectedFunding += snap.expectedFutureFunding;
    }

    return GlobalEducationSummary(
      planCount: state.plans.length,
      totalPlannedCourseCost: planned,
      totalPaid: paid,
      totalOutstanding: outstanding,
      totalUpcoming30Days: upcoming30,
      totalConfirmedFunding: confirmedFunding,
      totalExpectedFunding: expectedFunding,
    );
  }
}

class EducationExpiryAndDueDateCalculator {
  EducationExpiryAndDueDateCalculator._();

  static List<FeeObligationSummary> filterObligations({
    required List<FeeObligationSummary> obligations,
    String query = '',
    FeePaymentStatus? statusFilter,
    String? semesterIdFilter,
    EducationDateFilter dateFilter = EducationDateFilter.all,
    DateTimeRange? customRange,
    int? currentAcademicYearNumber,
    required DateTime now,
  }) {
    final q = query.trim().toLowerCase();
    final today = dateOnly(now);

    final filtered = obligations.where((ob) {
      if (statusFilter != null && ob.status != statusFilter) return false;
      if (semesterIdFilter != null &&
          semesterIdFilter.isNotEmpty &&
          ob.fee.semesterId != semesterIdFilter) {
        return false;
      }

      if (q.isNotEmpty) {
        final semName = ob.semester?.semesterName.toLowerCase() ?? '';
        final cat = ob.fee.displayCategory.toLowerCase();
        final feeName = ob.fee.feeName.toLowerCase();
        final notes = ob.fee.notes.toLowerCase();
        final refMatch = ob.history.any(
          (p) => p.referenceNumber.toLowerCase().contains(q),
        );
        if (!feeName.contains(q) &&
            !cat.contains(q) &&
            !semName.contains(q) &&
            !notes.contains(q) &&
            !refMatch) {
          return false;
        }
      }

      if (dateFilter != EducationDateFilter.all) {
        if (dateFilter == EducationDateFilter.currentAcademicYear) {
          if (currentAcademicYearNumber != null &&
              ob.fee.academicYearNumber != currentAcademicYearNumber) {
            return false;
          }
        } else {
          final due = ob.fee.dueDate;
          if (due == null) return false;
          final d = dateOnly(due);
          switch (dateFilter) {
            case EducationDateFilter.thisMonth:
              if (d.year != today.year || d.month != today.month) return false;
              break;
            case EducationDateFilter.next30Days:
              final end = today.add(const Duration(days: 30));
              if (d.isBefore(today) || d.isAfter(end)) return false;
              break;
            case EducationDateFilter.next90Days:
              final end = today.add(const Duration(days: 90));
              if (d.isBefore(today) || d.isAfter(end)) return false;
              break;
            case EducationDateFilter.customRange:
              if (customRange != null) {
                final s = dateOnly(customRange.start);
                final e = dateOnly(customRange.end);
                if (d.isBefore(s) || d.isAfter(e)) return false;
              }
              break;
            case EducationDateFilter.all:
            case EducationDateFilter.currentAcademicYear:
              break;
          }
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final da = a.fee.dueDate;
      final db = b.fee.dueDate;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return filtered;
  }

  static List<FeeObligationSummary> obligationsForDate(
    DateTime day,
    List<FeeObligationSummary> obligations,
  ) {
    final target = dateOnly(day);
    return obligations
        .where(
          (o) =>
              o.fee.dueDate != null &&
              dateOnly(o.fee.dueDate!) == target &&
              !o.fee.isCancelled,
        )
        .toList();
  }
}
