/// All Arabic UI strings centralized for easy maintenance / future localization.
class S {
  S._();

  // ── App ──
  static const String appName = 'بطاقاتي';

  // ── Navigation ──
  static const String home = 'الرئيسية';
  static const String stats = 'الإحصائيات';
  static const String settings = 'الإعدادات';

  // ── Period Types ──
  static const String daily = 'يومي';
  static const String weekly = 'أسبوعي';
  static const String monthly = 'شهري';
  static const String custom = 'مخصص';
  static const String periodType = 'نوع الفترة';
  static const String selectPeriod = 'اختر نوع الفترة';
  static const String customPeriodName = 'اسم الفترة';
  static const String intervalDays = 'عدد الأيام';
  static const String addCustomPeriod = 'إضافة فترة مخصصة';
  static const String every = 'كل';
  static const String days = 'أيام';
  static const String day = 'يوم';

  // ── Categories ──
  static const String category = 'الفئة';
  static const String categories = 'الفئات';
  static const String selectCategory = 'اختر الفئة';
  static const String createCategory = 'إنشاء فئة جديدة';
  static const String categoryName = 'اسم الفئة';
  static const String categoryColor = 'لون الفئة';
  static const String editCategory = 'تعديل الفئة';
  static const String deleteCategory = 'حذف الفئة';
  static const String deleteCategoryConfirm = 'هل أنت متأكد من حذف هذه الفئة وجميع بطاقاتها؟';
  static const String noCategories = 'لا توجد فئات بعد';
  static const String noCategoriesHint = 'ابدأ بإضافة بطاقتك الأولى!';

  // ── Cards ──
  static const String card = 'بطاقة';
  static const String cards = 'بطاقات';
  static const String addCard = 'إضافة بطاقة';
  static const String editCard = 'تعديل البطاقة';
  static const String deleteCard = 'حذف البطاقة';
  static const String deleteCardConfirm = 'هل أنت متأكد من حذف هذه البطاقة؟';
  static const String frontSide = 'الوجه الأمامي';
  static const String backSide = 'الوجه الخلفي';
  static const String frontHint = 'السؤال أو المصطلح...';
  static const String backHint = 'الجواب أو التعريف...';
  static const String noCards = 'لا توجد بطاقات في هذه الفئة';
  static const String noCardsHint = 'اضغط + لإضافة بطاقة جديدة';
  static const String cardAdded = 'تمت إضافة البطاقة بنجاح ✓';
  static const String cardUpdated = 'تم تحديث البطاقة ✓';
  static const String cardDeleted = 'تم حذف البطاقة';

  // ── Card Status ──
  static const String statusNew = 'جديدة';
  static const String statusLearning = 'قيد التعلم';
  static const String statusMastered = 'متقنة';

  // ── Review Session ──
  static const String startReview = 'ابدأ المراجعة';
  static const String reviewSession = 'جلسة المراجعة';
  static const String remembered = 'أتذكرها ✓';
  static const String needsPractice = 'تحتاج مراجعة ✗';
  static const String tapToFlip = 'اضغط لقلب البطاقة';
  static const String sessionComplete = 'أحسنت! انتهت الجلسة 🎉';
  static const String sessionSummary = 'ملخص الجلسة';
  static const String rememberedCount = 'تم تذكرها';
  static const String practiceCount = 'تحتاج مراجعة';
  static const String backToCategory = 'العودة للفئة';
  static const String continueReview = 'متابعة المراجعة';
  static const String noCardsToReview = 'لا توجد بطاقات للمراجعة حالياً';
  static const String allCardsMastered = 'أحسنت! جميع البطاقات متقنة 🌟';

  // ── Progress ──
  static const String overallProgress = 'التقدم الإجمالي';
  static const String progress = 'التقدم';
  static const String reviewed = 'تمت مراجعتها';
  static const String remaining = 'المتبقية';
  static const String total = 'الإجمالي';
  static const String accuracy = 'دقة';

  // ── Streaks ──
  static const String streak = 'أيام متتالية';
  static const String streakFire = '🔥';
  static const String currentStreak = 'السلسلة الحالية';
  static const String bestStreak = 'أفضل سلسلة';

  // ── Stats ──
  static const String comingSoon = 'قريباً';
  static const String statsComingSoonMessage = 'الإحصائيات والرسوم البيانية قيد التطوير وستكون متاحة قريباً!';

  // ── Settings ──
  static const String darkMode = 'الوضع الداكن';
  static const String lightMode = 'الوضع الفاتح';
  static const String appearance = 'المظهر';
  static const String notifications = 'الإشعارات';
  static const String notificationTime = 'وقت التذكير';
  // ── Account ──
  static const String account = 'الحساب';
  static const String signIn = 'تسجيل الدخول';
  static const String signUp = 'إنشاء حساب';
  static const String signOut = 'تسجيل الخروج';
  static const String signInAnonymously = 'الدخول كزائر';
  static const String linkAccount = 'ربط الحساب';
  static const String email = 'البريد الإلكتروني';
  static const String password = 'كلمة المرور';
  static const String emailHint = 'أدخل بريدك الإلكتروني';
  static const String passwordHint = 'أدخل كلمة المرور';
  static const String noAccount = 'ليس لديك حساب؟';
  static const String alreadyHaveAccount = 'لديك حساب بالفعل؟';
  static const String errorInvalidEmail = 'البريد الإلكتروني غير صالح';
  static const String errorWeakPassword = 'كلمة المرور ضعيفة جداً';
  static const String errorUserNotFound = 'لا يوجد حساب بهذا البريد الإلكتروني';
  static const String errorWrongPassword = 'كلمة المرور غير صحيحة';
  static const String errorEmailInUse = 'البريد الإلكتروني مستخدم بالفعل';
  
  // ── Settings ──
  static const String exportData = 'تصدير البيانات';
  static const String importData = 'استيراد البيانات';
  static const String backup = 'النسخ الاحتياطي';
  static const String about = 'عن التطبيق';
  static const String version = 'الإصدار';
  static const String dataAndSync = 'البيانات والمزامنة';
  // ── Search ──
  static const String search = 'بحث';
  static const String searchHint = 'ابحث عن بطاقة أو فئة...';
  static const String noResults = 'لا توجد نتائج';

  // ── General Actions ──
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String delete = 'حذف';
  static const String edit = 'تعديل';
  static const String add = 'إضافة';
  static const String done = 'تم';
  static const String next = 'التالي';
  static const String back = 'رجوع';
  static const String confirm = 'تأكيد';
  static const String close = 'إغلاق';
  static const String ok = 'حسناً';
  static const String yes = 'نعم';
  static const String no = 'لا';
  static const String retry = 'إعادة المحاولة';
  static const String loading = 'جاري التحميل...';
  static const String error = 'حدث خطأ';
  static const String success = 'تم بنجاح';

  // ── Onboarding ──
  static const String onboardingTitle1 = 'مرحباً بك في بطاقاتي! 👋';
  static const String onboardingDesc1 = 'تطبيق البطاقات التعليمية الذي يساعدك على حفظ ومراجعة المعلومات بفعالية';
  static const String onboardingTitle2 = 'نظّم بطاقاتك 📚';
  static const String onboardingDesc2 = 'أنشئ فئات وقسّم بطاقاتك حسب فترات المراجعة: يومي، أسبوعي، شهري، أو مخصص';
  static const String onboardingTitle3 = 'تابع تقدمك 📈';
  static const String onboardingDesc3 = 'راجع بطاقاتك بانتظام وتابع تقدمك مع نظام التكرار المتباعد';
  static const String getStarted = 'ابدأ الآن';
  static const String skip = 'تخطي';

  // ── Empty State ──
  static const String emptyDashboard = 'لا توجد بطاقات بعد';
  static const String emptyDashboardHint = 'اضغط على + لإضافة أول بطاقة لك وابدأ رحلة التعلم!';

  // ── Errors ──
  static const String errorGeneral = 'حدث خطأ غير متوقع';
  static const String errorNetwork = 'تحقق من اتصالك بالإنترنت';
  static const String errorFieldRequired = 'هذا الحقل مطلوب';
  static const String errorInvalidInterval = 'يرجى إدخال عدد أيام صحيح';
}
