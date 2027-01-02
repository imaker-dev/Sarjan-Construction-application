import 'package:equatable/equatable.dart';

enum ActivityCategory {
  inspection('Scheduled Inspections'),
  toolboxTalk('Toolbox Talks'),
  training('Training Sessions'),
  permitExpiry('Permit Expirations'),
  safetyTask('Assigned Safety Tasks');

  final String label;
  const ActivityCategory(this.label);
}

class TodayActivity extends Equatable {
  final String id;
  final ActivityCategory category;
  final String title;
  final String subtitle;
  final String time;
  final String location;
  final String status;
  final int? attendeesCount;
  final bool isCompleted;

  const TodayActivity({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.location,
    required this.status,
    this.attendeesCount,
    this.isCompleted = false,
  });

  static final RegExp _contractorRegex = RegExp(
    r'contractor:([0-9a-fA-F-]+)',
    caseSensitive: false,
  );
  static final RegExp _employeeRegex = RegExp(
    r'employee:([0-9a-fA-F-]+)',
    caseSensitive: false,
  );
  static final RegExp _entityIdRegex = RegExp(
    r'(contractor|employee|labour|machine|site|project):[0-9a-fA-F-]+',
    caseSensitive: false,
  );

  String? get contractorId => _contractorRegex.firstMatch(title)?.group(1);

  String? get employeeId => _employeeRegex.firstMatch(title)?.group(1);

  String? get documentTypeKey {
    final firstPart = title.split('·').first.trim().toUpperCase();
    if (firstPart.isEmpty ||
        !RegExp(r'^[A-Z0-9_]+$').hasMatch(firstPart)) {
      return null;
    }
    return firstPart;
  }

  String get displayTitle {
    var cleaned = title.replaceAllMapped(_entityIdRegex, (m) {
      final entity = (m.group(1) ?? '').trim();
      if (entity.isEmpty) return '';
      return '${entity[0].toUpperCase()}${entity.substring(1).toLowerCase()}';
    });
    // Format SNAKE_CASE segments like PAN_CARD, FITNESS_CERTIFICATE, PRE_USE
    cleaned = cleaned.replaceAllMapped(
      RegExp(r'\b[A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+\b'),
      (m) => _formatToken(m.group(0)!),
    );
    cleaned = cleaned.replaceAllMapped(
      RegExp(r'\b(AADHAAR|PAN|PRE|PERIODIC)\b'),
      (m) => _formatToken(m.group(0)!),
    );
    return cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String get displayStatus {
    final raw = status.trim();
    if (raw.isEmpty) return 'Open';
    final primary = raw.split('/').first.trim().toUpperCase();
    switch (primary) {
      case 'EXPIRY_ONLY':
        return 'Expiring';
      case 'AWAITING_REVIEW':
        return 'Awaiting Review';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'ASSIGNED':
        return 'Assigned';
      case 'PENDING':
        return 'Pending';
      default:
        return _formatToken(primary);
    }
  }

  String get displaySubtitle {
    final raw = subtitle.trim();
    if (raw.isEmpty) return '';
    if (raw.toUpperCase() == status.trim().toUpperCase()) {
      return category.label;
    }
    return raw.replaceAll(_entityIdRegex, '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String get formattedDate {
    final raw = time.trim();
    if (raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final d = dt.day.toString().padLeft(2, '0');
    return '$d ${months[dt.month - 1]} ${dt.year}';
  }

  static String _formatToken(String token) {
    const acronyms = {'PAN', 'PF', 'ESIC', 'GST', 'WC', 'PPE', 'TBT', 'ID', 'QR'};
    return token
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) {
          final up = w.toUpperCase();
          if (acronyms.contains(up)) return up;
          return '${up[0]}${up.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  TodayActivity copyWith({
    String? id,
    ActivityCategory? category,
    String? title,
    String? subtitle,
    String? time,
    String? location,
    String? status,
    int? attendeesCount,
    bool? isCompleted,
  }) {
    return TodayActivity(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      time: time ?? this.time,
      location: location ?? this.location,
      status: status ?? this.status,
      attendeesCount: attendeesCount ?? this.attendeesCount,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        category,
        title,
        subtitle,
        time,
        location,
        status,
        attendeesCount,
        isCompleted,
      ];
}
