// lib/presentation/screens/candidates/candidates_by_province_screen.dart
import 'package:al_faw_zakho/core/providers/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/core/services/analytics_service.dart';
import '/data/local/local_database.dart';
import '/data/models/candidate_model.dart';
import '/presentation/screens/candidates/candidate_details_screen.dart';
import 'dart:developer' as developer;

class CandidatesByProvinceScreen extends StatefulWidget {
  final String province;

  const CandidatesByProvinceScreen({
    super.key,
    required this.province,
  });

  @override
  State<CandidatesByProvinceScreen> createState() =>
      _CandidatesByProvinceScreenState();
}

class _CandidatesByProvinceScreenState
    extends State<CandidatesByProvinceScreen> {
  List<CandidateModel> _candidates = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCandidates();
    AnalyticsService.trackEvent('candidates_by_province_opened', parameters: {
      'province': widget.province,
    });
  }

  Future<void> _loadCandidates() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final List<dynamic> rawCandidates =
          List<dynamic>.from(LocalDatabase.getCandidates());

      final String provinceKey = widget.province.trim();
      final List<CandidateModel> all = [];

      for (final e in rawCandidates) {
        CandidateModel? c;

        if (e is CandidateModel) {
          c = e;
        } else if (e is Map<String, dynamic>) {
          c = CandidateModel.fromJson(e);
        } else if (e is Map) {
          c = CandidateModel.fromJson(Map<String, dynamic>.from(e));
        }

        if (c != null && c.province.trim() == provinceKey) {
          all.add(c);
        }
      }

      _candidates = all.take(10).toList();

      developer.log(
        '✅ Loaded ${_candidates.length} candidate(s) for $provinceKey',
        name: 'CANDIDATES',
      );

      setState(() => _isLoading = false);
    } catch (e, stack) {
      AnalyticsService.trackError('load_candidates_by_province', e, stack);
      setState(() {
        _isLoading = false;
        _error = 'فشل تحميل مرشحي المحافظة';
        _candidates = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تجمع الفاو زاخو',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              widget.province,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 2,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : _candidates.isEmpty
                  ? _buildEmptyState()
                  : _buildCandidatesList(),
    );
  }

Widget _buildHeader() {
  final count = _candidates.length;

  // 👇 دالة لجلب شعار المحافظة
  String getLogoPath() {
    final province = widget.province.trim();
    const logoPaths = {
      'بغداد': 'assets/images/candidates/Amer_abd_jbar.png',
      'كربلاء': 'assets/images/bdeel.png',
      'النجف': 'assets/images/bdeel.png',
      'القادسية': 'assets/images/bdeel.png',
      'ذي قار': 'assets/images/bdeel.png',


      'ميسان': 'assets/images/candidates/bassam.jpg',
      'المثنى': 'assets/images/candidates/bassam.jpg',
      'الأنبار': 'assets/images/candidates/bassam.jpg',
      'ديالى': 'assets/images/candidates/bassam.jpg',
      'نينوى': 'assets/images/candidates/bassam.jpg',
      'أربيل': 'assets/images/candidates/bassam.jpg',
      'دهوك': 'assets/images/candidates/bassam.jpg',
      'السليمانية': 'assets/images/candidates/bassam.jpg',
      'صلاح الدين': 'assets/images/candidates/bassam.jpg',
      'حلبجة': 'assets/images/candidates/bassam.jpg',
      'كركوك': 'assets/images/candidates/bassam.jpg',

      // أضف باقي المحافظات هنا
    };
    return logoPaths[province] ?? 'assets/images/logo.png';
  }

  // 👇 دالة لجلب النص المخصص حسب المحافظة
  String getHeaderText() {
    final province = widget.province.trim();

    // محافظات بشعارات مختلفة ونصوص مخصصة
    const specialHeaders = {
      'بغداد': 'جميع مرشحينا دخلو باسم التجمع الوطني لبغداد 🇮🇶',
      'النجف': 'المرشحة الوحيدة لدينا في النجف الاشرف المهندسة سارة الموسوي ',

      'كربلاء': 'مرشحنا الوحيد في كربلاء للخبير الوطني عامر عبد الجبار ضمن تحالف البديل    ',

      'القادسية': 'مرشحنا الوحيد في القادسية للخبير الوطني عامر عبد الجبار ضمن تحالف البديل',
      'ذي قار': 'مرشحنا الوحيد في ذي قار للخبير الوطني عامر عبد الجبار ضمن تحالف البديل',


      'ميسان': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها ميسان    ',
      'الانبار': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها الانبار    ',
      'ديالى': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها ديالى    ',
      'المثنى': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها المثنى    ',
      'نينوى': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها نينوى    ',
      'اربيل': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها اربيل    ',
      'السليمانية': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها السليمانية    ',
      'دهوك': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها دهوك    ',
      'كركوك': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها كركوك    ',
      'صلاح الدين': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها صلاح الدين    ',
      'حلبجة': 'مرشحنا الوحيد عن كوتا الصابئة المندائيين والمدعوم من الخبير الوطني عامر عبد الجبار في عشر محافظات من ضمنها حلبجة    ',


    };

    // الافتراضي لباقي المحافظات
    return specialHeaders[province] ??
        'جميعهم دخلو باسم تجمع الفاو زاخو وعددهم $count';
  }

  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFF4F4F4),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF555555), width: 1.2),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 🏙️ شعار المحافظة
        Container(
          height: 80,
          width: 80,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Image.asset(
            getLogoPath(),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                Image.asset('assets/images/logo.png'),
          ),
        ),

        const SizedBox(height: 12),

        // 🗳️ العنوان الرئيسي
        const Text(
          '🗳️ مرشحونا في المحافظة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF222222),
          ),
        ),
        const SizedBox(height: 4),

        // 📝 النص المخصص حسب المحافظة
        Text(
          getHeaderText(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF555555),
          ),
        ),

        const SizedBox(height: 8),
        Text(
          'محافظة ${widget.province}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
        ),
      ],
    ),
  );
}


  Widget _buildErrorState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error ?? 'حدث خطأ غير متوقع',
                style: const TextStyle(fontSize: 16, color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCandidates,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );

  Widget _buildEmptyState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('لا يوجد مرشحين في ${widget.province}',
                style: const TextStyle(fontSize: 16)),
          ],
        ),
      );

  Widget _buildCandidatesList() {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _candidates.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _buildHeader();
        final candidate = _candidates[index - 1];
        return _CandidateCard(
          candidate: candidate,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CandidateDetailsScreen(candidate: candidate),
              ),
            );
          },
        );
      },
    );
  }
}

class _CandidateCard extends StatelessWidget {
  final CandidateModel candidate;
  final VoidCallback onTap;

  const _CandidateCard({required this.candidate, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final currentLanguage = languageProvider.languageCode;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: _buildCandidateAvatar(),
        title: Text(
          candidate.getName(currentLanguage),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(candidate.getNickname(currentLanguage)),
            const SizedBox(height: 4),
            Text(
              candidate.getPosition(currentLanguage),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              candidate.listName ?? 'تجمع الفاو زاخو',
              style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildCandidateAvatar() {
    final logoPath = (candidate.listLogo != null && candidate.listLogo!.isNotEmpty)
        ? candidate.listLogo!
        : 'assets/images/logo.png';
    return CircleAvatar(
      radius: 28,
      backgroundImage: AssetImage(logoPath),
    );
  }
}
