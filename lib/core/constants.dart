/// Admin accounts use emails ending with this suffix (e.g. nismal@admin.com).
const String adminEmailSuffix = '@admin.com';

bool isAdminEmail(String email) {
  return email.trim().toLowerCase().endsWith(adminEmailSuffix);
}
