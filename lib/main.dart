// 🎯 main.dart — النسخة النهائية الجاهزة للإطلاق (Release Clean)
import 'dart:developer' as developer;
import 'dart:convert';
import 'package:al_faw_zakho/core/errors/global_error_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

// 🧩 Core
import '/core/localization/app_localizations.dart';
import '/core/providers/app_provider.dart';
import '/core/providers/connectivity_provider.dart';
import '/core/providers/theme_provider.dart';
import '/core/providers/language_provider.dart';
import '/core/services/analytics_service.dart';
import '/core/network/api_client.dart';
import '/core/live/live_data_updater.dart';
import '/core/perf/memory_manager.dart';

// 🧱 Data
import '/data/models/candidate_model.dart';
import '/data/local/local_database.dart';
import '/core/config/app_config.dart';

// 🎨 UI
import '/presentation/screens/home/home_screen.dart';
import '/presentation/widgets/loading_screen.dart';
import '/presentation/widgets/error_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
    // ✅ تفعيل النظام العام للأخطاء
  await GlobalErrorHandler.setup(
    config: const ErrorHandlerConfig(
      enableConsoleLogging: true,
      enableFileLogging: true,
      enableDatabaseLogging: true,
      enableAutoReporting: true,
      duplicateSuppressionSeconds: 10,
      maxLogFileSizeMB: 5,
    ),
  );

await _initializeCoreServices();
  runApp(const FoundationApp());
}
 


Future<void> _initializeFoundation() async {
  // 1. معالجة الأخطاء العالمية
  GlobalErrorHandler.setup();
  
  // 2. تهيئة الخدمات الأساسية بشكل متوازي
  await Future.wait([
    _initializeHiveWithRetry(),
    _initializeAnalytics(),
    _preloadCriticalAssets(),
  ], eagerError: true);
  
  // 3. تحسينات الأداء
  await PerformanceOptimizer.applyProductionOptimizations();
}

class _AppRootState extends State<_AppRoot> {
  Future<void> _initializeApp() async {
    try {
      await _executeInitializationPhases();
      setState(() => _isInitializing = false);
    } catch (error, stack) {
      await ErrorRecoveryService.handleInitializationFailure(error, stack);
      setState(() => _errorMessage = ErrorMessageGenerator.generateUserFriendly(error));
    }
  }
  
  

/// 🧠 تهيئة أساسية متوازية لجميع الخدمات
Future<void> _initializeCoreServices() async {
  final stopwatch = Stopwatch()..start();
  developer.log('[MAIN] Starting optimized core initialization...', name: 'BOOT');

  try {
	  // ✅ تحسين الترتيب: Hive أولاً ثم Analytics
    await _initializeHiveWithRetry();
    await _initializeRealDataSystem(); // ✅ نقل إلى هنا
	
    await Future.wait([
      _initializeAnalytics(),
	  _preloadEssentialData(), // ✅ جديد: تحميل مسبق للبيانات الأساسية
]);

    developer.log(
      '[MAIN] Core services initialized ✅ in ${stopwatch.elapsedMilliseconds}ms',
      name: 'BOOT',
    );
  } catch (e, stack) {
    developer.log('[MAIN] Core init failed: $e', 
        name: 'ERROR', error: e, stackTrace: stack);
    rethrow;
  } finally {
    stopwatch.stop();
  }
}

/// 🧱 تهيئة Hive مع إعادة المحاولة
Future<void> _initializeHiveWithRetry() async {
	  const maxAttempts = 3;

  for (int attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      await Hive.initFlutter();
      await LocalDatabase.init();
      developer.log('[MAIN] Hive initialized ✅ (attempt $attempt)', name: 'BOOT');
      return;
} catch (e, stack) {
      developer.log('[MAIN] Hive init failed (attempt $attempt): $e',
          name: 'WARNING', error: e, stackTrace: stack);
          
      if (attempt == maxAttempts) {
        developer.log('[MAIN] Hive init failed after $maxAttempts attempts', 
            name: 'ERROR');
        rethrow;
      }
	// ✅ انتظار متزايد بين المحاولات
      await Future.delayed(Duration(seconds: attempt * 2));
}	  
  }
}

/// 🔍 تهيئة نظام البيانات الحقيقية (Hive + Adapter)
Future<void> _initializeRealDataSystem() async {
  try {
    // ✅ نظام مركزي لتسجيل جميع الـ Adapters
    final adapters = {
      3: CandidateModelAdapter(),
      // 4: NewsModelAdapter(),   // 🔮 جاهز للتوسع المستقبلي
      // 5: FaqModelAdapter(),    // 🔮 جاهز للتوسع المستقبلي
      // 6: OfficeModelAdapter(), // 🔮 جاهز للتوسع المستقبلي
    };
    
    for (final entry in adapters.entries) {
      if (!Hive.isAdapterRegistered(entry.key)) {
        Hive.registerAdapter(entry.value);
      }
    }
    
    developer.log('[MAIN] Real data system initialized ✅ (${adapters.length} adapters)', 
        name: 'BOOT');
  } catch (e, stack) {
    developer.log('[MAIN] Real data system init failed: $e',
        name: 'ERROR', error: e, stackTrace: stack);
  }
}


/// 📊 تهيئة Analytics
Future<void> _initializeAnalytics() async {
  try {
    await AnalyticsService.initialize();
    developer.log('[MAIN] Analytics initialized ✅', name: 'BOOT');
  } catch (e) {
    developer.log('[MAIN] Analytics init failed: $e', name: 'WARNING');
  }
}


/// 🚀 تحميل مسبق للبيانات الأساسية
Future<void> _preloadEssentialData() async {
  try {
    await Future.wait([
      // ✅ تحميل الشعار والأصول الأساسية مسبقاً
      precacheImage(const AssetImage('assets/images/logo.png'), null),
      // يمكن إضافة المزيد من الأصول هنا
    ]);
    developer.log('[MAIN] Essential assets preloaded ✅', name: 'BOOT');
  } catch (e) {
    developer.log('[MAIN] Preload warning: $e', name: 'INFO');
  }
}



// 🏛 التطبيق الجذري
class FoundationApp extends StatelessWidget {
  const FoundationApp({super.key});

  @override
  Widget build(BuildContext context) {
    //developer.log('[FoundationApp] Building MultiProvider', name: 'BOOT');

    return MultiProvider(
providers: [
        Provider<ApiClient>(create: (_) => ApiClient()),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProxyProvider<ApiClient, AppProvider>(
          create: (_) => AppProvider(),
          update: (_, apiClient, appProvider) => appProvider!..setApiClient(apiClient),
        ),
      ],
      child: const _AppRoot(),
    );
  }
}

// 🔹 التطبيق الفعلي
class _AppRoot extends StatefulWidget {
  const _AppRoot();
  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _isInitializing = true;
  String? _errorMessage;
  double _progress = 0.0;
  late Stopwatch _initStopwatch;

  @override
  void initState() {
    super.initState();
    _initStopwatch = Stopwatch()..start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeApp());
  }

  Future<void> _initializeApp() async {
    final stopwatch = Stopwatch()..start();
    developer.log('[_AppRoot] Starting initialization...', name: 'INIT');

    try {
      await _executeInitializationPhases();

      developer.log(
        '[_AppRoot] Initialization done ✅ in ${stopwatch.elapsedMilliseconds}ms',
        name: 'INIT',
      );

      if (mounted) setState(() {
        _isInitializing = false;
        _progress = 1.0;
      });
    } catch (e, stack) {
      developer.log('[_AppRoot] Initialization failed: $e',
          name: 'ERROR', error: e, stackTrace: stack);
          
      if (mounted) {
        setState(() {
          _isInitializing = false;
          _errorMessage = 'فشل في تهيئة التطبيق: ${e.toString()}';
        });
      }
    } finally {
      _initStopwatch.stop();
    }
  }


Future<void> _executeInitializationPhases() async {
  bool? connected;

  final phases = [
    _Phase('Core Providers', _initializeCoreProviders),
    _Phase('Connectivity Check', () async {
      connected = await _checkConnectivity();
    }),
    _Phase('Data Loading', _loadRealAppData),
    _Phase('Data Validation', _validateRealData),
    _Phase('Final Setup', () => _finalizeInitialization(connected ?? false)),
  ];
  
  for (int i = 0; i < phases.length; i++) {
    final shouldContinue = await _executePhaseWithTimeout(
      phases[i], 
      i + 1, 
      phases.length
    );
    
    if (!shouldContinue) break;
  }
}

Future<bool> _executePhaseWithTimeout(_Phase phase, int current, int total) async {
  _updateProgress(current, total, '${phase.name}...');
  
  try {
    await phase.task().timeout(
      Duration(seconds: _getPhaseTimeout(phase.name)),
    );
    developer.log('✅ [INIT] ${phase.name} completed', name: 'PROGRESS');
    return true;
  } catch (e) {
    return await _handlePhaseError(phase.name, e);
  }
}


int _getPhaseTimeout(String phaseName) {
  const timeouts = {
    'Core Providers': 15,
    'Connectivity Check': 10,
    'Data Loading': 30,
    'Data Validation': 20,
    'Final Setup': 25,
  };
  return timeouts[phaseName] ?? 15;
}



 Future<bool> _checkConnectivity() async {
  try {
    final result = await Provider.of<ConnectivityProvider>(
      context, 
      listen: false
    ).checkConnection();
    
    developer.log(
      '[_AppRoot] Connectivity check result: $result',
      name: 'DEBUG'
    );
    
    return result;
  } catch (e, stackTrace) {
    developer.log(
      '[_AppRoot] Connectivity check failed: $e',
      name: 'ERROR',
      error: e,
      stackTrace: stackTrace
    );
    return false;
  }
}

  /// 📦 تحميل البيانات من Hive (المشحونة من JSON سابقاً)
/// 📦 تحميل البيانات من Hive مع التعامل مع السيناريوهات المختلفة
Future<void> _loadRealAppData() async {
  try {
    final candidates = LocalDatabase.getCandidates();
    final faqs = LocalDatabase.getFAQs();

    developer.log(
      '[REAL_DATA] Loaded ${candidates.length} candidates, ${faqs.length} FAQs',
      name: 'DATA',
    );

    if (candidates.isEmpty || faqs.isEmpty) {
      developer.log(
        '[REAL_DATA] Empty data detected (candidates: ${candidates.length}, FAQs: ${faqs.length}), loading default data...', 
        name: 'WARNING'
      );
      await _loadDefaultData();
    }
  } catch (e, stack) {
    developer.log(
      '[REAL_DATA] Critical load failure: $e', 
      name: 'ERROR', 
      error: e, 
      stackTrace: stack
    );
    await _loadDefaultData();
  }
}


  /// 🔒 التحقق من سلامة البيانات
  /// 🔒 تحقق محسن من سلامة البيانات
Future<void> _validateRealData() async {
  try {
    final candidates = LocalDatabase.getCandidates();
    final faqs = LocalDatabase.getFAQs();

    developer.log(
      '[VALIDATION] Starting validation - Candidates: ${candidates.length}, FAQs: ${faqs.length}',
      name: 'DEBUG'
    );

    if (candidates.isEmpty) {
      developer.log('[VALIDATION] Empty candidates list', name: 'WARNING');
      throw Exception('لا توجد بيانات للمرشحين');
    }

    if (faqs.isEmpty) {
      developer.log('[VALIDATION] Empty FAQs list', name: 'WARNING');
      throw Exception('لا توجد أسئلة شائعة');
    }

    _validateDataQuality(candidates, faqs);

    developer.log(
      '[VALIDATION] Validation passed ✅ (${candidates.length} candidates, ${faqs.length} FAQs)',
      name: 'DATA',
    );
  } catch (e, stack) {
    developer.log(
      '[VALIDATION] Critical validation failure: $e',
      name: 'ERROR', 
      error: e, 
      stackTrace: stack
    );
    await _loadDefaultData();
    rethrow; // الحفاظ على الـ stack trace الأصلي
  }
}


// 3. إضافة المزيد من التحقق من البيانات

void _validateDataQuality(List<CandidateModel> candidates, List<dynamic> faqs) {
  if (candidates.isEmpty || faqs.isEmpty) {
    throw Exception('البيانات فارغة لا يمكن التحقق من الجودة');
  }

  // ✅ التحقق من جودة بيانات المرشحين
  for (final candidate in candidates) {
    if ((candidate.nameAr?.isEmpty ?? true) && 
        (candidate.nameEn?.isEmpty ?? true)) {
      throw Exception('بيانات مرشح غير مكتملة: الاسم مفقود للمرشح ${candidate.id}');
    }
    
    if (candidate.id == null) {
      throw Exception('المرشح يفتقد المعرف');
    }
  }

  // ✅ التحقق من التكرارات مع معلومات أكثر
  final nonNullIds = candidates.map((c) => c.id).where((id) => id != null).toList();
  final uniqueIds = nonNullIds.toSet();
  
  if (uniqueIds.length != nonNullIds.length) {
    final duplicates = _findDuplicates(nonNullIds);
    throw Exception('يوجد تكرار في معرفات المرشحين: $duplicates');
  }

  // ✅ التحقق من جودة البيانات مع تسجيل مفصل
  for (final faq in faqs) {
    final question = faq['question']?.toString();
    final answer = faq['answer']?.toString();
    
    if (question?.isEmpty ?? true) {
      throw Exception('سؤال FAQ فارغ أو غير موجود');
    }
    
    if (answer?.isEmpty ?? true) {
      throw Exception('إجابة FAQ فارغة أو غير موجودة');
    }
  }
}

List<dynamic> _findDuplicates(List<dynamic> list) {
  final duplicates = <dynamic>[];
  final seen = <dynamic>{};
  
  for (final item in list) {
    if (seen.contains(item)) {
      duplicates.add(item);
    } else {
      seen.add(item);
    }
  }
  
  return duplicates;
}

  
 
/// 🗃️ تحميل البيانات الافتراضية من JSON
Future<void> _loadDefaultData() async {
  try {
    developer.log('[DEFAULT_DATA] Loading default data from assets...', 
        name: 'DATA');

    // ✅ تفريغ الصناديق قبل الكتابة (من الكود الأول)
    await LocalDatabase.clearCandidates();
    await LocalDatabase.clearFAQs();

    final stopwatch = Stopwatch()..start();
    
    final jsonString = await rootBundle
        .loadString('assets/data/default_data.json')
        .timeout(const Duration(seconds: 10));
        
    final jsonData = jsonDecode(jsonString);

    // ✅ التحقق من هيكل البيانات قبل الحفظ (من الكود الثاني)
    if (jsonData['candidates'] == null || jsonData['faqs'] == null) {
      throw Exception('هيكل البيانات الافتراضية غير صحيح');
    }

    // ✅ حفظ بيانات المرشحين مع التحقق
    final candidatesList = (jsonData['candidates'] as List)
        .map((e) => CandidateModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    
    if (candidatesList.isEmpty) {
      throw Exception('قائمة المرشحين فارغة في البيانات الافتراضية');
    }
    
    await LocalDatabase.saveCandidates(candidatesList);
    developer.log('[DEFAULT_DATA] Saved ${candidatesList.length} candidates ✅', 
        name: 'DATA');

    // ✅ حفظ الأسئلة الشائعة
    final faqsList = jsonData['faqs'] as List;
    if (faqsList.isEmpty) {
      throw Exception('قائمة الأسئلة الشائعة فارغة في البيانات الافتراضية');
    }
    
    await LocalDatabase.saveFAQs(faqsList);
    developer.log('[DEFAULT_DATA] Saved ${faqsList.length} FAQs ✅', name: 'DATA');

    // ✅ حفظ وقت التحديث
    await LocalDatabase.saveAppData(
      'last_data_update', 
      DateTime.now().toString(),
    );

    // ✅ قياس الأداء (من الكود الأول)
    developer.log('[DEFAULT_DATA] Default data loaded successfully in ${stopwatch.elapsedMilliseconds}ms ✅', 
        name: 'PERF');
        
  } on TimeoutException {
    developer.log('[DEFAULT_DATA] Timeout while loading default data', 
        name: 'ERROR');
    throw Exception('استغرقت عملية تحميل البيانات وقتاً طويلاً');
  } catch (e, stack) {
    developer.log('[DEFAULT_DATA] Failed to load default data: $e',
        name: 'ERROR', error: e, stackTrace: stack);
    throw Exception('فشل في تحميل البيانات الافتراضية');
  }
}




 

  /// 🧩 المرحلة النهائية (تهيئة الذاكرة والبث)
  /// 🧩 المرحلة النهائية المحسنة
Future<void> _finalizeInitialization(bool connected) async {
  try {
    // ✅ بدء التحديثات الحية مع معالجة متقدمة للأخطاء
    if (connected) {
      try {
        await LiveDataUpdater.start().timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            developer.log('[INIT] Live updater timeout', name: 'WARNING');
          },
        );
        developer.log('[INIT] Live data updater started successfully ✅', 
            name: 'BOOT');
      } catch (e, stack) {
        developer.log('[INIT] Live updater failed: $e',
            name: 'WARNING', error: e, stackTrace: stack);
        // لا نرمي خطأ لأن التطبيق يمكن أن يعمل بدون التحديثات الحية
      }
    }

    // ✅ تحسينات الأداء الأساسية (يجب أن تنفذ دائماً)
    try {
      await MemoryManager.tuneImageCacheForLowEnd(lowEnd: true);
      developer.log('[INIT] Memory tuning applied ✅', name: 'BOOT');
    } catch (e, stack) {
      developer.log('[INIT] Memory tuning failed: $e',
          name: 'WARNING', error: e, stackTrace: stack);
    }

    // ✅ تحسينات إضافية
    try {
      _optimizePerformance();
      developer.log('[INIT] Performance optimizations applied ✅', name: 'BOOT');
    } catch (e, stack) {
      developer.log('[INIT] Performance optimization failed: $e',
          name: 'WARNING', error: e, stackTrace: stack);
    }

    developer.log('[INIT] Finalization complete (online: $connected) ✅',
        name: 'BOOT');
  } catch (e, stack) {
    developer.log('[INIT] Unexpected finalization error: $e',
        name: 'ERROR', error: e, stackTrace: stack);
    // حتى في حالات الفشل غير المتوقعة، لا نرمي خطأ لأن التطبيق يجب أن يبدأ
  }
}


  /// 🚀 تحسينات الأداء الإضافية
void _optimizePerformance() {
  try {
    // ✅ تحسين ذاكرة التخزين المؤقت للصور مع إعدادات متوازنة
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.maximumSize = 100; // عدد الصور
    imageCache.maximumSizeBytes = 50 << 20; // 50MB - حجم معقول
    
    developer.log('[PERF] Image cache configured: ${imageCache.maximumSize} images, '
        '${imageCache.maximumSizeBytes ~/ (1024 * 1024)}MB', name: 'DEBUG');

    // ✅ تعطيل التعديل التلقائي لواجهة النظام
    WidgetsFlutterBinding.instance.renderView.automaticSystemUiAdjustment = false;
    
    // ✅ تحسين أداء Skia مع معالجة متقدمة للأخطاء
    SystemChannels.skia.invokeMethod('Skia.setResourceCacheMaxBytes', 100 << 20)
        .catchError((error, stack) {
      developer.log('[PERF] Skia optimization not supported: $error', 
          name: 'DEBUG');
    });
    
    developer.log('[PERF] Performance optimizations applied successfully', 
        name: 'BOOT');
        
  } catch (e, stack) {
    developer.log('[PERF] Performance optimization partially failed: $e',
        name: 'INFO', error: e, stackTrace: stack);
    // لا نرمي خطأ لأن هذه تحسينات إضافية وليست حرجة
  }
}

void _updateProgress(int current, int total, String phaseDescription) {
  if (mounted) {
    setState(() => _progress = current / total);
  }
  developer.log('[_AppRoot] Phase $current/$total: $phaseDescription', 
      name: 'PROGRESS');
}

@override
Widget build(BuildContext context) {
  // ✅ تكوين مشترك لجميع حالات MaterialApp
  final commonAppConfig = MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.light(), // إضافة ثيم ثابت
    darkTheme: ThemeData.dark(),
  );

  if (_isInitializing) {
    return commonAppConfig.copyWith(
      home: LoadingScreen(progress: _progress),
    );
  }
  
  if (_errorMessage != null) {
    return commonAppConfig.copyWith(
      home: ErrorScreen(
        error: _errorMessage!, 
        onRetry: _retry
      ),
    );
  }
  
  return _buildMainApp();
}




void _retry() {
  if (mounted) {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
      _progress = 0.0;
      _initStopwatch
        ..reset()
        ..start();
    });
    // إضافة تأخير بسيط لضمان تحديث الواجهة أولاً
    Future.delayed(const Duration(milliseconds: 50), _initializeApp);
  }
}

Widget _buildMainApp() {
  return Consumer3<ThemeProvider, LanguageProvider, AppProvider>(
    builder: (context, theme, language, app, _) {
      final bool isArabic = language.locale.languageCode == 'ar';
      
      return MaterialApp(
        title: 'تطبيق تجمع الفاو زاخو',
        debugShowCheckedModeBanner: false,
        locale: language.locale,
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: theme.themeMode,
        theme: _buildTheme(Brightness.light, isArabic),
        darkTheme: _buildTheme(Brightness.dark, isArabic),
        home: const HomeScreen(),
      );
    },
  );
}

ThemeData _buildTheme(Brightness brightness, bool isArabic) {
  return ThemeData.from(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: brightness,
    ),
    useMaterial3: true, // إضافة دعم Material 3
  ).copyWith(
    textTheme: (brightness == Brightness.light 
        ? ThemeData.light().textTheme 
        : ThemeData.dark().textTheme
    ).apply(
      fontFamily: isArabic ? 'Tajawal' : 'Roboto',
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colors.orange,
    ),
    textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
  );
}
  

}
