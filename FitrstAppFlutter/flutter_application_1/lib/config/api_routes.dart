abstract final class ApiRoutes {
  static const login = '/login';
  static const register = '/register';
  static const colors = '/colors';
  static const taskLists = '/task-lists';
  static const tasks = '/tasks';

  static String taskListById(int id) => '$taskLists/$id';

  static String tasksByTaskList(int taskListId) => '$taskLists/$taskListId/tasks';

  static String taskById(int id) => '$tasks/$id';
}
