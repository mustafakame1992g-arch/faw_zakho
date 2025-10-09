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
  State<CandidatesByProvinceScreen> createState() => _CandidatesByProvinceScreenState();
}

class _CandidatesByProvinceScreenState extends State<CandidatesByProvinceScreen> {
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

      _candidates = all.take(10).toList(); // عرض أول 10 مرشحين كحد أعلى

      developer.log(
        '✅ Loaded ${_candidates.length} candidate(s) for $provinceKey',
        name: 'CANDIDATES',
      );

      setState(() => _isLoading = false);
    } catch (e, stack) {
      AnalyticsService.trackError('load_candidates_by_province', e, stack);
      developer.log(
        '❌ فشل تحميل المرشحين: $e',
        name: 'CANDIDATES',
        error: e,
        stackTrace: stack,
      );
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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
  color: const Color(0xFFF4F4F4), // رمادي فاتح جداً قريب للون الخلفية
  borderRadius: BorderRadius.circular(12),
  border: Border.all(color: const Color(0xFF555555), width: 1.2),
),
child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Image.asset(
            'assets/images/logo.png',
            height: 60,
            fit: BoxFit.contain,
            color: Colors.black87, // يعطي تأثير موحد مع النص الأسود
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
    Text(
      'جميعهم دخلو باسم تجمع الفاو زاخو وعددهم $count',
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF555555), // رمادي غامق للنص الثانوي
      ),
       textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // 🏙️ المحافظة
          Text(
            'محافظة ${widget.province}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
    ),),
  ],
),

    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            _error ?? 'حدث خطأ غير متوقع',
            style: const TextStyle(fontSize: 16, color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadCandidates,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'لا يوجد مرشحين في ${widget.province}',
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidatesList() {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _candidates.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _buildHeader(); // الترويسة أول عنصر
        final candidate = _candidates[index - 1];
        return _CandidateCard(
          candidate: candidate,
          index: index,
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
  final int index;
  final VoidCallback onTap;

  const _CandidateCard({
    required this.candidate,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final currentLanguage = languageProvider.languageCode;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: _buildCandidateAvatar(),
        title: Text(
          candidate.getName(currentLanguage),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(candidate.getNickname(currentLanguage)),
            const SizedBox(height: 4),
            Text(
              candidate.getPosition(currentLanguage),
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildCandidateAvatar() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.blue.shade300,
          width: 2,
        ),
      ),
      child: Icon(
        Icons.person,
        color: Colors.blue.shade700,
        size: 24,
      ),
    );
  }
}
