///
/// Constant string variables that store the `string_key` for localization
///
class AppStrings {
  // Login related strings
  static const login = "تسجيل الدخول";
  static const username = "اسم المستخدم";
  static const password = "كلمة السر";
  static const rememberMe = "تذكرني";

  // Home related strings
  static const auraVision = "AuraVision";
  static const myAccount = "حسابي";
  static const records = "سجلات";
  static const cameras = "كاميرات";
  static const violations = "مخالفات";
  static const tabAgainToQuit = "اضغط مجدداً للخروج";

  // Violations page
  static const violationType = "نوع المخالفة";
  static const priority = "الأولوية";

  // Violation details page
  static const violation = "المخالفة";
  static const date = "التاريخ";
  static const location = "الموقع";
  static const camera = "الكاميرا";
  static const notes = "ملاحظات";
  static const scanUniversityId = "مسح بطاقة جامعية";
  static const captureIdCard = "تصوير بطاقة تعريف";
  static const confirm = "تأكيد";
  static const deny = "نفي";
  static const universityIdNumber = "الرقم الجامعي";
  static const noStudentsAddedYet = "لم يتم إضافة طلاب بعد...";
  static const noCamerasToUser = "لا يوجد كاميرات قابلة للاستخدام";
  static const studentAlreadyAdded = "تمت إضافة هذا الطالب مسبقاً";
  static const alignBarcodeInFrame =
      "قم بمحاذاة الرمز البار كود داخل الإطار المراد مسحه ضوئياً";

  // Cameras page
  static const floor = "طابق";
  static const search = "ابحث";
  static const all = "الكل";

  // Violation types
  static const fighting = "مشاجرة";
  static const knife = "حيازة سلاح أبيض";
  static const weapon = "حيازة سلاح ناري";
  static const smoking = "تدخين";
  static const vaping = "تدخين إلكتروني";
  static const alcohol = "مشروبات روحية";
  static const theft = "سرقة";
  static const sexualBehavior = "سلوك غير لائق";
  static const idViolation = "لا بطاقة جامعية";
  static const inappropriateClothing = "لباس غير لائق";
  static const foodAndDrinks = "مشروبات وأطعمة";
  static const ignoringSecurityInstructions = "تجاهل تعليمات";
  static const securityReluctance = "إثارة قلق أمني";
  static const unauthorizedAccess = "تجاوز للصلاحيات";
  static const cheating = "غش";
  static const other = "غير ذلك";

  // Violation priorities
  static const priorityLow = "منخفضة";
  static const priorityMedium = "متوسطة";
  static const priorityHigh = "عالية";
  static const priorityVeryHigh = "عالية جداً";

  // Violation time filter
  static const today = "اليوم";
  static const thisWeek = "هذا الأسبوع";
  static const thisMonth = "هذا الشهر";
  static const thisYear = "هذا العام";

  // Violation details page
  static const violationDetails = "تفاصيل المخالفة";
  static const confirmationLocalAuth = "قم بتوثيق هويتك لتأكيد المخالفة";
  static const denyingLocalAuth = "قم بتوثيق هويتك لنفي المخالفة";
  static const noDetectedViolation = "لا يوجد مخالفات مكتشفة";

  // Processed violations page
  static const filtering = "الفلترة";
  static const time = "الوقت";
  static const applyChanges = "تطبيق التغيرات";
  static const noNotes = "لا يوجد ملاحظات مسجلة.";

  // Profile page
  static const workPlace = "مكان العمل";
  static const jobTitle = "المسمى الوظيفي";
  static const homeAddress = "عنوان السكن";
  static const phoneNumber = "رقم الموبايل";

  // Settings page
  static const settings = "الإعدادات";
  static const theme = "الوضع";
  static const lightTheme = "وضع فاتح";
  static const darkTheme = "وضع عاتم";
  static const appLanguage = "لغة التطبيق";
  static const arabic = "العربية";
  static const english = "الإنكليزية";
  static const logout = "تسجيل الخروج";
  static const doYouWantLogout = "هل تريد تسجيل الخروج ؟";
  static const yes = "نعم";
  static const no = "لا";

  // Notifications page
  static const notifications = "الإشعارات";
  static const public = "عامة";
  static const private = "خاصة";

  // Create violations page
  static const addViolation = "إضافة مخالفة";
  static const errorSelectAType = "يجب تحديد نوع المخالفة";
  static const errorInputAnyInfo = "يجب ادخال معلومات طالب واحد على الأقل";

  // Error & Status strings
  static const success = "تمت العملية";
  static const errorOccurred = "حدث خطأ!";
  static const contactTechnicalSupport = "قم بالتواصل مع قسم الدعم الفني";
  static const retry = "أعد المحاولة";
  static const close = "إغلاق";
  static const sessionExpired = "انتهت صلاحية الجلسة";
  static const youHaveToLoginAgain = "يجب عليك تسجيل الدخول من جديد";
  static const serverConnectionError = "حصل خطأ في الاتصال بالمخدم";
  static const serverError = "حصل خطأ في المخدم";
  static const networkError = "هناك مشكلة في الاتصال بالشبكة";
  static const dataParsingError = "حصل خطأ في معالجة البيانات";
  static const unexpectedError = "حصل خطأ غير متوقع";
  static const unauthorizedError = "لا تتملك صلاحية للقيام بهذا الأمر";
  static const somethingWentWrong = "حدث خطأ ما";
  static const nothingToShow = "لا يوجد شيء للعرض";
  static const errorEmpty = "لا يمكن ترك هذا الحقل فارغ";
  static const securityRequired = "مشكلة في الأمان";
  static const deviceLockRequired =
      "يرجى إعداد رمز مرور أو نمط أو بصمة حيوية للجهاز في الإعدادات للمتابعة.";
}
