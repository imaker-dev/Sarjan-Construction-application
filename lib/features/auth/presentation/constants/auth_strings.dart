class AuthStrings {
  AuthStrings._();

  static const String activateInviteAccount =
      'Have an invite code? Activate account';

  static const String twoFactorVerification = 'Two-Factor Verification';
  static const String enterVerificationCode = 'Enter Verification Code';
  static const String yourEmailFallback = 'your email';
  static const String codeExpiredResend = 'Code expired — please resend';
  static const String sixDigitOtpLabel = '6-Digit OTP Code';
  static const String otpHint = '000000';
  static const String enterSixDigitOtpError =
      'Enter the 6-digit verification code';
  static const String verifyAndSignIn = 'Verify & Sign In';
  static const String resendVerificationCode = 'Resend verification code';

  static String codeSentTo(String maskedEmail) =>
      'We sent a 6-digit code to $maskedEmail';
  static String expiresIn(String duration) => 'Expires in $duration';
  static String resendCodeIn(int seconds) => 'Resend code in ${seconds}s';

  static const String acceptInvitation = 'Accept Invitation';
  static const String verifyingInvitation = 'Verifying your invitation...';
  static const String invalidInviteFallback =
      'This invitation link is invalid or expired. Please contact your manager to resend the invite.';
  static const String enterInvitationCode = 'Enter Invitation Code';
  static const String enterInviteSubtitle =
      'Paste the one-time claim code from your invitation email to activate your account.';
  static const String invitationCodeLabel = 'Invitation Code';
  static const String invitationCodeHint = 'Paste 64-character invite code';
  static const String enterInvitationCodeError =
      'Please enter your invitation code';
  static const String verifyInvitation = 'Verify Invitation';
  static const String invitationUnavailable = 'Invitation Unavailable';
  static const String enterAnotherCode = 'Enter Another Code';
  static const String backToSignIn = 'Back to Sign In';
  static const String newPasswordLabel = 'New Password';
  static const String newPasswordHint = 'Minimum 8 characters';
  static const String passwordMinError =
      'Password must be at least 8 characters';
  static const String passwordMaxError =
      'Password must be at most 128 characters';
  static const String confirmPasswordLabel = 'Confirm Password';
  static const String confirmPasswordHint = 'Re-enter your password';
  static const String passwordsDoNotMatch = 'Passwords do not match';
  static const String activateAndSignIn = 'Activate & Sign In';

  static const String disableTwoFactorTitle = 'Disable Two-Factor Auth?';
  static const String disableTwoFactorMessage =
      'Your account will no longer require an email OTP code when signing in.';
  static const String disableAction = 'Disable';
  static const String twoFactorAuthentication = 'Two-Factor Authentication';
  static const String checkingMfaStatus = 'Checking MFA status...';
  static const String mfaProtectedSubtitle =
      'Protect your account with email OTP';
  static String mfaEnabledWithType(String type) => 'Enabled ($type)';
  static const String defaultMfaType = 'EMAIL_OTP';
  static const String changePassword = 'Change Password';

  static const String currentPassword = 'Current Password';
  static const String requiredField = 'Required';
  static const String min8Chars = 'Minimum 8 characters';
  static const String max128Chars = 'Maximum 128 characters';
  static const String confirmNewPassword = 'Confirm New Password';
  static const String cancel = 'Cancel';
  static const String update = 'Update';

  static const String verifyEmailOtp = 'Verify Email OTP';
  static const String sixDigitCode = '6-Digit Code';
  static const String enter6DigitCode = 'Enter 6-digit code';
  static const String verifyAndEnable = 'Verify & Enable';
  static String verifyEmailOtpPrompt(String maskedEmail) =>
      'Enter the 6-digit code sent to $maskedEmail to enable Two-Factor Authentication.';

  static const String profileTitle = 'My Profile';
  static const String personalAndContact = 'Personal & Contact';
  static const String organizationAndDepartment = 'Organization & Department';
  static const String assignmentsAndAccess = 'Assignments & Access';
  static const String employeeCodeLabel = 'Employee Code';
  static const String designationLabel = 'Designation';
  static const String tradeCategoryLabel = 'Trade Category';
  static const String joiningDateLabel = 'Joining Date';
  static const String contactEmailLabel = 'Contact Email';
  static const String contactPhoneLabel = 'Contact Phone';
  static const String loginIdLabel = 'Login ID';
  static const String companyLabel = 'Company';
  static const String primaryDepartmentLabel = 'Primary Department';
  static const String departmentsLabel = 'Departments';
  static const String roleLabel = 'Role';
  static const String functionalRoleLabel = 'Functional Role';
  static const String permissionsLabel = 'Permissions';
  static const String operationsLabel = 'Operations';
  static const String searchAccessHint = 'Search by name or key...';
  static const String noMatchingItems = 'No items found.';
  static const String granted = 'GRANTED';
  static const String accessKeyLabel = 'Access Key';
  static const String moduleLabel = 'Module';
  static const String statusLabel = 'Status';

  static const String documentsSection = 'Documents';
  static const String uploadDocument = 'Upload Document';
  static const String uploadDocumentSubtitle =
      'Upload certificates, licences, or ID documents';
  static const String employeeIdUnavailable =
      'Employee profile ID is not available for this account.';
  static const String documentUploadedSuccess =
      'Document uploaded successfully.';
}
