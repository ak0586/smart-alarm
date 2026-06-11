abstract final class AppStrings {
  // App
  static const appName = 'Smart Alarm';
  static const appTagline = 'Wake up to what matters';

  // Auth — General
  static const signIn = 'Sign In';
  static const signUp = 'Sign Up';
  static const logout = 'Log Out';
  static const logoutConfirmTitle = 'Log out?';
  static const logoutConfirmBody = 'You will be signed out of your account.';
  static const cancel = 'Cancel';
  static const confirm = 'Confirm';
  static const orContinueWith = 'or continue with';

  // Auth — Login
  static const loginHeadline = 'Welcome back';
  static const loginSubtitle = 'Sign in to sync your alarms';
  static const emailLabel = 'Email address';
  static const emailHint = 'you@example.com';
  static const passwordLabel = 'Password';
  static const passwordHint = 'Enter your password';
  static const forgotPassword = 'Forgot password?';
  static const noAccountPrompt = "Don't have an account? ";
  static const createAccount = 'Create account';

  // Auth — Register
  static const registerHeadline = 'Create account';
  static const registerSubtitle = 'Join Smart Alarm for free';
  static const confirmPasswordLabel = 'Confirm password';
  static const confirmPasswordHint = 'Re-enter your password';
  static const alreadyHaveAccount = 'Already have an account? ';
  static const backToLogin = 'Sign in';

  // Auth — Forgot Password
  static const forgotHeadline = 'Reset password';
  static const forgotSubtitle = "Enter your email and we'll send a reset link";
  static const sendResetLink = 'Send reset link';
  static const resetEmailSent = 'Reset email sent! Check your inbox.';
  static const backToSignIn = 'Back to sign in';

  // Validation
  static const emailRequired = 'Email is required';
  static const emailInvalid = 'Enter a valid email address';
  static const passwordRequired = 'Password is required';
  static const passwordTooShort = 'Password must be at least 8 characters';
  static const passwordWeak = 'Include numbers and special characters';
  static const passwordsMismatch = "Passwords don't match";
  static const labelRequired = 'Alarm label is required';
  static const labelTooLong = 'Label must be 50 characters or fewer';

  // Auth Errors
  static const authInvalidCredentials = 'Invalid email or password';
  static const authUserNotFound = 'No account found with this email';
  static const authEmailInUse = 'This email is already registered';
  static const authWeakPassword = 'Please choose a stronger password';
  static const authNetworkError = 'Network error — check your connection';
  static const authGenericError = 'Something went wrong. Please try again';
  static const authTooManyRequests = 'Too many attempts. Try again later';

  // Home
  static const greetingMorning = 'Good morning';
  static const greetingAfternoon = 'Good afternoon';
  static const greetingEvening = 'Good evening';
  static const greetingNight = 'Good night';
  static const nextAlarm = 'Next alarm';
  static const noAlarmsSet = 'No alarms set';
  static const noAlarmsSubtitle = 'Tap + to schedule your first alarm';
  static const activeAlarms = 'active';
  static const totalAlarms = 'total';
  static const alarmRings = 'Rings in';
  static const alarmRingsIn = 'rings in';

  // Alarm
  static const newAlarm = 'New Alarm';
  static const editAlarm = 'Edit Alarm';
  static const deleteAlarm = 'Delete';
  static const saveAlarm = 'Save alarm';
  static const alarmLabel = 'Alarm label';
  static const alarmLabelHint = 'e.g. Morning workout';
  static const repeatDays = 'Repeat';
  static const noRepeat = 'One time';
  static const deleteAlarmTitle = 'Delete alarm?';
  static const deleteAlarmBody = 'This alarm will be permanently removed.';
  static const alarmCreated = 'Alarm created';
  static const alarmUpdated = 'Alarm updated';
  static const alarmDeleted = 'Alarm deleted';

  // Days
  static const monday = 'Mon';
  static const tuesday = 'Tue';
  static const wednesday = 'Wed';
  static const thursday = 'Thu';
  static const friday = 'Fri';
  static const saturday = 'Sat';
  static const sunday = 'Sun';

  // Settings
  static const settings = 'Settings';
  static const appearance = 'Appearance';
  static const darkMode = 'Dark mode';
  static const darkModeSubtitle = 'Switch between light and dark theme';
  static const notifications = 'Notifications';
  static const notificationPermission = 'Notification permission';
  static const permissionGranted = 'Granted';
  static const permissionDenied = 'Denied — tap to enable';
  static const account = 'Account';
  static const version = 'Version';

  // Errors — General
  static const networkError = 'No internet connection';
  static const genericError = 'An unexpected error occurred';
  static const retryLabel = 'Retry';
  static const dismissLabel = 'Dismiss';

  // Notifications
  static const alarmNotifTitle = 'Smart Alarm';
  static const snoozeAction = 'Snooze 5 min';
  static const dismissAction = 'Dismiss';

  // Account Deletion & Social Login
  static const deleteAccount = 'Delete Account';
  static const deleteAccountSubtitle = 'Permanently remove your account and alarm data';
  static const deleteAccountConfirmTitle = 'Delete Account?';
  static const deleteAccountConfirmBody = 'Are you sure you want to permanently delete your account and all alarm data? This action cannot be undone.';
  static const googleSignIn = 'Sign in with Google';
  static const googleSignUp = 'Sign up with Google';
}
