import 'package:flutter_test/flutter_test.dart';

import 'package:qyam_novers_mobile/app/core/network/mock/mock_database.dart';

void main() {
  final db = MockDatabase.instance;
  const base = 'http://localhost/qiam-api';

  String tokenFor(String phone) {
    final response = db.handle(
      method: 'POST',
      uri: Uri.parse('$base/api/MobAccounts/Login'),
      body: {
        'phoneNumber': phone,
        'password': MockDatabase.demoPassword,
      },
    );
    return response.body['data']['token'] as String;
  }

  test('logs in the demo student and teacher, rejects a wrong password', () {
    final student = db.handle(
      method: 'POST',
      uri: Uri.parse('$base/api/MobAccounts/Login'),
      body: {
        'phoneNumber': MockDatabase.studentPhone,
        'password': MockDatabase.demoPassword,
      },
    );
    expect(student.body['succeeded'], isTrue);
    expect(student.body['data']['isStudent'], isTrue);

    final wrong = db.handle(
      method: 'POST',
      uri: Uri.parse('$base/api/MobAccounts/Login'),
      body: '{"phoneNumber":"${MockDatabase.teacherPhone}","password":"0"}',
    );
    expect(wrong.body['succeeded'], isFalse);
  });

  test('refuses data requests without a token', () {
    final response = db.handle(
      method: 'GET',
      uri: Uri.parse('$base/api/MobWeekPrograms/GetFiltered'),
    );
    expect(response.statusCode, 401);
  });

  test('pages payments and keeps the totals', () {
    final token = 'Bearer ${tokenFor(MockDatabase.studentPhone)}';
    final page1 = db.handle(
      method: 'GET',
      uri: Uri.parse(
        '$base/api/MobPayments/GetFiltered?studyYear=x&pageSize=3&pageNumber=1&withPaging=true',
      ),
      authorization: token,
    );
    expect((page1.body['data']['dataList'] as List).length, 3);
    expect(page1.body['pagedList']['nextPage'], 2);
    expect(page1.body['data']['totalPaid'], greaterThan(0));

    final last = db.handle(
      method: 'GET',
      uri: Uri.parse(
        '$base/api/MobPayments/GetFiltered?studyYear=x&pageSize=3&pageNumber=3&withPaging=true',
      ),
      authorization: token,
    );
    expect(last.body['pagedList']['nextPage'], -1);
  });

  test('attendance has one record per day with no gaps', () {
    final token = 'Bearer ${tokenFor(MockDatabase.studentPhone)}';
    final now = DateTime.now();
    final response = db.handle(
      method: 'GET',
      uri: Uri.parse(
        '$base/api/MobAttendances/GetFiltered?studyYear=x&year=${now.year}&month=${now.month}',
      ),
      authorization: token,
    );
    final days = (response.body['data'] as List)
        .map((element) => element['day'] as int)
        .toList();
    expect(days, List.generate(now.day, (index) => index + 1));
  });

  test('done exams are in the past and have grades, new ones are ahead', () {
    final token = 'Bearer ${tokenFor(MockDatabase.studentPhone)}';
    Map<String, dynamic> exams(String status) => db
        .handle(
          method: 'GET',
          uri: Uri.parse(
            '$base/api/MobExams/GetFilteredStudent?studyYear=x&pageSize=50&pageNumber=1&withPaging=true&status=$status',
          ),
          authorization: token,
        )
        .body;

    final done = exams('done')['data'] as List;
    final upcoming = exams('new')['data'] as List;

    expect(
      done.every(
        (e) => DateTime.parse(e['dateAndTime']).isBefore(DateTime.now()),
      ),
      isTrue,
    );
    expect(done.every((e) => e['grade'] > 0), isTrue);
    expect(
      upcoming.every(
        (e) => DateTime.parse(e['dateAndTime']).isAfter(DateTime.now()),
      ),
      isTrue,
    );
  });

  test('teacher gets the teacher timetable', () {
    final token = 'Bearer ${tokenFor(MockDatabase.teacherPhone)}';
    final response = db.handle(
      method: 'GET',
      uri: Uri.parse(
        '$base/api/MobWeekPrograms/GetFiltered?studyYear=x&isStudent=false',
      ),
      authorization: token,
    );
    final classes = response.body['data'] as List;
    expect(classes, isNotEmpty);
    expect(
      classes.every((e) => e['teacherName'] == 'أ. سارة الخطيب'),
      isTrue,
    );
  });
}
