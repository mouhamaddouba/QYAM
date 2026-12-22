// Pure Dart (no Flutter imports) so it can be shared between:
//  1. The app's offline mock interceptor (MockApiInterceptor).
//  2. The standalone mock server in /backend (dart run backend/bin/server.dart).
//
// It mirrors the contract of the original "qiam-api" ASP.NET backend:
// every response is wrapped in { succeeded, key, message, pagedList, data }.

import 'dart:convert';
import 'dart:math';

class MockResponse {
  final int statusCode;
  final Map<String, dynamic> body;

  const MockResponse({
    required this.statusCode,
    required this.body,
  });
}

class MockDatabase {
  MockDatabase._();

  static final MockDatabase instance = MockDatabase._();

  //region Demo accounts

  static const String studentPhone = '0911111111';
  static const String teacherPhone = '0922222222';
  static const String demoPassword = '123456';

  static const String _studentToken = 'qyam-mock-token-student';
  static const String _teacherToken = 'qyam-mock-token-teacher';

  final Map<String, dynamic> _student = {
    'id': 'stu-0001',
    'nickName': 'أحمد الحلبي',
    'phoneNumber': studentPhone,
    'email': 'ahmad@qyam.school',
    'tel': '021-2234567',
    'fcmToken': '',
    'token': _studentToken,
    'isStudent': true,
    'isManager': false,
    'isSupervisor': false,
    'image': '',
    'isTeacher': false,
    'isStaff': false,
    'isAccounter': false,
    'whatsapp': '0911111111',
    'fatherName': 'محمود الحلبي',
    'fatherMobile': '0933333333',
    'fatherJob': 'مهندس مدني',
    'motherName': 'ريم الأحمد',
    'motherMobile': '0944444444',
    'motherJob': 'مدرّسة',
    'parentsWhatsapp': '0933333333',
    'supervisor': 'أ. خالد السيد',
    'staffCertificate': '',
    'staffJob': '',
    'groupId': 1,
  };

  final Map<String, dynamic> _teacher = {
    'id': 'tch-0001',
    'nickName': 'أ. سارة الخطيب',
    'phoneNumber': teacherPhone,
    'email': 'sara@qyam.school',
    'tel': '021-2239876',
    'fcmToken': '',
    'token': _teacherToken,
    'isStudent': false,
    'isManager': false,
    'isSupervisor': false,
    'image': '',
    'isTeacher': true,
    'isStaff': true,
    'isAccounter': false,
    'whatsapp': '0922222222',
    'fatherName': '',
    'fatherMobile': '',
    'fatherJob': '',
    'motherName': '',
    'motherMobile': '',
    'motherJob': '',
    'parentsWhatsapp': '',
    'supervisor': '',
    'staffCertificate': 'إجازة في الرياضيات',
    'staffJob': 'مدرّسة رياضيات',
    'groupId': 0,
  };

  //endregion Demo accounts

  //region Static data

  static const List<String> _weekDays = [
    'السبت',
    'الأحد',
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
  ];

  static const List<String> _periods = [
    '08:00 - 08:45',
    '08:50 - 09:35',
    '09:45 - 10:30',
    '10:40 - 11:25',
    '11:35 - 12:20',
    '12:30 - 13:15',
  ];

  static const List<String> _subjects = [
    'الرياضيات',
    'الفيزياء',
    'الكيمياء',
    'اللغة العربية',
    'اللغة الإنكليزية',
    'العلوم',
    'التربية الإسلامية',
    'المعلوماتية',
  ];

  static const List<String> _teachers = [
    'أ. سارة الخطيب',
    'أ. عمر الشامي',
    'أ. لينا حداد',
    'أ. يوسف العلي',
    'أ. هبة القاسم',
    'أ. باسل نعمان',
    'أ. منى درويش',
    'أ. فادي الحسن',
  ];

  static const List<String> _groups = [
    'التاسع - شعبة أ',
    'التاسع - شعبة ب',
    'العاشر - شعبة أ',
    'الحادي عشر العلمي',
  ];

  //endregion Static data

  //region Public API

  MockResponse handle({
    required String method,
    required Uri uri,
    Object? body,
    String? authorization,
  }) {
    final path = uri.path.toLowerCase();
    final query = uri.queryParameters;

    if (path.endsWith('/api/mobaccounts/login')) {
      return _login(body);
    }

    final user = _userFromToken(authorization);

    if (user == null) {
      return _fail(
        401,
        'Unauthorized',
      );
    }

    final isStudent = user['isStudent'] == true;

    if (path.endsWith('/api/mobweekprograms/getfiltered')) {
      return _ok(
        data: isStudent ? _studentClasses() : _teacherClasses(),
      );
    }

    if (path.endsWith('/api/mobpayments/getfiltered')) {
      return _payments(
        query: query,
        isStudent: isStudent,
      );
    }

    if (path.endsWith('/api/mobattendances/getfiltered')) {
      return _attendances(query);
    }

    if (path.endsWith('/api/mobteacherlates/getfiltered')) {
      return _lates(query);
    }

    if (path.endsWith('/api/mobexams/getfilteredstudent') ||
        path.endsWith('/api/mobexams/getfiltered')) {
      return _exams(
        query: query,
        isStudent: isStudent,
      );
    }

    if (path.endsWith('/api/mobnotifications/getfiltered')) {
      return _notifications(query);
    }

    if (path.endsWith('/api/mobusers/update')) {
      return _updateProfile(
        user: user,
        body: body,
      );
    }

    return _fail(
      404,
      'Not found: ${uri.path}',
    );
  }

  /// Health check page for the standalone server.
  Map<String, dynamic> health() => {
        'name': 'qyam-mock-api',
        'status': 'ok',
        'time': DateTime.now().toIso8601String(),
        'accounts': {
          'student': {
            'phoneNumber': studentPhone,
            'password': demoPassword,
          },
          'teacher': {
            'phoneNumber': teacherPhone,
            'password': demoPassword,
          },
        },
      };

  //endregion Public API

  //region Auth

  MockResponse _login(Object? body) {
    final data = _bodyAsMap(body);
    final phone = (data['phoneNumber'] ?? '').toString().trim();
    final password = (data['password'] ?? '').toString();

    if (password != demoPassword) {
      return _ok(
        succeeded: false,
        message: 'رقم الهاتف أو كلمة المرور غير صحيحة',
      );
    }

    if (phone == studentPhone) {
      return _ok(
        data: Map<String, dynamic>.from(_student),
      );
    }

    if (phone == teacherPhone) {
      return _ok(
        data: Map<String, dynamic>.from(_teacher),
      );
    }

    return _ok(
      succeeded: false,
      message: 'رقم الهاتف أو كلمة المرور غير صحيحة',
    );
  }

  Map<String, dynamic>? _userFromToken(String? authorization) {
    final token = (authorization ?? '').replaceFirst('Bearer ', '').trim();

    if (token == _studentToken) {
      return _student;
    }

    if (token == _teacherToken) {
      return _teacher;
    }

    return null;
  }

  MockResponse _updateProfile({
    required Map<String, dynamic> user,
    Object? body,
  }) {
    final data = _bodyAsMap(body);

    for (final key in data.keys) {
      if (user.containsKey(key) && data[key] is String) {
        user[key] = data[key];
      }
    }

    return _ok(
      data: Map<String, dynamic>.from(user),
      message: 'تم حفظ التعديلات',
    );
  }

  //endregion Auth

  //region Classes

  List<Map<String, dynamic>> _studentClasses() {
    final result = <Map<String, dynamic>>[];
    var id = 1;

    for (var day = 0; day < _weekDays.length; day++) {
      // Thursday is a shorter day
      final periods = day == 5 ? 4 : _periods.length;

      for (var period = 0; period < periods; period++) {
        final subjectIndex = (day * 3 + period * 5) % _subjects.length;

        result.add(
          _classJson(
            id: id++,
            day: day,
            period: period,
            subjectIndex: subjectIndex,
            teacherName: _teachers[subjectIndex],
            groupIndex: 0,
          ),
        );
      }
    }

    return result;
  }

  List<Map<String, dynamic>> _teacherClasses() {
    final result = <Map<String, dynamic>>[];
    var id = 100;

    for (var day = 0; day < _weekDays.length; day++) {
      for (var period = 0; period < _periods.length; period++) {
        // The teacher has a free period every few slots
        if ((day + period) % 3 == 2) {
          continue;
        }

        result.add(
          _classJson(
            id: id++,
            day: day,
            period: period,
            subjectIndex: 0,
            teacherName: _teacher['nickName'],
            groupIndex: (day + period) % _groups.length,
          ),
        );
      }
    }

    return result;
  }

  Map<String, dynamic> _classJson({
    required int id,
    required int day,
    required int period,
    required int subjectIndex,
    required String teacherName,
    required int groupIndex,
  }) =>
      {
        'id': id,
        'durationId': period + 1,
        'studyYear': '2023 - 2024',
        'day': '${day + 1}',
        'dayLabel': _weekDays[day],
        'groupId': groupIndex + 1,
        'subjectId': subjectIndex + 1,
        'subjectName': _subjects[subjectIndex],
        'groupFullName': _groups[groupIndex],
        'teacherId': 'tch-${(subjectIndex + 1).toString().padLeft(4, '0')}',
        'deletedAt': null,
        'duration': _periods[period],
        'teacherName': teacherName,
        'groupName': _groups[groupIndex],
        'studyLevelName': _groups[groupIndex].split(' - ').first,
        'groupGender': 'ذكور',
      };

  //endregion Classes

  //region Payments

  MockResponse _payments({
    required Map<String, String> query,
    required bool isStudent,
  }) {
    final now = DateTime.now();
    final all = <Map<String, dynamic>>[];

    final count = isStudent ? 7 : 12;
    final amount = isStudent ? 150000 : 850000;

    for (var i = 0; i < count; i++) {
      final date = DateTime(now.year, now.month - i, isStudent ? 5 : 28, 10);
      final due = DateTime(date.year, date.month, 1);

      all.add({
        'id': i + 1,
        'payNo': 1000 + count - i,
        'pay': amount + (isStudent ? 0 : (i % 3) * 25000),
        'dateAndTime': date.toIso8601String(),
        'notes': isStudent
            ? (i == 0 ? 'دفعة الشهر الحالي' : 'قسط شهري - تم الدفع نقداً')
            : (i % 3 == 0 ? 'راتب شهري مع مكافأة' : 'راتب شهري'),
        'studyYear': '2023 - 2024',
        'shouldPaidDate': _date(due),
        'deletedAt': null,
      });
    }

    final totalPaid = all.fold<int>(
      0,
      (sum, element) => sum + (element['pay'] as int),
    );
    final totalShouldPaid = isStudent ? amount * 10 : totalPaid;

    final page = _page(
      all,
      query,
    );

    return _ok(
      data: {
        'totalPaid': totalPaid,
        'totalShouldPaid': totalShouldPaid,
        'totalRemainPaid': totalShouldPaid - totalPaid,
        'dataList': page.items,
      },
      pagedList: page.pagedList,
    );
  }

  //endregion Payments

  //region Attendances

  MockResponse _attendances(Map<String, String> query) {
    final now = DateTime.now();
    final year = int.tryParse(query['year'] ?? '') ?? now.year;
    final month = int.tryParse(query['month'] ?? '') ?? now.month;

    final firstOfMonth = DateTime(year, month);
    final result = <Map<String, dynamic>>[];

    // No data for future months
    if (firstOfMonth.isAfter(now)) {
      return _ok(
        data: result,
      );
    }

    final daysInMonth = DateTime(year, month + 1, 0).day;
    final isCurrentMonth = year == now.year && month == now.month;
    final lastDay = isCurrentMonth ? now.day : daysInMonth;

    // The calendar expects one record per day, without gaps
    for (var day = 1; day <= lastDay; day++) {
      final date = DateTime(year, month, day, 8);
      final seed = year * 400 + month * 31 + day;

      String value;
      String note = '';

      if (date.weekday == DateTime.friday) {
        value = 'NA';
      } else if (seed % 11 == 0) {
        value = 'a';
        note = seed % 2 == 0 ? 'غياب بعذر مرضي' : 'غياب بدون عذر';
      } else {
        value = 'p';
      }

      result.add({
        'id': seed,
        'deletedAt': null,
        'value': value,
        'note': note,
        'dateAndTime': date.toIso8601String(),
        'durationId': null,
        'day': day,
        'dayOfWeek': _arabicWeekday(date.weekday),
      });
    }

    return _ok(
      data: result,
    );
  }

  //endregion Attendances

  //region Lates

  MockResponse _lates(Map<String, String> query) {
    final now = DateTime.now();
    final from = DateTime.tryParse(query['fromDate'] ?? '');
    final to = DateTime.tryParse(query['toDate'] ?? '');

    final all = <Map<String, dynamic>>[];
    var id = 1;

    for (var i = 1; i <= 90; i++) {
      final date = now.subtract(Duration(days: i));

      if (date.weekday == DateTime.friday || i % 6 != 0) {
        continue;
      }

      final dateTime = DateTime(date.year, date.month, date.day, 8, 5 + i % 20);

      if (from != null && dateTime.isBefore(from)) {
        continue;
      }

      if (to != null && dateTime.isAfter(to.add(const Duration(days: 1)))) {
        continue;
      }

      all.add({
        'id': id++,
        'minutes': 5 + (i * 7) % 25,
        'dateAndTime': dateTime.toIso8601String(),
        'teacherId': _teacher['id'],
        'day': dateTime.day,
        'deletedAt': null,
      });
    }

    final page = _page(
      all,
      query,
    );

    return _ok(
      data: page.items,
      pagedList: page.pagedList,
    );
  }

  //endregion Lates

  //region Exams

  MockResponse _exams({
    required Map<String, String> query,
    required bool isStudent,
  }) {
    final isDone = (query['status'] ?? 'new').toLowerCase() == 'done';
    final now = DateTime.now();
    final random = Random(isDone ? 7 : 3);
    final all = <Map<String, dynamic>>[];

    const types = ['مذاكرة', 'امتحان', 'اختبار شفهي', 'سبر'];

    for (var i = 0; i < 14; i++) {
      final subjectIndex = isStudent ? (i * 3) % _subjects.length : 0;
      final daysOffset = isDone ? -(i * 4 + 2) : (i * 3 + 1);
      final date = DateTime(
        now.year,
        now.month,
        now.day + daysOffset,
        9 + i % 3,
      );
      final maxMark = i % 3 == 0 ? 100 : 50;
      final grade = isDone ? (maxMark * (0.55 + random.nextDouble() * 0.45)).round() : 0;

      all.add({
        'id': (isDone ? 500 : 900) + i,
        'name': '${types[i % types.length]} ${_subjects[subjectIndex]}',
        'deletedAt': null,
        'type': types[i % types.length],
        'subjectId': subjectIndex + 1,
        'subjectName': _subjects[subjectIndex],
        'dateAndTime': date.toIso8601String(),
        'teacherName': _teachers[subjectIndex],
        'grade': grade,
        'adminNote': isDone && i % 4 == 0 ? 'أداء ممتاز، استمر' : '',
        'teacherNote': isDone
            ? (grade >= maxMark * 0.85
                ? 'علامة رائعة'
                : 'يحتاج إلى مراجعة بعض الفقرات')
            : 'المقرر: الوحدة ${i % 5 + 1}',
        'maxMark': maxMark,
      });
    }

    final page = _page(
      all,
      query,
    );

    return _ok(
      data: page.items,
      pagedList: page.pagedList,
    );
  }

  //endregion Exams

  //region Notifications

  MockResponse _notifications(Map<String, String> query) {
    final now = DateTime.now();

    const items = [
      [
        'بدء امتحانات الفصل الأول',
        'نعلمكم ببدء امتحانات الفصل الدراسي الأول يوم الأحد القادم، يرجى الالتزام بالمواعيد والحضور قبل ربع ساعة.',
        'امتحانات',
      ],
      [
        'رحلة علمية إلى المتحف الوطني',
        'تنظم المدرسة رحلة علمية لطلاب الصف التاسع يوم الخميس، يرجى إحضار موافقة ولي الأمر.',
        'أنشطة',
      ],
      [
        'اجتماع أولياء الأمور',
        'ندعو أولياء الأمور الكرام لحضور الاجتماع الدوري يوم السبت الساعة العاشرة صباحاً في قاعة المدرسة.',
        'إدارة',
      ],
      [
        'تذكير بموعد القسط الشهري',
        'نذكّركم بأن موعد تسديد القسط الشهري هو بداية كل شهر، شكراً لتعاونكم.',
        'مالية',
      ],
      [
        'تكريم الطلاب المتفوقين',
        'تهنئ إدارة المدرسة الطلاب المتفوقين في المذاكرات الشهرية وسيتم تكريمهم في الحفل الختامي.',
        'تكريم',
      ],
      [
        'عطلة رسمية',
        'تعطل المدرسة يوم الإثنين القادم بمناسبة العطلة الرسمية، ويستأنف الدوام يوم الثلاثاء.',
        'إدارة',
      ],
      [
        'مسابقة المعلوماتية',
        'باب التسجيل مفتوح لمسابقة البرمجة المدرسية حتى نهاية الأسبوع، سجّل عند مشرف الصف.',
        'أنشطة',
      ],
    ];

    final all = <Map<String, dynamic>>[];

    for (var i = 0; i < items.length * 2; i++) {
      final item = items[i % items.length];

      all.add({
        'id': i + 1,
        'title': item[0],
        'image': i % 3 == 0 ? 'https://picsum.photos/seed/qyam$i/800/500' : '',
        'content': item[1],
        'topic': item[2],
        'addDate': now.subtract(Duration(hours: i * 19 + 2)).toIso8601String(),
        'senderName': 'إدارة مدرسة قيام',
        'senderEmail': 'admin@qyam.school',
        'isSpecificParent': i % 4 == 0,
      });
    }

    final page = _page(
      all,
      query,
    );

    return _ok(
      data: page.items,
      pagedList: page.pagedList,
    );
  }

  //endregion Notifications

  //region Helpers

  MockResponse _ok({
    Object? data,
    bool succeeded = true,
    String message = '',
    Map<String, dynamic>? pagedList,
  }) =>
      MockResponse(
        statusCode: 200,
        body: {
          'succeeded': succeeded,
          'key': '',
          'message': message,
          'pagedList': pagedList,
          'data': data,
        },
      );

  MockResponse _fail(int statusCode, String message) => MockResponse(
        statusCode: statusCode,
        body: {
          'succeeded': false,
          'key': '',
          'message': message,
          'pagedList': null,
          'data': null,
        },
      );

  _Page _page(
    List<Map<String, dynamic>> all,
    Map<String, String> query,
  ) {
    final withPaging = (query['withPaging'] ?? 'true') == 'true';
    final pageSize = max(1, int.tryParse(query['pageSize'] ?? '') ?? 10);
    final pageNumber = max(1, int.tryParse(query['pageNumber'] ?? '') ?? 1);

    if (!withPaging) {
      return _Page(
        items: all,
        pagedList: _pagedList(
          total: all.length,
          pageSize: all.length,
          pageNumber: 1,
          withPaging: false,
        ),
      );
    }

    final start = min((pageNumber - 1) * pageSize, all.length);
    final end = min(start + pageSize, all.length);

    return _Page(
      items: all.sublist(start, end),
      pagedList: _pagedList(
        total: all.length,
        pageSize: pageSize,
        pageNumber: pageNumber,
        withPaging: true,
      ),
    );
  }

  Map<String, dynamic> _pagedList({
    required int total,
    required int pageSize,
    required int pageNumber,
    required bool withPaging,
  }) {
    final totalPages = max(1, (total / max(1, pageSize)).ceil());

    return {
      'totalRecords': total,
      'pageSize': pageSize,
      'pageNumber': pageNumber,
      'firstPage': 1,
      'lastPage': totalPages,
      'previousPage': pageNumber > 1 ? pageNumber - 1 : -1,
      'nextPage': pageNumber < totalPages ? pageNumber + 1 : -1,
      'totalPages': totalPages,
      'firstItem': total == 0 ? 0 : (pageNumber - 1) * pageSize + 1,
      'lastItem': min(pageNumber * pageSize, total),
      'withPaging': withPaging,
    };
  }

  Map<String, dynamic> _bodyAsMap(Object? body) {
    if (body is Map) {
      return body.map(
        (key, value) => MapEntry(key.toString(), value),
      );
    }

    if (body is String && body.isNotEmpty) {
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map) {
          return decoded.map(
            (key, value) => MapEntry(key.toString(), value),
          );
        }
      } catch (_) {
        return {};
      }
    }

    return {};
  }

  String _date(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _arabicWeekday(int weekday) => const [
        'الإثنين',
        'الثلاثاء',
        'الأربعاء',
        'الخميس',
        'الجمعة',
        'السبت',
        'الأحد',
      ][weekday - 1];

  //endregion Helpers
}

class _Page {
  final List<Map<String, dynamic>> items;
  final Map<String, dynamic> pagedList;

  const _Page({
    required this.items,
    required this.pagedList,
  });
}
