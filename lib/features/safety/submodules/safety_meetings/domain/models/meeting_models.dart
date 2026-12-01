class SafetyMeetingItem {
  final String id;
  final String title;
  final String meetingType;
  final String site;
  final DateTime dateTime;
  final String organizer;
  final int participantsCount;
  final String agenda;
  final String notes;
  final int actionsCount;
  final bool isMinutesSubmitted;

  const SafetyMeetingItem({
    required this.id,
    required this.title,
    required this.meetingType,
    required this.site,
    required this.dateTime,
    required this.organizer,
    required this.participantsCount,
    required this.agenda,
    required this.notes,
    required this.actionsCount,
    required this.isMinutesSubmitted,
  });

  SafetyMeetingItem copyWith({
    String? id,
    String? title,
    String? meetingType,
    String? site,
    DateTime? dateTime,
    String? organizer,
    int? participantsCount,
    String? agenda,
    String? notes,
    int? actionsCount,
    bool? isMinutesSubmitted,
  }) {
    return SafetyMeetingItem(
      id: id ?? this.id,
      title: title ?? this.title,
      meetingType: meetingType ?? this.meetingType,
      site: site ?? this.site,
      dateTime: dateTime ?? this.dateTime,
      organizer: organizer ?? this.organizer,
      participantsCount: participantsCount ?? this.participantsCount,
      agenda: agenda ?? this.agenda,
      notes: notes ?? this.notes,
      actionsCount: actionsCount ?? this.actionsCount,
      isMinutesSubmitted: isMinutesSubmitted ?? this.isMinutesSubmitted,
    );
  }
}
