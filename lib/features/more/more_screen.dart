import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../admin/admin_notes_screen.dart';
import '../admin/admin_screen.dart';
import '../azkar/azkar_screen.dart';
import '../deadlines/deadline_screen.dart';
import '../directory/directory_screen.dart';
import '../inheritance/inheritance_screen.dart';
import '../license/license_screen.dart';
import '../guide/guide_screen.dart';
import '../sync/sync_screen.dart';
import '../lawyer/lawyer_profile_screen.dart';
import '../obligations/obligations_screen.dart';
import '../prayer/prayer_screen.dart';
import '../quran/quran_screen.dart';

/// تبويب "المزيد": بنود مجمّعة في مجموعات، كل مجموعة قابلة للطي (ويُحفظ اختيارك).
class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});
  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  static const _kHidden = 'more_hidden_groups';
  final Set<String> _hidden = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final l = sp.getStringList(_kHidden) ?? const <String>[];
      if (!mounted) return;
      setState(() => _hidden.addAll(l));
    } catch (_) {}
  }

  Future<void> _toggle(String g) async {
    setState(() {
      if (!_hidden.remove(g)) _hidden.add(g);
    });
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setStringList(_kHidden, _hidden.toList());
    } catch (_) {}
  }

  List<_Group> _groups() => [
        _Group('الشغل', Icons.work_outline, [
          _Item('كشوف إدارية', 'قضايا بدون جلسات أو قرارات، إدارية، راكدة، توكيلات', Icons.fact_check_outlined,
              const Color(0xFFD84315), () => const AdminScreen()),
          _Item('مفكرة الأعمال', 'ورقة حرة: اكتب، أرفق صورة تذكرة أو مستند، ونبّه نفسك', Icons.sticky_note_2_outlined,
              const Color(0xFFF9A825), () => const AdminNotesScreen()),
          _Item('الالتزامات الشخصية', 'ديون لي وعليّ، إيجارات، أقساط، فواتير', Icons.account_balance_wallet_outlined,
              const Color(0xFF2E7D32), () => const ObligationsScreen()),
        ]),
        _Group('أدوات قانونية', Icons.gavel, [
          _Item('حاسبة الطعن', 'استئناف/نقض/معارضة من تاريخ الحكم، مع تنبيه قبل الفوات', Icons.gavel,
              const Color(0xFFC62828), () => const DeadlineScreen()),
          _Item('حاسبة المواريث', 'الفروض والتعصيب والعول والرد وفق القانون 77 لسنة 1943', Icons.balance,
              const Color(0xFF2E7D32), () => const InheritanceScreen()),
          _Item('أرقام وروابط', 'الجهات القضائية، منصة مصر الرقمية، النقابة، الشهر العقاري، محاكم الدقهلية', Icons.contacts_outlined,
              const Color(0xFF6A1B9A), () => const DirectoryScreen()),
        ]),
        _Group('ديني', Icons.mosque_outlined, [
          _Item('مواقيت الصلاة', 'بدون نت، مع تنبيه عند كل صلاة', Icons.access_time_filled,
              const Color(0xFF1565C0), () => const PrayerScreen()),
          _Item('القرآن الكريم', 'المصحف كاملًا، بحث، وعلامة آخر قراءة', Icons.menu_book,
              const Color(0xFF6A1B9A), () => const QuranScreen()),
          _Item('الأذكار', 'الصباح والمساء وبعد الصلاة والنوم', Icons.auto_awesome,
              const Color(0xFF00897B), () => const AzkarScreen()),
        ]),
        _Group('التطبيق', Icons.settings_outlined, [
          _Item('المزامنة', 'ويب وأندرويد، مشفّرة وعلى مستودعك الخاص', Icons.cloud_sync_outlined,
              const Color(0xFF1565C0), () => const SyncScreen()),
          _Item('الترخيص والتفعيل', 'حالة التجربة وإدخال كود التفعيل', Icons.verified_user_outlined,
              const Color(0xFF455A64), () => const LicenseScreen()),
          _Item('ملفي', 'الاسم ورقم القيد والدرجة — تظهر تلقائيًا في الإنابة والتقارير', Icons.badge,
              const Color(0xFF283593), () => const LawyerProfileScreen()),
          _Item('دليل الاستخدام', 'شرح مفصّل لكل قسم، وأفضل طريقة للاستخدام', Icons.help_outline,
              const Color(0xFF00838F), () => const GuideScreen()),
        ]),
      ];

  @override
  Widget build(BuildContext context) {
    final groups = _groups();
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد')),
      body: LayoutBuilder(builder: (context, c) {
        const pad = 12.0, gap = 8.0;
        final w = (c.maxWidth - pad * 2 - gap) / 2;
        return ListView(padding: const EdgeInsets.all(pad), children: [
          for (final g in groups) ...[
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _toggle(g.title),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Row(children: [
                  Icon(g.icon, size: 20, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(g.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                  Text('${g.items.length}', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(width: 4),
                  Icon(_hidden.contains(g.title) ? Icons.expand_more : Icons.expand_less),
                ]),
              ),
            ),
            if (!_hidden.contains(g.title))
              Wrap(spacing: gap, runSpacing: gap, children: [
                for (final it in g.items) SizedBox(width: w, child: _Tile(it)),
              ]),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          Center(
            child: Text('اضغط على عنوان المجموعة لإخفائها أو إظهارها، واضغط مطولًا على أي بند لقراءة وصفه.',
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ),
        ]);
      }),
    );
  }
}

class _Tile extends StatelessWidget {
  final _Item it;
  const _Tile(this.it);
  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: it.subtitle,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => it.page())),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: it.color.withValues(alpha: 0.15),
                child: Icon(it.icon, color: it.color),
              ),
              const SizedBox(height: 8),
              Text(it.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Group {
  final String title;
  final IconData icon;
  final List<_Item> items;
  _Group(this.title, this.icon, this.items);
}

class _Item {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final Widget Function() page;
  _Item(this.title, this.subtitle, this.icon, this.color, this.page);
}
