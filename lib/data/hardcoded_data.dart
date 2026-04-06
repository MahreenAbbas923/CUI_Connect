class HardcodedData {
  // Students
  static List<Map<String, dynamic>> students = [
    {
      "id": "S12345",
      "name": "Ahmed Khan",
      "email": "ahmed@uni.edu",
      "password": "ab123456",
      "phone": "03001234567",
      "department": "CS",
      "registeredEvents": <String>[],
    },
    {
      "id": "S12346",
      "name": "Sara Ali",
      "email": "sara@uni.edu",
      "password": "ab123456",
      "phone": "03007654321",
      "department": "EE",
      "registeredEvents": <String>[],
    },
  ];

  // 5 Societies
  static List<Map<String, dynamic>> societies = [
    {
      "id": "1",
      "name": "IEEE",
      "adminEmail": "ieee@university.com",
      "password": "ab123456",
      "description": "Tech society",
    },
    {
      "id": "2",
      "name": "ILC",
      "adminEmail": "ilc@university.com",
      "password": "ab123456",
      "description": "Islamic Learning Circle",
    },
    {
      "id": "3",
      "name": "Tech Society",
      "adminEmail": "tech@university.com",
      "password": "ab123456",
      "description": "Coding society",
    },
    {
      "id": "4",
      "name": "Sports Club",
      "adminEmail": "sports@university.com",
      "password": "ab123456",
      "description": "Sports society",
    },
    {
      "id": "5",
      "name": "Cultural Society",
      "adminEmail": "cultural@university.com",
      "password": "ab123456",
      "description": "Cultural society",
    },
  ];

  // Events (each belongs to a societyId)
  static List<Map<String, dynamic>> events = [
    {
      "id": "1",
      "title": "IEEE Conference",
      "societyId": "1",
      "societyName": "IEEE",
      "description":
          "Annual tech conference covering the latest in engineering.",
      "date": "Apr 10, 2026",
      "time": "10:00 AM",
      "venue": "Main Hall",
      "capacity": 200,
      "registeredCount": 45,
      "ticketPrice": "Free",
      "category": "Technical",
    },
    {
      "id": "2",
      "title": "Quran Night",
      "societyId": "2",
      "societyName": "ILC",
      "description": "An evening of recitation and reflection.",
      "date": "Apr 12, 2026",
      "time": "7:00 PM",
      "venue": "Islamic Center",
      "capacity": 100,
      "registeredCount": 30,
      "ticketPrice": "Free",
      "category": "Religious",
    },
    {
      "id": "3",
      "title": "AI Workshop",
      "societyId": "3",
      "societyName": "Tech Society",
      "description": "Learn the basics of Machine Learning and AI models.",
      "date": "Apr 15, 2026",
      "time": "2:00 PM",
      "venue": "CS Lab",
      "capacity": 50,
      "registeredCount": 20,
      "ticketPrice": "Rs.500",
      "category": "Technical",
    },
    {
      "id": "4",
      "title": "Cricket Tournament",
      "societyId": "4",
      "societyName": "Sports Club",
      "description": "Inter-department cricket matches. Show your skills!",
      "date": "Apr 18, 2026",
      "time": "9:00 AM",
      "venue": "Sports Complex",
      "capacity": 200,
      "registeredCount": 80,
      "ticketPrice": "Rs.300",
      "category": "Sports",
    },
    {
      "id": "5",
      "title": "Cultural Night",
      "societyId": "5",
      "societyName": "Cultural Society",
      "description": "Celebrate diversity with food, music, and performances.",
      "date": "Apr 20, 2026",
      "time": "7:00 PM",
      "venue": "Auditorium",
      "capacity": 500,
      "registeredCount": 250,
      "ticketPrice": "Rs.200",
      "category": "Cultural",
    },
  ];

  // --- Student Methods ---
  static bool studentLogin(String id, String password) {
    return students.any((s) => s["id"] == id && s["password"] == password);
  }

  static Map<String, dynamic>? getStudentById(String id) {
    try {
      return students.firstWhere((s) => s["id"] == id);
    } catch (e) {
      return null;
    }
  }

  static bool studentExists(String id) {
    return students.any((s) => s["id"] == id);
  }

  static void addStudent(Map<String, dynamic> student) {
    students.add(student);
  }

  // --- Society Admin Methods ---
  static bool societyAdminLogin(String email, String password) {
    return societies.any(
      (s) => s["adminEmail"] == email && s["password"] == password,
    );
  }

  static Map<String, dynamic>? getSocietyByEmail(String email) {
    try {
      return societies.firstWhere((s) => s["adminEmail"] == email);
    } catch (e) {
      return null;
    }
  }

  static List<Map<String, dynamic>> getEventsBySociety(String societyId) {
    return events.where((e) => e["societyId"] == societyId).toList();
  }

  // --- Registration Methods ---
  static void registerForEvent(String studentId, String eventId) {
    var student = getStudentById(studentId);
    if (student != null) {
      List<String> userEvents = List<String>.from(
        student["registeredEvents"] ?? [],
      );
      if (!userEvents.contains(eventId)) {
        userEvents.add(eventId);
        student["registeredEvents"] = userEvents;

        // Update event count
        var eventIndex = events.indexWhere((e) => e["id"] == eventId);
        if (eventIndex != -1) {
          events[eventIndex]["registeredCount"] =
              (events[eventIndex]["registeredCount"] as int) + 1;
        }
      }
    }
  }

  static void cancelRegistration(String studentId, String eventId) {
    var student = getStudentById(studentId);
    bool shouldDecrement = false;

    if (student != null) {
      List<String> userEvents = List<String>.from(
        student["registeredEvents"] ?? [],
      );
      if (userEvents.contains(eventId)) {
        userEvents.remove(eventId);
        student["registeredEvents"] = userEvents;
        shouldDecrement = true;
      }
    } else if (studentId.startsWith("Mock_")) {
      // Allow removal of ghost/mock students
      shouldDecrement = true;
    }
    
    if (shouldDecrement) {
      var eventIndex = events.indexWhere((e) => e["id"] == eventId);
      if (eventIndex != -1) {
        int updatedCount = (events[eventIndex]["registeredCount"] as int) - 1;
        events[eventIndex]["registeredCount"] = updatedCount < 0 ? 0 : updatedCount;
      }
    }
  }

  static List<Map<String, dynamic>> getStudentEvents(String studentId) {
    var student = getStudentById(studentId);
    if (student != null) {
      List<String> userEvents = List<String>.from(
        student["registeredEvents"] ?? [],
      );
      return events.where((e) => userEvents.contains(e["id"])).toList();
    }
    return [];
  }

  // --- Event Management Methods ---
  static List<Map<String, dynamic>> getAllEvents() {
    return events;
  }

  static void addEvent(Map<String, dynamic> newEvent) {
    events.add(newEvent);
  }

  static void updateEvent(String eventId, Map<String, dynamic> updatedEvent) {
    int index = events.indexWhere((e) => e["id"] == eventId);
    if (index != -1) {
      events[index] = updatedEvent;
    }
  }

  static void deleteEvent(String eventId) {
    events.removeWhere((e) => e["id"] == eventId);

    // Also remove this event from all students' registered list
    for (var student in students) {
      List<String> userEvents = List<String>.from(
        student["registeredEvents"] ?? [],
      );
      if (userEvents.contains(eventId)) {
        userEvents.remove(eventId);
        student["registeredEvents"] = userEvents;
      }
    }
  }

  // --- Admin Registration Viewing Methods ---
  static List<Map<String, dynamic>> getEventRegistrations(String eventId) {
    List<Map<String, dynamic>> actual = students.where((s) {
      List<String> userEvents = List<String>.from(s["registeredEvents"] ?? []);
      return userEvents.contains(eventId);
    }).toList();

    var ev = events.firstWhere((e) => e["id"] == eventId, orElse: () => {});
    int reportedCount = ev["registeredCount"] ?? 0;

    if (reportedCount > actual.length) {
      int dummyNeeded = reportedCount - actual.length;
      List<Map<String, dynamic>> dummies = List.generate(dummyNeeded, (i) => {
        "id": "Mock_${eventId}_$i",
        "name": "Guest Student ${i + 1}",
        "department": "Campus",
        "registeredEvents": [eventId],
      });
      return [...actual, ...dummies];
    }

    return actual;
  }

  static void removeStudentFromEvent(String studentId, String eventId) {
    cancelRegistration(studentId, eventId);
  }
}
