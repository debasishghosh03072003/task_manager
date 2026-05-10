/// Application-wide string constants: route names, labels, messages.
class AppConstants {
  AppConstants._();

  // ─── App Info ──────────────────────────────────────────────────
  static const String appName = 'TaskFlow';
  static const String appTagline = 'Stay Organized. Stay Productive.';

  // ─── Route Names ───────────────────────────────────────────────
  static const String routeFirebaseConnected = '/firebase-connected';
  static const String routeSplash = '/splash';
  static const String routeLogin = '/login';
  static const String routeSignup = '/signup';
  static const String routeHome = '/home';

  // ─── Firestore Collections ─────────────────────────────────────
  static const String collectionTasks = 'tasks';
  static const String collectionUsers = 'users';

  // ─── Task Statuses ─────────────────────────────────────────────
  static const String statusPending = 'pending';
  static const String statusCompleted = 'completed';


  // ─── Validation Messages ───────────────────────────────────────
  static const String validEmailRequired = 'Please enter your email';
  static const String validEmailInvalid = 'Please enter a valid email address';
  static const String validPasswordRequired = 'Please enter your password';
  static const String validPasswordLength =
      'Password must be at least 6 characters';
  static const String validNameRequired = 'Please enter your name';
  static const String validTitleRequired = 'Please enter a task title';
  static const String validDescriptionRequired =
      'Please enter a task description';
  static const String validDateRequired = 'Please select a due date';
  static const String validPasswordMatch = 'Passwords do not match';

  // ─── Snackbar Messages ─────────────────────────────────────────
  static const String snackTaskAdded = '✅ Task added successfully!';
  static const String snackTaskUpdated = '✏️ Task updated successfully!';
  static const String snackTaskDeleted = '🗑️ Task deleted successfully!';
  static const String snackTaskCompleted = '🎉 Task marked as completed!';
  static const String snackTaskPending = '🔄 Task marked as pending!';
  static const String snackLogout = '👋 Logged out successfully!';
  static const String snackLoginSuccess = '👋 Welcome back!';
  static const String snackSignupSuccess = '🎉 Account created successfully!';

  // ─── Error Messages ────────────────────────────────────────────
  static const String errorGeneric =
      'Something went wrong. Please try again.';
  static const String errorNetwork =
      'No internet connection. Please check your network.';
  static const String errorUserNotFound =
      'No user found with this email. Please sign up.';
  static const String errorWrongPassword = 'Incorrect password. Try again.';
  static const String errorEmailInUse =
      'This email is already registered. Please log in.';
  static const String errorWeakPassword =
      'Password is too weak. Use at least 6 characters.';

  // ─── UI Labels ─────────────────────────────────────────────────
  static const String labelDelete = 'Delete';
  static const String labelCancel = 'Cancel';
  static const String labelEdit = 'Edit';
  static const String labelSave = 'Save';
  static const String labelAdd = 'Add';
  static const String labelConfirm = 'Confirm';
  static const String labelLogout = 'Logout';

  // ─── Dialog ────────────────────────────────────────────────────
  static const String dialogDeleteTitle = 'Delete Task';
  static const String dialogDeleteMessage =
      'Are you sure you want to delete this task? This action cannot be undone.';
  static const String dialogLogoutTitle = 'Logout';
  static const String dialogLogoutMessage =
      'Are you sure you want to log out?';
}
