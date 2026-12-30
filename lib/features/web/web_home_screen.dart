import 'package:flutter/material.dart';
import '../../data/service_categories.dart';
import '../../models/worker.dart';
import '../../services/city_store.dart';
import '../../services/marketplace_repository.dart';
import '../profile/profile_screen.dart';
import '../chat/chat_inbox_screen.dart';
import '../requests/requests_screen.dart';
import '../search/search_screen.dart';
import '../workers/worker_detail_screen.dart';

/// Responsive web marketplace; the installed mobile app keeps its own UI.
class WebHomeScreen extends StatefulWidget {
  const WebHomeScreen({super.key});
  @override
  State<WebHomeScreen> createState() => _WebHomeScreenState();
}

class _WebHomeScreenState extends State<WebHomeScreen> {
  final _repository = MarketplaceRepository();
  final _searchController = TextEditingController();
  String _city = 'آبادان';
  int _section = 0;
  late Future<List<Worker>> _workersFuture;

  @override
  void initState() {
    super.initState();
    _workersFuture = _repository.getWorkers(city: _city);
    CityStore().getSelectedCity().then((city) {
      if (!mounted) return;
      setState(() {
        _city = city;
        _workersFuture = _repository.getWorkers(city: _city);
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search({String? categoryId}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SearchScreen(initialCategoryId: categoryId, initialCity: _city, initialQuery: _searchController.text.trim()),
    ));
  }

  Widget _nav(String title, int index, IconData icon) {
    final active = _section == index;
    return TextButton.icon(
      onPressed: () => setState(() => _section = index),
      icon: Icon(icon, size: 18),
      label: Text(title),
      style: TextButton.styleFrom(
        foregroundColor: active ? const Color(0xFF1769AA) : const Color(0xFF536273),
        backgroundColor: active ? const Color(0xFFEAF3FB) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
    );
  }

  Widget _header() => Container(
    decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Color(0xFFE7ECF1)))),
    child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1320),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
        child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFEAF3FB), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.handyman_outlined, color: Color(0xFF1769AA), size: 25)),
          const SizedBox(width: 10),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text('مهارت و نیاز', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF172B3D))),
            Text('بازار آنلاین خدمات تخصصی', style: TextStyle(fontSize: 10, color: Color(0xFF788797))),
          ]),
          const SizedBox(width: 30),
          _nav('صفحه اصلی', 0, Icons.home_outlined),
          _nav('جستجوی استادکار', 1, Icons.search),
          _nav('درخواست‌ها', 2, Icons.assignment_outlined),
          _nav('پیام‌ها', 3, Icons.forum_outlined),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () => setState(() => _section = 4),
            icon: const Icon(Icons.person_outline, size: 18),
            label: const Text('حساب کاربری'),
            style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF17324D), side: const BorderSide(color: Color(0xFFD8E1E9)),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11))),
          ),
        ]),
      ),
    )),
  );

  Widget _hero() => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(34, 36, 34, 30),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF102C45), Color(0xFF1769AA)], begin: Alignment.topRight, end: Alignment.bottomLeft),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withOpacity(.13), borderRadius: BorderRadius.circular(30)),
        child: const Text('انتخاب آگاهانه، ارتباط مستقیم', style: TextStyle(color: Colors.white, fontSize: 12))),
      const SizedBox(height: 17),
      const Text('متخصص موردنظرت را\nهوشمندانه پیدا کن', style: TextStyle(color: Colors.white, fontSize: 31, height: 1.45, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      const Text('مهارت‌ها را بررسی کن، نمونه‌کارها را ببین و با استادکار مناسب ارتباط بگیر.', style: TextStyle(color: Color(0xFFDCEAF5), fontSize: 14)),
      const SizedBox(height: 24),
      Container(constraints: const BoxConstraints(maxWidth: 760), padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
        child: Row(children: [
          const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.search, color: Color(0xFF60758A), size: 23)),
          Expanded(child: TextField(controller: _searchController, textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(), decoration: const InputDecoration(hintText: 'چه خدمت یا تخصصی نیاز داری؟', border: InputBorder.none, isDense: true))),
          const SizedBox(width: 8),
          FilledButton(onPressed: _search, style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1769AA),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('جستجو')),
        ])),
      const SizedBox(height: 14),
      Row(children: [const Icon(Icons.location_on_outlined, color: Colors.white70, size: 17), const SizedBox(width: 5),
        Text('نمایش استادکاران در ' + _city, style: const TextStyle(color: Colors.white70, fontSize: 12))]),
    ]),
  );

  Widget _heading(String title, String subtitle, {Widget? action}) => Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF172B3D))),
      const SizedBox(height: 5), Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF788797))),
    ])),
    if (action != null) action,
  ]);

  Widget _categories() => LayoutBuilder(builder: (context, constraints) {
    final count = constraints.maxWidth < 520 ? 2 : constraints.maxWidth < 850 ? 3 : constraints.maxWidth > 1000 ? 6 : 4;
    return GridView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: serviceCategories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: count, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.5),
      itemBuilder: (context, index) {
        final item = serviceCategories[index];
        return Material(color: Colors.white, borderRadius: BorderRadius.circular(15),
          child: InkWell(borderRadius: BorderRadius.circular(15), onTap: () => _search(categoryId: item.id),
            child: Container(padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE7ECF1)), borderRadius: BorderRadius.circular(15)),
              child: Row(children: [
                Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFEAF3FB), borderRadius: BorderRadius.circular(12)),
                  child: Icon(item.icon, color: const Color(0xFF1769AA), size: 23)),
                const SizedBox(width: 10),
                Expanded(child: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, height: 1.5, fontWeight: FontWeight.w700, color: Color(0xFF34495E)))),
              ]),
            )),
        );
      },
    );
  });

  Widget _workerCards() => FutureBuilder<List<Worker>>(
    future: _workersFuture,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(36), child: Center(child: CircularProgressIndicator()));
      if (snapshot.hasError) return Text(_repository.workersLoadErrorMessage(snapshot.error!));
      final rows = snapshot.data ?? [];
      if (rows.isEmpty) return Container(width: double.infinity, padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE7ECF1))),
        child: const Column(children: [Icon(Icons.engineering_outlined, size: 38, color: Color(0xFF91A2B2)), SizedBox(height: 10),
          Text('هنوز استادکاری در این شهر ثبت نشده است.', style: TextStyle(color: Color(0xFF66788A)))]));
      return LayoutBuilder(builder: (context, constraints) {
        final count = constraints.maxWidth < 560 ? 1 : constraints.maxWidth > 1050 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: rows.length > 9 ? 9 : rows.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: count, crossAxisSpacing: 14, mainAxisSpacing: 14, mainAxisExtent: 178),
          itemBuilder: (context, index) {
            final worker = rows[index];
            final avatar = worker.avatarUrl?.trim();
            return Material(color: Colors.white, borderRadius: BorderRadius.circular(16),
              child: InkWell(borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => WorkerDetailScreen(worker: worker))),
                child: Container(padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE7ECF1)), borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(radius: 25, backgroundColor: const Color(0xFFEAF3FB),
                        backgroundImage: avatar == null || avatar.isEmpty ? null : NetworkImage(avatar),
                        child: avatar == null || avatar.isEmpty ? const Icon(Icons.person_outline, color: Color(0xFF1769AA)) : null),
                      const SizedBox(width: 11),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(worker.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF203448))),
                        const SizedBox(height: 4), Text(worker.headline, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF738394))),
                      ])),
                      if (worker.isVerified) const Icon(Icons.verified, color: Color(0xFF2386C8), size: 19),
                    ]),
                    const Spacer(),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 15, color: Color(0xFF8292A1)), const SizedBox(width: 3),
                      Text(worker.city, style: const TextStyle(fontSize: 11, color: Color(0xFF738394))), const Spacer(),
                      const Icon(Icons.star_rounded, size: 16, color: Color(0xFFE7A52B)), const SizedBox(width: 3),
                      Text(worker.reviewCount == 0 ? 'بدون امتیاز' : worker.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 11, color: Color(0xFF536273))),
                    ]),
                    const SizedBox(height: 11), const Divider(height: 1, color: Color(0xFFEFF2F5)), const SizedBox(height: 9),
                    Row(children: [
                      Text(worker.experienceYears.toString() + ' سال سابقه', style: const TextStyle(fontSize: 11, color: Color(0xFF738394))),
                      const Spacer(), const Text('مشاهده پروفایل', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1769AA))),
                      const SizedBox(width: 4), const Icon(Icons.arrow_back, size: 14, color: Color(0xFF1769AA)),
                    ]),
                  ]),
                )),
            );
          },
        );
      });
    },
  );

  Widget _home() => LayoutBuilder(builder: (context, constraints) {
    final compact = constraints.maxWidth < 600;
    final horizontal = compact ? 14.0 : 28.0;
    return ListView(padding: EdgeInsets.fromLTRB(horizontal, compact ? 16 : 28, horizontal, 48), children: [
    _hero(), const SizedBox(height: 34),
    _heading('خدمات و تخصص‌ها', 'دسته موردنظرت را انتخاب کن و متخصصان مرتبط را ببین.',
      action: TextButton(onPressed: () => setState(() => _section = 1), child: const Text('مشاهده همه خدمات'))),
    const SizedBox(height: 16), _categories(), const SizedBox(height: 36),
    _heading('استادکاران ' + _city, 'پروفایل‌ها، سابقه و امتیازها را بررسی و مقایسه کن.',
      action: TextButton(onPressed: () => setState(() => _section = 1), child: const Text('جستجوی پیشرفته'))),
    const SizedBox(height: 16), _workerCards(), const SizedBox(height: 30),
    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFFF0F6FB), borderRadius: BorderRadius.circular(18)),
      child: compact ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('استادکار هستی؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF17324D))),
        const SizedBox(height: 6),
        const Text('مهارت و تجربه‌ات را معرفی کن تا کاربران راحت‌تر پیدایت کنند.', style: TextStyle(fontSize: 12, color: Color(0xFF60758A))),
        const SizedBox(height: 14),
        FilledButton(onPressed: () => setState(() => _section = 4), child: const Text('ورود به حساب کاربری')),
      ]) : Row(children: [
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('استادکار هستی؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF17324D))),
          SizedBox(height: 6), Text('مهارت و تجربه‌ات را معرفی کن تا کاربران راحت‌تر پیدایت کنند.', style: TextStyle(fontSize: 12, color: Color(0xFF60758A))),
        ])),
        if (!compact) const SizedBox(width: 16),
        if (compact) const SizedBox(height: 14),
        FilledButton(onPressed: () => setState(() => _section = 4), child: const Text('ورود به حساب کاربری')),
      ])),
  ]);
  });

  Widget _content() {
    switch (_section) {
      case 1: return const SearchScreen();
      case 2: return const RequestsScreen();
      case 3: return const ChatInboxScreen();
      case 4: return const ProfileScreen();
      default: return _home();
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      body: Column(children: [
        _header(),
        Expanded(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1320),
          child: _section == 0 ? _home() : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: ClipRRect(borderRadius: BorderRadius.circular(16), child: ColoredBox(color: Colors.white, child: _content())),
          ),
        ))),
        Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE7ECF1)))),
          child: const Center(child: Text('مهارت و نیاز  •  بستری برای یافتن و معرفی خدمات تخصصی', style: TextStyle(fontSize: 11, color: Color(0xFF8292A1))))),
      ]),
    ),
  );
}
