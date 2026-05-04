/// Voice / Bolna outcome snapshot on an appointment (nested API field).
class AppointmentVoiceOutcome {
  AppointmentVoiceOutcome({
    this.lastExecutionId,
    this.rawStatus,
    this.summary,
    this.transcript,
    this.extractedData,
    this.contextDetails,
    this.callSummary,
    this.cancellationReason,
    this.resolvedOutcome,
    this.updatedAt,
  });

  final String? lastExecutionId;
  final String? rawStatus;
  final String? summary;
  final String? transcript;
  final Map<String, dynamic>? extractedData;
  final Map<String, dynamic>? contextDetails;
  final String? callSummary;
  final String? cancellationReason;
  final String? resolvedOutcome;
  final DateTime? updatedAt;

  /// Prefer summary; falls back to callSummary for list previews.
  String? get displaySummary {
    final s = summary?.trim();
    if (s != null && s.isNotEmpty) return s;
    final c = callSummary?.trim();
    if (c != null && c.isNotEmpty) return c;
    return null;
  }

  factory AppointmentVoiceOutcome.fromJson(dynamic json) {
    if (json is! Map) {
      return AppointmentVoiceOutcome();
    }
    final m = Map<String, dynamic>.from(json);
    return AppointmentVoiceOutcome(
      lastExecutionId: m['lastExecutionId']?.toString(),
      rawStatus: m['rawStatus']?.toString(),
      summary: m['summary']?.toString(),
      transcript: m['transcript']?.toString(),
      extractedData: _mapOf(m['extractedData']),
      contextDetails: _mapOf(m['contextDetails']),
      callSummary: m['callSummary']?.toString(),
      cancellationReason: m['cancellationReason']?.toString(),
      resolvedOutcome: m['resolvedOutcome']?.toString(),
      updatedAt: _parseDate(m['updatedAt']),
    );
  }

  static Map<String, dynamic>? _mapOf(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return null;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }
}

/// Appointment row from `GET appointments` (`data.appointments` after unwrap).
class Appointment {
  Appointment({
    required this.id,
    this.ownerId,
    this.clientId,
    this.contactPhone,
    this.startsAt,
    this.endsAt,
    this.serviceId,
    this.resourceId,
    required this.status,
    this.previousStartsAt,
    this.previousEndsAt,
    this.rescheduledAt,
    this.offerReleasedSlotToWaitlist,
    this.lastBolnaExecutionId,
    this.recoveryCallScheduledFor,
    required this.voiceOutcome,
    this.recoveredFromWaitlistEntryId,
    this.recoveryFilledByAppointmentId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? ownerId;
  final String? clientId;
  final String? contactPhone;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? serviceId;
  final String? resourceId;
  final String status;
  final DateTime? previousStartsAt;
  final DateTime? previousEndsAt;
  final DateTime? rescheduledAt;
  final bool? offerReleasedSlotToWaitlist;
  final String? lastBolnaExecutionId;
  final DateTime? recoveryCallScheduledFor;
  final AppointmentVoiceOutcome voiceOutcome;
  final String? recoveredFromWaitlistEntryId;
  final String? recoveryFilledByAppointmentId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isScheduled => status == 'scheduled';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isPendingConfirmation => status == 'pending_confirmation';

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? json['_id']?.toString() ?? '';
    return Appointment(
      id: id,
      ownerId: json['ownerId']?.toString(),
      clientId: json['clientId']?.toString(),
      contactPhone: json['contactPhone']?.toString(),
      startsAt: _parseDate(json['startsAt']),
      endsAt: _parseDate(json['endsAt']),
      serviceId: json['serviceId']?.toString(),
      resourceId: json['resourceId']?.toString(),
      status: (json['status'] ?? '').toString(),
      previousStartsAt: _parseDate(json['previousStartsAt']),
      previousEndsAt: _parseDate(json['previousEndsAt']),
      rescheduledAt: _parseDate(json['rescheduledAt']),
      offerReleasedSlotToWaitlist: json['offerReleasedSlotToWaitlist'] as bool?,
      lastBolnaExecutionId: json['lastBolnaExecutionId']?.toString(),
      recoveryCallScheduledFor: _parseDate(json['recoveryCallScheduledFor']),
      voiceOutcome: AppointmentVoiceOutcome.fromJson(json['voiceOutcome']),
      recoveredFromWaitlistEntryId: json['recoveredFromWaitlistEntryId']?.toString(),
      recoveryFilledByAppointmentId: json['recoveryFilledByAppointmentId']?.toString(),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }
}
