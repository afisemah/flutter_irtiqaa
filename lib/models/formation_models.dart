// ============================================
// MODÈLES DE DONNÉES POUR LES FORMATIONS
// ============================================

class FormationProgram {
  final int programId;
  final String programName;
  final String? description;
  final bool isActive;

  FormationProgram({
    required this.programId,
    required this.programName,
    this.description,
    this.isActive = true,
  });

  factory FormationProgram.fromJson(Map<String, dynamic> json) {
    return FormationProgram(
      programId: json['program_id'] ?? 0,
      programName: json['program_name'] ?? '',
      description: json['description'],
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'program_id': programId,
      'program_name': programName,
      'description': description,
      'is_active': isActive ? 1 : 0,
    };
  }
}

class BatchFormation {
  final int batchId;
  final int programId;
  final String batchName;
  final String? description;
  final String startDate;
  final String? endDate;
  final String startRegisterDate;
  final String endRegisterDate;
  final bool isActive;
  final FormationProgram? program;
  final int currentRegistrations;
  final int totalRegistered;
  final int approvedStudents;
  final int pendingStudents;
  final int completedStudents;
  final double averageProgress;

  BatchFormation({
    required this.batchId,
    required this.programId,
    required this.batchName,
    this.description,
    required this.startDate,
    this.endDate,
    required this.startRegisterDate,
    required this.endRegisterDate,
    this.isActive = true,
    this.program,
    this.currentRegistrations = 0,
    this.totalRegistered = 0,
    this.approvedStudents = 0,
    this.pendingStudents = 0,
    this.completedStudents = 0,
    this.averageProgress = 0.0,
  });

  factory BatchFormation.fromJson(Map<String, dynamic> json) {
    return BatchFormation(
      batchId: json['batch_id'] ?? 0,
      programId: json['program_id'] ?? 0,
      batchName: json['batch_name'] ?? '',
      description: json['description'],
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] == '0000-00-00' ? null : json['end_date'],
      startRegisterDate: json['start_register_date'] ?? '',
      endRegisterDate: json['end_register_date'] ?? '',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      program: json['program_name'] != null ?
      FormationProgram(
        programId: json['program_id'] ?? 0,
        programName: json['program_name'],
      ) : null,
      currentRegistrations: json['current_registrations'] ?? 0,
      totalRegistered: json['total_registered'] ?? 0,
      approvedStudents: json['approved_students'] ?? 0,
      pendingStudents: json['pending_students'] ?? 0,
      completedStudents: json['completed_students'] ?? 0,
      averageProgress: (json['average_progress'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batch_id': batchId,
      'program_id': programId,
      'batch_name': batchName,
      'description': description,
      'start_date': startDate,
      'end_date': endDate,
      'start_register_date': startRegisterDate,
      'end_register_date': endRegisterDate,
      'is_active': isActive ? 1 : 0,
      if (program != null) 'program_name': program!.programName,
      'current_registrations': currentRegistrations,
      'total_registered': totalRegistered,
      'approved_students': approvedStudents,
      'pending_students': pendingStudents,
      'completed_students': completedStudents,
      'average_progress': averageProgress,
    };
  }

  bool get isRegistrationOpen {
    final now = DateTime.now();
    final startReg = DateTime.parse(startRegisterDate);
    final endReg = DateTime.parse(endRegisterDate);
    return now.isAfter(startReg) && now.isBefore(endReg.add(Duration(days: 1)));
  }

  bool get isRegistrationAvailable {
    final now = DateTime.now();
    final endReg = DateTime.parse(endRegisterDate);
    return now.isBefore(endReg.add(Duration(days: 1)));
  }

  bool get isCompleted {
    if (endDate == null || endDate == '0000-00-00') return false;
    final end = DateTime.parse(endDate!);
    return DateTime.now().isAfter(end);
  }
}

class SessionFormation {
  final int sessionId;
  final int programId;
  final String sessionName;
  final String? description;
  final String startDate;
  final String? endDate;
  final String startRegisterDate;
  final String endRegisterDate;
  final bool isActive;
  final FormationProgram? program;
  final int currentRegistrations;
  final int totalRegistered;
  final int approvedStudents;
  final int pendingStudents;
  final int completedStudents;
  final double averageProgress;

  SessionFormation({
    required this.sessionId,
    required this.programId,
    required this.sessionName,
    this.description,
    required this.startDate,
    this.endDate,
    required this.startRegisterDate,
    required this.endRegisterDate,
    this.isActive = true,
    this.program,
    this.currentRegistrations = 0,
    this.totalRegistered = 0,
    this.approvedStudents = 0,
    this.pendingStudents = 0,
    this.completedStudents = 0,
    this.averageProgress = 0.0,
  });

  factory SessionFormation.fromJson(Map<String, dynamic> json) {
    return SessionFormation(
      sessionId: json['session_id'] ?? 0,
      programId: json['program_id'] ?? 0,
      sessionName: json['session_name'] ?? '',
      description: json['description'],
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] == '0000-00-00' ? null : json['end_date'],
      startRegisterDate: json['start_register_date'] ?? '',
      endRegisterDate: json['end_register_date'] ?? '',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      program: json['program_name'] != null ?
      FormationProgram(
        programId: json['program_id'] ?? 0,
        programName: json['program_name'],
      ) : null,
      currentRegistrations: json['current_registrations'] ?? 0,
      totalRegistered: json['total_registered'] ?? 0,
      approvedStudents: json['approved_students'] ?? 0,
      pendingStudents: json['pending_students'] ?? 0,
      completedStudents: json['completed_students'] ?? 0,
      averageProgress: (json['average_progress'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'program_id': programId,
      'session_name': sessionName,
      'description': description,
      'start_date': startDate,
      'end_date': endDate,
      'start_register_date': startRegisterDate,
      'end_register_date': endRegisterDate,
      'is_active': isActive ? 1 : 0,
      if (program != null) 'program_name': program!.programName,
      'current_registrations': currentRegistrations,
      'total_registered': totalRegistered,
      'approved_students': approvedStudents,
      'pending_students': pendingStudents,
      'completed_students': completedStudents,
      'average_progress': averageProgress,
    };
  }

  bool get isRegistrationOpen {
    final now = DateTime.now();
    final startReg = DateTime.parse(startRegisterDate);
    final endReg = DateTime.parse(endRegisterDate);
    return now.isAfter(startReg) && now.isBefore(endReg.add(Duration(days: 1)));
  }

  bool get isRegistrationAvailable {
    final now = DateTime.now();
    final endReg = DateTime.parse(endRegisterDate);
    return now.isBefore(endReg.add(Duration(days: 1)));
  }

  bool get isCompleted {
    if (endDate == null || endDate == '0000-00-00') return false;
    final end = DateTime.parse(endDate!);
    return DateTime.now().isAfter(end);
  }
}

class IndividualTraining {
  final int individualId;
  final int programId;
  final String individualName;
  final String? description;
  final String startDate;
  final String? endDate;
  final String startRegisterDate;
  final String endRegisterDate;
  final bool isActive;
  final FormationProgram? program;
  final int currentRegistrations;
  final int totalRegistered;
  final int approvedStudents;
  final int pendingStudents;
  final int completedStudents;
  final double averageProgress;

  IndividualTraining({
    required this.individualId,
    required this.programId,
    required this.individualName,
    this.description,
    required this.startDate,
    this.endDate,
    required this.startRegisterDate,
    required this.endRegisterDate,
    this.isActive = true,
    this.program,
    this.currentRegistrations = 0,
    this.totalRegistered = 0,
    this.approvedStudents = 0,
    this.pendingStudents = 0,
    this.completedStudents = 0,
    this.averageProgress = 0.0,
  });

  factory IndividualTraining.fromJson(Map<String, dynamic> json) {
    return IndividualTraining(
      individualId: json['individual_id'] ?? 0,
      programId: json['program_id'] ?? 0,
      individualName: json['individual_name'] ?? '',
      description: json['description'],
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] == '0000-00-00' ? null : json['end_date'],
      startRegisterDate: json['start_register_date'] ?? '',
      endRegisterDate: json['end_register_date'] ?? '',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      program: json['program_name'] != null ?
      FormationProgram(
        programId: json['program_id'] ?? 0,
        programName: json['program_name'],
      ) : null,
      currentRegistrations: json['current_registrations'] ?? 0,
      totalRegistered: json['total_registered'] ?? 0,
      approvedStudents: json['approved_students'] ?? 0,
      pendingStudents: json['pending_students'] ?? 0,
      completedStudents: json['completed_students'] ?? 0,
      averageProgress: (json['average_progress'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'individual_id': individualId,
      'program_id': programId,
      'individual_name': individualName,
      'description': description,
      'start_date': startDate,
      'end_date': endDate,
      'start_register_date': startRegisterDate,
      'end_register_date': endRegisterDate,
      'is_active': isActive ? 1 : 0,
      if (program != null) 'program_name': program!.programName,
      'current_registrations': currentRegistrations,
      'total_registered': totalRegistered,
      'approved_students': approvedStudents,
      'pending_students': pendingStudents,
      'completed_students': completedStudents,
      'average_progress': averageProgress,
    };
  }

  bool get isRegistrationOpen {
    final now = DateTime.now();
    final startReg = DateTime.parse(startRegisterDate);
    final endReg = DateTime.parse(endRegisterDate);
    return now.isAfter(startReg) && now.isBefore(endReg.add(Duration(days: 1)));
  }

  bool get isRegistrationAvailable {
    final now = DateTime.now();
    final endReg = DateTime.parse(endRegisterDate);
    return now.isBefore(endReg.add(Duration(days: 1)));
  }

  bool get isCompleted {
    if (endDate == null || endDate == '0000-00-00') return false;
    final end = DateTime.parse(endDate!);
    return DateTime.now().isAfter(end);
  }
}

// Modèle pour les inscriptions des étudiants
class StudentRegistration {
  final int registrationId;
  final int studentId;
  final String registrationType; // 'batch', 'session', 'individual'
  final int? batchId;
  final int? sessionId;
  final int? individualId;
  final String registrationStatus; // 'pending', 'approved', 'completed', 'rejected'
  final double progress;
  final String registrationDate;
  final String? approvalDate;
  final String? completionDate;
  final String? notes;

  StudentRegistration({
    required this.registrationId,
    required this.studentId,
    required this.registrationType,
    this.batchId,
    this.sessionId,
    this.individualId,
    required this.registrationStatus,
    this.progress = 0.0,
    required this.registrationDate,
    this.approvalDate,
    this.completionDate,
    this.notes,
  });

  factory StudentRegistration.fromJson(Map<String, dynamic> json) {
    return StudentRegistration(
      registrationId: json['registration_id'] ?? 0,
      studentId: json['student_id'] ?? 0,
      registrationType: json['registration_type'] ?? '',
      batchId: json['batch_id'],
      sessionId: json['session_id'],
      individualId: json['individual_id'],
      registrationStatus: json['registration_status'] ?? '',
      progress: (json['progress'] ?? 0).toDouble(),
      registrationDate: json['registration_date'] ?? '',
      approvalDate: json['approval_date'],
      completionDate: json['completion_date'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registration_id': registrationId,
      'student_id': studentId,
      'registration_type': registrationType,
      'batch_id': batchId,
      'session_id': sessionId,
      'individual_id': individualId,
      'registration_status': registrationStatus,
      'progress': progress,
      'registration_date': registrationDate,
      'approval_date': approvalDate,
      'completion_date': completionDate,
      'notes': notes,
    };
  }
}

// Classe pour les demandes d'inscription
class RegistrationRequest {
  final String? notes;
  final String? preferredSchedule;
  final String? learningGoals;
  final String? experienceLevel;
  final String? availability;
  final List<String>? preferredDays;
  final String? learningPace;
  final String? communicationPreference;

  RegistrationRequest({
    this.notes,
    this.preferredSchedule,
    this.learningGoals,
    this.experienceLevel,
    this.availability,
    this.preferredDays,
    this.learningPace,
    this.communicationPreference,
  });

  Map<String, dynamic> toJson() {
    return {
      if (notes != null) 'notes': notes,
      if (preferredSchedule != null) 'preferred_schedule': preferredSchedule,
      if (learningGoals != null) 'learning_goals': learningGoals,
      if (experienceLevel != null) 'experience_level': experienceLevel,
      if (availability != null) 'availability': availability,
      if (preferredDays != null) 'preferred_days': preferredDays,
      if (learningPace != null) 'learning_pace': learningPace,
      if (communicationPreference != null) 'communication_preference': communicationPreference,
    };
  }
}

// Classe pour les réponses API
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final Map<String, dynamic>? error;
  final List<String>? errors;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.error,
    this.errors,
  });

  factory ApiResponse.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic)? fromJsonT,
      ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
      message: json['message'],
      error: json['error'],
      errors: json['errors'] != null ? List<String>.from(json['errors']) : null,
    );
  }
}

// Énumérations pour les types de formations
enum FormationType {
  batch,
  session,
  individual,
}

extension FormationTypeExtension on FormationType {
  String get name {
    switch (this) {
      case FormationType.batch:
        return 'batch';
      case FormationType.session:
        return 'session';
      case FormationType.individual:
        return 'individual';
    }
  }

  String get displayName {
    switch (this) {
      case FormationType.batch:
        return 'دفعة جماعية';
      case FormationType.session:
        return 'جلسة تدريبية';
      case FormationType.individual:
        return 'تكوين فردي';
    }
  }
}

// Énumération pour les statuts d'inscription
enum RegistrationStatus {
  pending,
  approved,
  completed,
  rejected,
}

extension RegistrationStatusExtension on RegistrationStatus {
  String get name {
    switch (this) {
      case RegistrationStatus.pending:
        return 'pending';
      case RegistrationStatus.approved:
        return 'approved';
      case RegistrationStatus.completed:
        return 'completed';
      case RegistrationStatus.rejected:
        return 'rejected';
    }
  }

  String get displayName {
    switch (this) {
      case RegistrationStatus.pending:
        return 'في الانتظار';
      case RegistrationStatus.approved:
        return 'مقبول';
      case RegistrationStatus.completed:
        return 'مكتمل';
      case RegistrationStatus.rejected:
        return 'مرفوض';
    }
  }
}