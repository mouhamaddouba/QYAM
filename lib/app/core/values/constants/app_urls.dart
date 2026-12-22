abstract class AppUrls {
  /// The original server (104.238.159.155) is offline, so the app answers
  /// requests locally from `MockDatabase` unless told otherwise:
  ///   flutter run --dart-define=USE_MOCK_API=false
  ///               --dart-define=API_BASE_URL=http://10.0.2.2:8080/qiam-api
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://104.238.159.155:4041/qiam-api',
  );

  /// Images may come as a path on the server or as a full url
  static String image(String path) =>
      path.startsWith('http') ? path : baseUrl + path;

  //region Accounts
  static String login() => '/api/MobAccounts/Login';
  //endregion Accounts

  /* region Dashboard */

  //region classes
  static String classes({
    required String studyYear,
    required bool isStudent,
  }) =>
      '/api/MobWeekPrograms/GetFiltered?studyYear=$studyYear&isStudent=$isStudent';

  //region payments
  static String payments({
    required String studyYear,
    required int pageSize,
    required int pageNumber,
    required bool withPaging,
  }) =>
      '/api/MobPayments/GetFiltered?studyYear=$studyYear&pageSize=$pageSize&pageNumber=$pageNumber&withPaging=$withPaging';

  //region attendances
  static String attendances({
    required String studyYear,
    required String year,
    required String month,
  }) =>
      '/api/MobAttendances/GetFiltered?studyYear=$studyYear&year=$year&month=$month';

  //region lates
  static String lates({
    required String studyYear,
    required int pageSize,
    required int pageNumber,
    required bool withPaging,
    required String toDate,
    required String fromDate,
  }) =>
      '/api/MobTeacherLates/GetFiltered?studyYear=$studyYear&pageSize=$pageSize&pageNumber=$pageNumber&withPaging=$withPaging&toDate=$toDate&fromDate=$fromDate';

  //region students exams
  static String studentExams({
    required String studyYear,
    required int pageSize,
    required int pageNumber,
    required bool withPaging,
    required String status,
  }) =>
      '/api/MobExams/GetFilteredStudent?culture=ar-SY&studyYear=$studyYear&pageSize=$pageSize&pageNumber=$pageNumber&withPaging=$withPaging&status=$status';

  //region teacher exams
  static String teacherExams({
    required String studyYear,
    required int pageSize,
    required int pageNumber,
    required bool withPaging,
    required String status,
  }) =>
      '/api/MobExams/GetFiltered?studyYear=$studyYear&pageSize=$pageSize&pageNumber=$pageNumber&withPaging=$withPaging&status=$status';

  /* endregion Dashboard */

  //region Profile
  static String profile() => '/api/MobUsers/Update';
  //endregion Profile

  //region Notifications
  static String notification({
    required String studyYear,
    required int pageSize,
    required int pageNumber,
    required bool withPaging,
  }) =>
      '/api/MobNotifications/GetFiltered?studyYear=$studyYear&pageSize=$pageSize&pageNumber=$pageNumber&withPaging=$withPaging';
  //endregion Notifications
}
