import 'firestore_service.dart';

class HardcodedData {
  // --- Student Methods ---
  static Future<bool> studentLogin(String id, String password) async {
    // This method is now handled by Firebase Auth directly
    return false;
  }

  static Future<Map<String, dynamic>?> getStudentById(String uid) async {
    return await FirestoreService.getStudentById(uid);
  }

  static Future<bool> studentExists(String uid) async {
    return await FirestoreService.studentExists(uid);
  }

  static Future<void> addStudent(Map<String, dynamic> student) async {
    // This is now handled in student_signup.dart with Firebase Auth
  }

  // --- Society Admin Methods ---
  static Future<bool> societyAdminLogin(String email, String password) async {
    // This method is now handled by Firebase Auth directly
    return false;
  }

  static Future<Map<String, dynamic>?> getSocietyByEmail(String email) async {
    return await FirestoreService.getSocietyByEmail(email);
  }

  static Future<List<Map<String, dynamic>>> getEventsBySociety(String societyId) async {
    return await FirestoreService.getEventsBySociety(societyId);
  }

  // --- Registration Methods ---
  static Future<void> registerForEvent(String studentId, String eventId) async {
    await FirestoreService.registerForEvent(studentId, eventId);
  }

  static Future<void> cancelRegistration(String studentId, String eventId) async {
    await FirestoreService.cancelRegistration(studentId, eventId);
  }

  static Future<List<Map<String, dynamic>>> getStudentEvents(String studentId) async {
    return await FirestoreService.getStudentEvents(studentId);
  }

  // --- Event Management Methods ---
  static Future<List<Map<String, dynamic>>> getAllEvents() async {
    return await FirestoreService.getAllEvents();
  }

  static Future<void> addEvent(Map<String, dynamic> newEvent) async {
    await FirestoreService.addEvent(newEvent);
  }

  static Future<void> updateEvent(String eventId, Map<String, dynamic> updatedEvent) async {
    await FirestoreService.updateEvent(eventId, updatedEvent);
  }

  static Future<void> deleteEvent(String eventId) async {
    await FirestoreService.deleteEvent(eventId);
  }

  // --- Admin Registration Viewing Methods ---
  static Future<List<Map<String, dynamic>>> getEventRegistrations(String eventId) async {
    return await FirestoreService.getEventRegistrations(eventId);
  }

  static Future<void> removeStudentFromEvent(String studentId, String eventId) async {
    await FirestoreService.removeStudentFromEvent(studentId, eventId);
  }

  // --- Society Methods ---
  static Future<List<Map<String, dynamic>>> getAllSocieties() async {
    return await FirestoreService.getAllSocieties();
  }
}
