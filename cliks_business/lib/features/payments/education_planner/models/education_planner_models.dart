import 'package:flutter/material.dart';

enum CourseLevel {
  schoolEducation('School Education'),
  diploma('Diploma'),
  undergraduate('Undergraduate'),
  postgraduate('Postgraduate'),
  doctoral('Doctoral Programme'),
  professionalCertification('Professional Certification'),
  other('Other');

  final String label;
  const CourseLevel(this.label);
}

enum AcademicPlanStatus {
  planned('Planned'),
  admissionConfirmed('Admission Confirmed'),
  currentlyStudying('Currently Studying'),
  onHold('On Hold'),
  completed('Completed'),
  cancelled('Cancelled');

  final String label;
  const AcademicPlanStatus(this.label);
}

enum SemesterAcademicStatus {
  upcoming('Upcoming'),
  inProgress('In Progress'),
  paymentPending('Payment Pending'),
  paid('Paid'),
  completed('Completed'),
  onHold('On Hold');

  final String label;
  const SemesterAcademicStatus(this.label);
}

enum FeeCategory {
  tuition('Tuition Fees'),
  admission('Admission Fees'),
  examination('Examination Fees'),
  registration('Registration Fees'),
  library('Library Fees'),
  laboratory('Laboratory Fees'),
  development('Development Fees'),
  hostel('Hostel Charges'),
  transport('Transport Expenses'),
  books('Books & Study Materials'),
  uniformEquipment('Uniform / Equipment Fees'),
  other('Other Educational Expenses');

  final String label;
  const FeeCategory(this.label);
}

enum FeePaymentStatus {
  planned('Planned'),
  upcoming('Upcoming'),
  due('Due'),
  partiallyPaid('Partially Paid'),
  paid('Paid'),
  overdue('Overdue'),
  cancelled('Cancelled');

  final String label;
  const FeePaymentStatus(this.label);
}

enum PaymentMethodType {
  upi('UPI'),
  netBanking('Net Banking'),
  card('Debit / Credit Card'),
  cheque('Cheque / DD'),
  cash('Cash'),
  loanDisbursement('Education Loan Disbursement'),
  other('Other');

  final String label;
  const PaymentMethodType(this.label);
}

enum EducationPaymentRecordStatus {
  confirmed('Confirmed'),
  pending('Pending'),
  cancelled('Cancelled');

  final String label;
  const EducationPaymentRecordStatus(this.label);
}

enum DisbursementStatus {
  planned('Planned'),
  expected('Expected'),
  received('Received'),
  delayed('Delayed'),
  cancelled('Cancelled');

  final String label;
  const DisbursementStatus(this.label);
}

enum FundingSourceType {
  governmentScholarship('Government Scholarship'),
  collegeScholarship('College Scholarship'),
  privateScholarship('Private Scholarship'),
  educationalGrant('Educational Grant'),
  employerSponsorship('Employer Sponsorship'),
  familyContribution('Family Contribution'),
  personalSavings('Personal Savings'),
  other('Other Source');

  final String label;
  const FundingSourceType(this.label);

  bool get isScholarshipOrGrant =>
      this == governmentScholarship ||
      this == collegeScholarship ||
      this == privateScholarship ||
      this == educationalGrant;
}

enum FundingStatus {
  applied('Applied'),
  underReview('Under Review'),
  approved('Approved'),
  expected('Expected'),
  received('Received'),
  rejected('Rejected'),
  cancelled('Cancelled');

  final String label;
  const FundingStatus(this.label);
}

enum ReminderLeadDays {
  none('No Reminder Preference'),
  days7('7 Days Before Due Date'),
  days15('15 Days Before Due Date'),
  days30('30 Days Before Due Date');

  final String label;
  const ReminderLeadDays(this.label);
}

enum EducationDateFilter {
  all('All Dates'),
  thisMonth('This Month'),
  next30Days('Next 30 Days'),
  next90Days('Next 90 Days'),
  currentAcademicYear('Current Academic Year'),
  customRange('Custom Date Range');

  final String label;
  const EducationDateFilter(this.label);
}

class EducationPlan {
  final String id;
  final String studentName;
  final String institutionName;
  final String courseName;
  final CourseLevel courseLevel;
  final String department;
  final String academicYear;
  final DateTime startDate;
  final DateTime expectedEndDate;
  final double courseDurationYears;
  final int totalSemesters;
  final String location;
  final AcademicPlanStatus academicStatus;
  final double annualFeeIncreasePercent;
  final ReminderLeadDays reminderLeadDays;

  const EducationPlan({
    required this.id,
    required this.studentName,
    required this.institutionName,
    required this.courseName,
    required this.courseLevel,
    required this.department,
    required this.academicYear,
    required this.startDate,
    required this.expectedEndDate,
    required this.courseDurationYears,
    required this.totalSemesters,
    this.location = '',
    required this.academicStatus,
    this.annualFeeIncreasePercent = 0.0,
    this.reminderLeadDays = ReminderLeadDays.days7,
  });

  EducationPlan copyWith({
    String? id,
    String? studentName,
    String? institutionName,
    String? courseName,
    CourseLevel? courseLevel,
    String? department,
    String? academicYear,
    DateTime? startDate,
    DateTime? expectedEndDate,
    double? courseDurationYears,
    int? totalSemesters,
    String? location,
    AcademicPlanStatus? academicStatus,
    double? annualFeeIncreasePercent,
    ReminderLeadDays? reminderLeadDays,
  }) {
    return EducationPlan(
      id: id ?? this.id,
      studentName: studentName ?? this.studentName,
      institutionName: institutionName ?? this.institutionName,
      courseName: courseName ?? this.courseName,
      courseLevel: courseLevel ?? this.courseLevel,
      department: department ?? this.department,
      academicYear: academicYear ?? this.academicYear,
      startDate: startDate ?? this.startDate,
      expectedEndDate: expectedEndDate ?? this.expectedEndDate,
      courseDurationYears: courseDurationYears ?? this.courseDurationYears,
      totalSemesters: totalSemesters ?? this.totalSemesters,
      location: location ?? this.location,
      academicStatus: academicStatus ?? this.academicStatus,
      annualFeeIncreasePercent:
          annualFeeIncreasePercent ?? this.annualFeeIncreasePercent,
      reminderLeadDays: reminderLeadDays ?? this.reminderLeadDays,
    );
  }
}

class EducationSemester {
  final String id;
  final String educationPlanId;
  final int academicYearNumber;
  final String academicYearLabel;
  final int semesterNumber;
  final String semesterName;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime feeDueDate;
  final SemesterAcademicStatus academicStatus;

  const EducationSemester({
    required this.id,
    required this.educationPlanId,
    required this.academicYearNumber,
    required this.academicYearLabel,
    required this.semesterNumber,
    required this.semesterName,
    required this.startDate,
    required this.endDate,
    required this.feeDueDate,
    required this.academicStatus,
  });

  EducationSemester copyWith({
    String? id,
    String? educationPlanId,
    int? academicYearNumber,
    String? academicYearLabel,
    int? semesterNumber,
    String? semesterName,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? feeDueDate,
    SemesterAcademicStatus? academicStatus,
  }) {
    return EducationSemester(
      id: id ?? this.id,
      educationPlanId: educationPlanId ?? this.educationPlanId,
      academicYearNumber: academicYearNumber ?? this.academicYearNumber,
      academicYearLabel: academicYearLabel ?? this.academicYearLabel,
      semesterNumber: semesterNumber ?? this.semesterNumber,
      semesterName: semesterName ?? this.semesterName,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      feeDueDate: feeDueDate ?? this.feeDueDate,
      academicStatus: academicStatus ?? this.academicStatus,
    );
  }
}

class EducationFee {
  final String id;
  final String educationPlanId;
  final String semesterId;
  final int academicYearNumber;
  final String feeName;
  final FeeCategory feeCategory;
  final String customCategoryLabel;
  final double amount;
  final DateTime? dueDate;
  final bool isMandatory;
  final bool isRecurring;
  final bool isCancelled;
  final String notes;

  const EducationFee({
    required this.id,
    required this.educationPlanId,
    required this.semesterId,
    required this.academicYearNumber,
    required this.feeName,
    required this.feeCategory,
    this.customCategoryLabel = '',
    required this.amount,
    this.dueDate,
    this.isMandatory = true,
    this.isRecurring = false,
    this.isCancelled = false,
    this.notes = '',
  });

  String get displayCategory => customCategoryLabel.trim().isNotEmpty
      ? customCategoryLabel.trim()
      : feeCategory.label;

  EducationFee copyWith({
    String? id,
    String? educationPlanId,
    String? semesterId,
    int? academicYearNumber,
    String? feeName,
    FeeCategory? feeCategory,
    String? customCategoryLabel,
    double? amount,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? isMandatory,
    bool? isRecurring,
    bool? isCancelled,
    String? notes,
  }) {
    return EducationFee(
      id: id ?? this.id,
      educationPlanId: educationPlanId ?? this.educationPlanId,
      semesterId: semesterId ?? this.semesterId,
      academicYearNumber: academicYearNumber ?? this.academicYearNumber,
      feeName: feeName ?? this.feeName,
      feeCategory: feeCategory ?? this.feeCategory,
      customCategoryLabel: customCategoryLabel ?? this.customCategoryLabel,
      amount: amount ?? this.amount,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isMandatory: isMandatory ?? this.isMandatory,
      isRecurring: isRecurring ?? this.isRecurring,
      isCancelled: isCancelled ?? this.isCancelled,
      notes: notes ?? this.notes,
    );
  }
}

class EducationPayment {
  final String id;
  final String educationPlanId;
  final String feeId;
  final String semesterId;
  final double amount;
  final DateTime paymentDate;
  final PaymentMethodType paymentMethod;
  final String referenceNumber;
  final EducationPaymentRecordStatus status;
  final bool allowOverpaymentCredit;
  final String notes;

  const EducationPayment({
    required this.id,
    required this.educationPlanId,
    required this.feeId,
    required this.semesterId,
    required this.amount,
    required this.paymentDate,
    required this.paymentMethod,
    this.referenceNumber = '',
    this.status = EducationPaymentRecordStatus.confirmed,
    this.allowOverpaymentCredit = false,
    this.notes = '',
  });

  EducationPayment copyWith({
    String? id,
    String? educationPlanId,
    String? feeId,
    String? semesterId,
    double? amount,
    DateTime? paymentDate,
    PaymentMethodType? paymentMethod,
    String? referenceNumber,
    EducationPaymentRecordStatus? status,
    bool? allowOverpaymentCredit,
    String? notes,
  }) {
    return EducationPayment(
      id: id ?? this.id,
      educationPlanId: educationPlanId ?? this.educationPlanId,
      feeId: feeId ?? this.feeId,
      semesterId: semesterId ?? this.semesterId,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      status: status ?? this.status,
      allowOverpaymentCredit:
          allowOverpaymentCredit ?? this.allowOverpaymentCredit,
      notes: notes ?? this.notes,
    );
  }
}

class EducationLoan {
  final String id;
  final String educationPlanId;
  final String lenderName;
  final String loanReference;
  final double approvedAmount;
  final DateTime approvalDate;
  final double? interestRate;
  final String notes;

  const EducationLoan({
    required this.id,
    required this.educationPlanId,
    required this.lenderName,
    required this.loanReference,
    required this.approvedAmount,
    required this.approvalDate,
    this.interestRate,
    this.notes = '',
  });

  EducationLoan copyWith({
    String? id,
    String? educationPlanId,
    String? lenderName,
    String? loanReference,
    double? approvedAmount,
    DateTime? approvalDate,
    double? interestRate,
    String? notes,
  }) {
    return EducationLoan(
      id: id ?? this.id,
      educationPlanId: educationPlanId ?? this.educationPlanId,
      lenderName: lenderName ?? this.lenderName,
      loanReference: loanReference ?? this.loanReference,
      approvedAmount: approvedAmount ?? this.approvedAmount,
      approvalDate: approvalDate ?? this.approvalDate,
      interestRate: interestRate ?? this.interestRate,
      notes: notes ?? this.notes,
    );
  }
}

class LoanDisbursement {
  final String id;
  final String educationPlanId;
  final String loanId;
  final String? semesterId;
  final String disbursementName;
  final double amount;
  final DateTime expectedDate;
  final DateTime? receivedDate;
  final DisbursementStatus status;
  final FeeCategory? feeCategory;
  final String referenceNumber;

  const LoanDisbursement({
    required this.id,
    required this.educationPlanId,
    required this.loanId,
    this.semesterId,
    required this.disbursementName,
    required this.amount,
    required this.expectedDate,
    this.receivedDate,
    required this.status,
    this.feeCategory,
    this.referenceNumber = '',
  });

  LoanDisbursement copyWith({
    String? id,
    String? educationPlanId,
    String? loanId,
    String? semesterId,
    bool clearSemester = false,
    String? disbursementName,
    double? amount,
    DateTime? expectedDate,
    DateTime? receivedDate,
    bool clearReceivedDate = false,
    DisbursementStatus? status,
    FeeCategory? feeCategory,
    bool clearFeeCategory = false,
    String? referenceNumber,
  }) {
    return LoanDisbursement(
      id: id ?? this.id,
      educationPlanId: educationPlanId ?? this.educationPlanId,
      loanId: loanId ?? this.loanId,
      semesterId: clearSemester ? null : (semesterId ?? this.semesterId),
      disbursementName: disbursementName ?? this.disbursementName,
      amount: amount ?? this.amount,
      expectedDate: expectedDate ?? this.expectedDate,
      receivedDate: clearReceivedDate
          ? null
          : (receivedDate ?? this.receivedDate),
      status: status ?? this.status,
      feeCategory: clearFeeCategory ? null : (feeCategory ?? this.feeCategory),
      referenceNumber: referenceNumber ?? this.referenceNumber,
    );
  }
}

class EducationFunding {
  final String id;
  final String educationPlanId;
  final String fundingName;
  final FundingSourceType fundingType;
  final double approvedAmount;
  final double expectedAmount;
  final double receivedAmount;
  final DateTime? approvalDate;
  final DateTime? expectedReleaseDate;
  final DateTime? actualReceiptDate;
  final int academicYearNumber;
  final String? semesterId;
  final FundingStatus status;
  final String notes;

  const EducationFunding({
    required this.id,
    required this.educationPlanId,
    required this.fundingName,
    required this.fundingType,
    required this.approvedAmount,
    this.expectedAmount = 0.0,
    this.receivedAmount = 0.0,
    this.approvalDate,
    this.expectedReleaseDate,
    this.actualReceiptDate,
    this.academicYearNumber = 1,
    this.semesterId,
    required this.status,
    this.notes = '',
  });

  EducationFunding copyWith({
    String? id,
    String? educationPlanId,
    String? fundingName,
    FundingSourceType? fundingType,
    double? approvedAmount,
    double? expectedAmount,
    double? receivedAmount,
    DateTime? approvalDate,
    DateTime? expectedReleaseDate,
    DateTime? actualReceiptDate,
    int? academicYearNumber,
    String? semesterId,
    FundingStatus? status,
    String? notes,
  }) {
    return EducationFunding(
      id: id ?? this.id,
      educationPlanId: educationPlanId ?? this.educationPlanId,
      fundingName: fundingName ?? this.fundingName,
      fundingType: fundingType ?? this.fundingType,
      approvedAmount: approvedAmount ?? this.approvedAmount,
      expectedAmount: expectedAmount ?? this.expectedAmount,
      receivedAmount: receivedAmount ?? this.receivedAmount,
      approvalDate: approvalDate ?? this.approvalDate,
      expectedReleaseDate: expectedReleaseDate ?? this.expectedReleaseDate,
      actualReceiptDate: actualReceiptDate ?? this.actualReceiptDate,
      academicYearNumber: academicYearNumber ?? this.academicYearNumber,
      semesterId: semesterId ?? this.semesterId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}

class EducationActivityItem {
  final String id;
  final String educationPlanId;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final Color accentColor;

  const EducationActivityItem({
    required this.id,
    required this.educationPlanId,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.accentColor,
  });
}

class EducationPlannerState {
  final List<EducationPlan> plans;
  final List<EducationSemester> semesters;
  final List<EducationFee> fees;
  final List<EducationPayment> payments;
  final List<EducationLoan> loans;
  final List<LoanDisbursement> disbursements;
  final List<EducationFunding> fundings;
  final List<EducationActivityItem> activities;
  final String? selectedPlanId;

  const EducationPlannerState({
    this.plans = const [],
    this.semesters = const [],
    this.fees = const [],
    this.payments = const [],
    this.loans = const [],
    this.disbursements = const [],
    this.fundings = const [],
    this.activities = const [],
    this.selectedPlanId,
  });

  EducationPlan? get selectedPlan {
    if (plans.isEmpty) return null;
    if (selectedPlanId != null) {
      for (final p in plans) {
        if (p.id == selectedPlanId) return p;
      }
    }
    return plans.first;
  }

  EducationPlannerState copyWith({
    List<EducationPlan>? plans,
    List<EducationSemester>? semesters,
    List<EducationFee>? fees,
    List<EducationPayment>? payments,
    List<EducationLoan>? loans,
    List<LoanDisbursement>? disbursements,
    List<EducationFunding>? fundings,
    List<EducationActivityItem>? activities,
    String? selectedPlanId,
    bool clearSelectedPlan = false,
  }) {
    return EducationPlannerState(
      plans: plans ?? this.plans,
      semesters: semesters ?? this.semesters,
      fees: fees ?? this.fees,
      payments: payments ?? this.payments,
      loans: loans ?? this.loans,
      disbursements: disbursements ?? this.disbursements,
      fundings: fundings ?? this.fundings,
      activities: activities ?? this.activities,
      selectedPlanId: clearSelectedPlan
          ? null
          : (selectedPlanId ?? this.selectedPlanId),
    );
  }
}
