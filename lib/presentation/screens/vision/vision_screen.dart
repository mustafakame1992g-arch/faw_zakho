import 'package:flutter/material.dart';
import '/presentation/themes/app_theme.dart';

/// 🎯 شاشة رؤية التجمع وبرنامجه الانتخابي
class VisionScreen extends StatelessWidget {
  const VisionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: const Text('رؤية التجمع'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.headerGradient(brightness),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _SectionTitle('رؤيتنا'),
            SizedBox(height: 8),
            _SectionText(
              'نؤمن بأن مستقبل العراق يبدأ من التعاون والتكامل بين جميع أطيافه، '
              'من الفاو إلى زاخو، لبناء وطنٍ موحدٍ مزدهر يحقق العدالة والمساواة '
              'ويستثمر ثرواته لصالح جميع أبنائه.',
            ),
            SizedBox(height: 20),
            _SectionTitle('رسالتنا'),
            SizedBox(height: 8),
            _SectionText(
              'تفعيل دور المواطن في صنع القرار، وتمكين الكفاءات الوطنية، '
              'ودعم الإصلاح الاقتصادي والإداري، والنهوض بالخدمات والبنية التحتية.',
            ),
            SizedBox(height: 20),
            _SectionTitle('أهدافنا'),
            SizedBox(height: 8),
            _SectionBullet('تحقيق تنمية اقتصادية متوازنة بين المحافظات.'),
            _SectionBullet('تعزيز الشفافية ومحاربة الفساد.'),
            _SectionBullet('دعم التعليم والصحة والبنية التحتية الحديثة.'),
            _SectionBullet('تمكين الشباب والمرأة في الحياة السياسية.'),
            _SectionBullet('إعادة الثقة بالمؤسسات الوطنية.'),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
    );
  }
}

class _SectionText extends StatelessWidget {
  final String text;
  const _SectionText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
      textAlign: TextAlign.justify,
    );
  }
}

class _SectionBullet extends StatelessWidget {
  final String text;
  const _SectionBullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 20, color: Colors.red)),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
