import 'package:equatable/equatable.dart';

class LeaveTypeOption extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? description;
  final String leaveType;
  final String status;
  final int version;

  const LeaveTypeOption({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.leaveType,
    this.status = 'ACTIVE',
    this.version = 0,
  });

  factory LeaveTypeOption.fromJson(Map<String, dynamic> json) {
    return LeaveTypeOption(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      leaveType: (json['leaveType'] ?? json['code'] ?? '')
          .toString()
          .toUpperCase()
          .trim(),
      status: (json['status'] ?? 'ACTIVE').toString().toUpperCase().trim(),
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props =>
      [id, code, name, description, leaveType, status, version];
}

class LeaveBalance extends Equatable {
  final String id;
  final String employeeId;
  final String leaveType;
  final String? leaveCode;
  final String? leaveName;
  final int year;
  final double allocatedDays;
  final double carriedOverDays;
  final double usedDays;
  final double pendingDays;
  final int version;

  const LeaveBalance({
    required this.id,
    required this.employeeId,
    required this.leaveType,
    this.leaveCode,
    this.leaveName,
    required this.year,
    this.allocatedDays = 0,
    this.carriedOverDays = 0,
    this.usedDays = 0,
    this.pendingDays = 0,
    this.version = 0,
  });

  double get availableDays {
    final avail = allocatedDays + carriedOverDays - usedDays - pendingDays;
    return avail < 0 ? 0 : avail;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    final typeDefMap = json['typeDef'] as Map<String, dynamic>?;
    final leaveTypeMap = json['leaveType'] is Map<String, dynamic>
        ? json['leaveType'] as Map<String, dynamic>
        : null;
    final rawType = leaveTypeMap?['leaveType'] ??
        typeDefMap?['leaveType'] ??
        (json['leaveType'] is String ? json['leaveType'] : null) ??
        json['leaveCode'] ??
        'CASUAL';

    return LeaveBalance(
      id: json['id']?.toString() ?? '',
      employeeId: json['employeeId']?.toString() ?? '',
      leaveType: rawType.toString().toUpperCase(),
      leaveCode:
          (typeDefMap?['code'] ?? leaveTypeMap?['code'] ?? json['leaveCode'])
              ?.toString(),
      leaveName:
          (typeDefMap?['name'] ?? leaveTypeMap?['name'] ?? json['leaveName'])
              ?.toString(),
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().toUtc().year,
      allocatedDays: _toDouble(json['allocatedDays']),
      carriedOverDays: _toDouble(json['carriedOverDays']),
      usedDays: _toDouble(json['usedDays']),
      pendingDays: _toDouble(json['pendingDays']),
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeId,
        leaveType,
        leaveCode,
        leaveName,
        year,
        allocatedDays,
        carriedOverDays,
        usedDays,
        pendingDays,
        version,
      ];
}

class LeaveRequest extends Equatable {
  final String id;
  final String employeeId;
  final String? employeeName;
  final String? employeeCode;
  final String leaveType;
  final String? leaveCode;
  final String? leaveName;
  final String startDate;
  final String endDate;
  final double totalDays;
  final bool isHalfDay;
  final String? halfDayPortion;
  final String status; // PENDING | APPROVED | REJECTED | RETURNED | CANCELLED
  final String? reason;
  final String? reviewRemarks;
  final String? documentId;
  final int version;

  const LeaveRequest({
    required this.id,
    required this.employeeId,
    this.employeeName,
    this.employeeCode,
    required this.leaveType,
    this.leaveCode,
    this.leaveName,
    required this.startDate,
    required this.endDate,
    this.totalDays = 1,
    this.isHalfDay = false,
    this.halfDayPortion,
    this.status = 'PENDING',
    this.reason,
    this.reviewRemarks,
    this.documentId,
    this.version = 0,
  });

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    final empMap = json['employee'] as Map<String, dynamic>?;
    final typeDefMap = json['typeDef'] as Map<String, dynamic>?;
    final leaveTypeMap = json['leaveType'] is Map<String, dynamic>
        ? json['leaveType'] as Map<String, dynamic>
        : null;
    final rawType = leaveTypeMap?['leaveType'] ??
        typeDefMap?['leaveType'] ??
        (json['leaveType'] is String ? json['leaveType'] : null) ??
        json['leaveCode'] ??
        'CASUAL';

    return LeaveRequest(
      id: json['id']?.toString() ?? '',
      employeeId: json['employeeId']?.toString() ?? empMap?['id']?.toString() ?? '',
      employeeName: (empMap?['displayName'] ?? empMap?['name'])?.toString(),
      employeeCode: empMap?['employeeCode']?.toString(),
      leaveType: rawType.toString().toUpperCase(),
      leaveCode:
          (typeDefMap?['code'] ?? leaveTypeMap?['code'] ?? json['leaveCode'])
              ?.toString(),
      leaveName:
          (typeDefMap?['name'] ?? leaveTypeMap?['name'] ?? json['leaveName'])
              ?.toString(),
      startDate: (json['startDate'] ?? json['fromDate'] ?? '').toString(),
      endDate: (json['endDate'] ?? json['toDate'] ?? '').toString(),
      totalDays: _toDouble(json['totalDays']),
      isHalfDay: json['isHalfDay'] as bool? ?? false,
      halfDayPortion: json['halfDayPortion']?.toString(),
      status: (json['status'] ?? 'PENDING').toString().toUpperCase().trim(),
      reason: json['reason']?.toString(),
      reviewRemarks:
          (json['reviewRemarks'] ?? json['remarks'])?.toString(),
      documentId: json['documentId']?.toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeId,
        employeeName,
        employeeCode,
        leaveType,
        leaveCode,
        leaveName,
        startDate,
        endDate,
        totalDays,
        isHalfDay,
        halfDayPortion,
        status,
        reason,
        reviewRemarks,
        documentId,
        version,
      ];
}
