import 'package:equatable/equatable.dart';

class MyDocument extends Equatable {
  final String id; // EmployeeDocument.id (use for /download)
  final String? companyId;
  final String? employeeId;
  final String? documentId; // Underlying media/document ID
  final String documentType;
  final String title;
  final String? documentNumber;
  final String? issuingAuthority;
  final String? issueDate;
  final String? expiryDate;
  final String verificationStatus; // PENDING | VERIFIED | REJECTED
  final String? rejectionReason;
  final String? originalFileName;
  final String? contentType;
  final int? sizeBytes;
  final String? createdAt;
  final String? updatedAt;
  final int version;

  const MyDocument({
    required this.id,
    this.companyId,
    this.employeeId,
    this.documentId,
    required this.documentType,
    required this.title,
    this.documentNumber,
    this.issuingAuthority,
    this.issueDate,
    this.expiryDate,
    this.verificationStatus = 'PENDING',
    this.rejectionReason,
    this.originalFileName,
    this.contentType,
    this.sizeBytes,
    this.createdAt,
    this.updatedAt,
    this.version = 0,
  });

  bool get isPdf =>
      (contentType ?? '').toLowerCase().contains('pdf') ||
      (originalFileName ?? '').toLowerCase().endsWith('.pdf');

  bool get isImage {
    final ct = (contentType ?? '').toLowerCase();
    if (ct.startsWith('image/')) return true;
    final fn = (originalFileName ?? '').toLowerCase();
    return fn.endsWith('.jpg') ||
        fn.endsWith('.jpeg') ||
        fn.endsWith('.png') ||
        fn.endsWith('.webp') ||
        fn.endsWith('.gif');
  }

  bool get isPhoto => documentType.toUpperCase() == 'PHOTO';

  String get displayFileName {
    if (originalFileName != null && originalFileName!.trim().isNotEmpty) {
      return originalFileName!.trim();
    }
    return isPdf ? '$title.pdf' : '$title.jpg';
  }

  factory MyDocument.fromJson(Map<String, dynamic> json) {
    final doc = json['document'] is Map<String, dynamic>
        ? json['document'] as Map<String, dynamic>
        : (json['file'] is Map<String, dynamic>
            ? json['file'] as Map<String, dynamic>
            : null);
    final fileName =
        (doc?['originalFileName'] ?? doc?['fileName'])?.toString();
    final docType = (json['documentType'] ?? 'OTHER').toString().toUpperCase();
    final rawTitle = (json['title'] ?? fileName ?? docType).toString();

    return MyDocument(
      id: (json['id'] ?? '').toString(),
      companyId: json['companyId']?.toString(),
      employeeId: json['employeeId']?.toString(),
      documentId: (json['documentId'] ?? doc?['id'])?.toString(),
      documentType: docType,
      title: rawTitle,
      documentNumber: json['documentNumber']?.toString(),
      issuingAuthority: json['issuingAuthority']?.toString(),
      issueDate: json['issueDate']?.toString(),
      expiryDate: json['expiryDate']?.toString(),
      verificationStatus:
          (json['verificationStatus'] ?? 'PENDING').toString().toUpperCase(),
      rejectionReason: json['rejectionReason']?.toString(),
      originalFileName: fileName,
      contentType: doc?['contentType']?.toString(),
      sizeBytes: (doc?['sizeBytes'] as num?)?.toInt(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        documentId,
        documentType,
        title,
        documentNumber,
        verificationStatus,
        updatedAt,
        version,
      ];
}
