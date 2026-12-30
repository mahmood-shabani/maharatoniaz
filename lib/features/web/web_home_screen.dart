import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/service_categories.dart';
import '../../data/iran_locations.dart';
import '../../models/worker.dart';
import '../../services/city_store.dart';
import '../../services/marketplace_repository.dart';
import '../profile/profile_screen.dart';
import '../chat/chat_inbox_screen.dart';
import '../requests/requests_screen.dart';
import '../search/search_screen.dart';
import '../workers/worker_detail_screen.dart';

/// A dedicated, responsive marketplace experience for the website.
class WebHomeScreen extends StatefulWidget {
  const WebHomeScreen({super.key});

  @override
  State<WebHomeScreen> createState() => _WebHomeScreenState();
}

class _WebHomeScreenState extends State<WebHomeScreen> {
  static const _navy = Color(0xFF10283F);
  static const _blue = Color(0xFF1769AA);
  static const _blueDark = Color(0xFF10558F);
  static const _ink = Color(0xFF1D3145);
  static const _muted = Color(0xFF718096);
  static const _line = Color(0xFFE7EDF3);
  static const _canvas = Color(0xFFF5F8FC);

  final _repository = MarketplaceRepository();
  final _searchController = TextEditingController();
  String _city = 'تهران';
  int _section = 0;
  late Future<List<Worker>> _workersFuture;
  String? _appDownloadUrl;
  String? _appVersionLabel;
  bool _appDownloadLoading = true;

  bool get _compact => MediaQuery.sizeOf(context).width < 720;

  @override
  void initState() {
    super.initState();
    _workersFuture = _repository.getWorkers(city: _city);
    _loadLatestAppRelease();
    CityStore().getWebSelectedCity().then((city) {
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

  Future<void> _loadLatestAppRelease() async {
    try {
      final client = Supabase.instance.client;
      final release = await client
          .from('app_releases')
          .select('version,build_number,object_path')
          .eq('is_current', true)
          .order('published_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (!mounted) return;
      if (release == null || (release['object_path'] as String?)?.isNotEmpty != true) {
        setState(() => _appDownloadLoading = false);
        return;
      }
      final objectPath = release['object_path'] as String;
      final url = client.storage.from('app-releases').getPublicUrl(objectPath);
      setState(() {
        _appDownloadUrl = url;
        _appVersionLabel = 'نسخه ${release['version']} · ساخت ${release['build_number']}';
        _appDownloadLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _appDownloadLoading = false);
    }
  }

  String get _appDownloadStatus {
    if (_appDownloadLoading) return 'در حال دریافت اطلاعات آخرین نسخه…';
    if (_appDownloadUrl == null) return 'فعلاً نسخه‌ای برای دانلود منتشر نشده است.';
    return '${_appVersionLabel ?? 'آخرین نسخه'} آماده دانلود است.';
  }

  void _selectCity(String city) {
    if (city == _city) return;
    setState(() {
      _city = city;
      _workersFuture = _repository.getWorkers(city: city);
    });
    CityStore().saveWebSelectedCity(city);
  }

  void _search({String? categoryId}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SearchScreen(
        initialCategoryId: categoryId,
        initialCity: _city,
        initialQuery: _searchController.text.trim(),
      ),
    ));
  }

  void _openSection(int index) {
    setState(() => _section = index);
  }

  Widget _brandMark({double size = 44}) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [_blue, _blueDark],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ),
      borderRadius: BorderRadius.circular(size * .28),
      boxShadow: [
        BoxShadow(color: _blue.withOpacity(.19), blurRadius: 16, offset: const Offset(0, 6)),
      ],
    ),
    child: Icon(Icons.handyman_rounded, color: Colors.white, size: size * .55),
  );

  Future<void> _openCityPicker({bool onDark = false}) async {
    var selectedProvince = iranProvinces.firstWhere(
      (province) => iranProvinceCities[province]!.contains(_city),
      orElse: () => 'تهران',
    );
    var query = '';
    final searchController = TextEditingController();
    final selectedCity = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final provinceCities = iranProvinceCities[selectedProvince] ?? const <String>[];
          final normalizedQuery = query.trim().toLowerCase();
          final visibleCities = provinceCities.where((city) =>
            city.toLowerCase().contains(normalizedQuery)).toList();
          return Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            child: SizedBox(
              width: 460,
              height: MediaQuery.sizeOf(context).height * .78,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF3FB),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.location_city_rounded, color: _blue),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('انتخاب موقعیت', style: TextStyle(
                            color: _navy, fontSize: 17, fontWeight: FontWeight.w900,
                          )),
                          SizedBox(height: 3),
                          Text('ابتدا استان و سپس شهر را انتخاب کن', style: TextStyle(
                            color: _muted, fontSize: 11,
                          )),
                        ],
                      )),
                      IconButton(
                        tooltip: 'بستن',
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close_rounded, color: _muted),
                      ),
                    ]),
                    const SizedBox(height: 18),
                    const Text('استان', style: TextStyle(
                      color: _ink, fontSize: 12, fontWeight: FontWeight.w800,
                    )),
                    const SizedBox(height: 7),
                    DropdownButtonFormField<String>(
                      value: selectedProvince,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF6F8FB),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(color: _line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(color: _line),
                        ),
                      ),
                      items: iranProvinces.map((province) => DropdownMenuItem(
                        value: province,
                        child: Text(province, style: const TextStyle(fontSize: 13)),
                      )).toList(),
                      onChanged: (province) {
                        if (province == null) return;
                        setDialogState(() {
                          selectedProvince = province;
                          query = '';
                          searchController.clear();
                        });
                      },
                    ),
                    const SizedBox(height: 13),
                    TextField(
                      controller: searchController,
                      onChanged: (value) => setDialogState(() => query = value),
                      decoration: InputDecoration(
                        hintText: 'جست‌وجوی شهر در استان انتخاب‌شده',
                        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9AA7B4)),
                        prefixIcon: const Icon(Icons.search_rounded, color: _blue),
                        suffixIcon: query.isEmpty ? null : IconButton(
                          onPressed: () {
                            searchController.clear();
                            setDialogState(() => query = '');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF6F8FB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(color: _line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(color: _line),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(children: [
                      Text(selectedProvince, style: const TextStyle(
                        color: _muted, fontSize: 11, fontWeight: FontWeight.w700,
                      )),
                      const Spacer(),
                      Text('${visibleCities.length} شهر', style: const TextStyle(
                        color: _muted, fontSize: 10,
                      )),
                    ]),
                    const SizedBox(height: 5),
                    Expanded(
                      child: visibleCities.isEmpty
                        ? const Center(child: Text('شهری با این نام پیدا نشد.',
                            style: TextStyle(color: _muted, fontSize: 12)))
                        : ListView.separated(
                            itemCount: visibleCities.length,
                            separatorBuilder: (_, __) => const Divider(height: 1, color: _line),
                            itemBuilder: (context, index) {
                              final city = visibleCities[index];
                              final isSelected = city == _city;
                              return ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 7),
                                leading: Icon(
                                  isSelected ? Icons.check_circle_rounded : Icons.location_on_outlined,
                                  color: isSelected ? _blue : _muted,
                                  size: 19,
                                ),
                                title: Text(city, style: TextStyle(
                                  color: isSelected ? _blue : _ink,
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                                )),
                                onTap: () => Navigator.pop(dialogContext, city),
                              );
                            },
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    searchController.dispose();
    if (selectedCity != null) _selectCity(selectedCity);
  }

  Widget _cityPicker({bool onDark = false}) => InkWell(
    onTap: () => _openCityPicker(onDark: onDark),
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withOpacity(.10) : const Color(0xFFF3F7FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: onDark ? Colors.white.withOpacity(.18) : _line),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.location_on_outlined, size: 17, color: onDark ? Colors.white : _blue),
        const SizedBox(width: 5),
        Text(_city, style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w800,
          color: onDark ? Colors.white : _ink,
        )),
        const SizedBox(width: 3),
        Icon(Icons.keyboard_arrow_down, size: 17, color: onDark ? Colors.white70 : _muted),
      ]),
    ),
  );

  Widget _navItem(String title, int index, IconData icon) {
    final active = _section == index;
    return TextButton.icon(
      onPressed: () => _openSection(index),
      icon: Icon(icon, size: 18),
      label: Text(title),
      style: TextButton.styleFrom(
        foregroundColor: active ? _blue : const Color(0xFF526477),
        backgroundColor: active ? const Color(0xFFEAF3FB) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _header() => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: _line)),
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: _compact ? 16 : 30, vertical: 12),
          child: Row(children: [
            _brandMark(size: _compact ? 40 : 44),
            const SizedBox(width: 10),
            Expanded(
              flex: _compact ? 1 : 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('مهارت و نیاز', style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w900, color: _navy, height: 1.2,
                  )),
                  SizedBox(height: 3),
                  Text('بازار آنلاین خدمات تخصصی', style: TextStyle(
                    fontSize: 10, color: _muted, fontWeight: FontWeight.w500,
                  )),
                ],
              ),
            ),
            if (!_compact) ...[
              const SizedBox(width: 30),
              _navItem('صفحه اصلی', 0, Icons.home_outlined),
              _navItem('جستجوی استادکار', 1, Icons.search),
              _navItem('درخواست‌ها', 2, Icons.assignment_outlined),
              _navItem('پیام‌ها', 3, Icons.forum_outlined),
              const Spacer(),
              _cityPicker(),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => _openSection(4),
                icon: const Icon(Icons.person_outline, size: 18),
                label: const Text('حساب کاربری'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  side: const BorderSide(color: _line),
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ] else ...[
              _cityPicker(),
              const SizedBox(width: 7),
              PopupMenuButton<int>(
                tooltip: 'منوی سایت',
                onSelected: _openSection,
                icon: const Icon(Icons.menu_rounded, color: _navy, size: 27),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 0, child: Text('صفحه اصلی')),
                  PopupMenuItem(value: 1, child: Text('جستجوی استادکار')),
                  PopupMenuItem(value: 2, child: Text('درخواست‌ها')),
                  PopupMenuItem(value: 3, child: Text('پیام‌ها')),
                  PopupMenuItem(value: 4, child: Text('حساب کاربری')),
                ],
              ),
            ],
          ]),
        ),
      ),
    ),
  );

  Widget _hero() {
    final compact = _compact;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_navy, Color(0xFF123D60), _blue],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(compact ? 22 : 28),
        boxShadow: [
          BoxShadow(color: _navy.withOpacity(.14), blurRadius: 28, offset: const Offset(0, 13)),
        ],
      ),
      child: Stack(children: [
        Positioned(top: -75, left: -35, child: Container(
          width: 230, height: 230,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(.07), width: 32),
          ),
        )),
        Positioned(bottom: -110, right: compact ? -90 : 140, child: Container(
          width: 250, height: 250,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(.045),
          ),
        )),
        Padding(
          padding: EdgeInsets.fromLTRB(compact ? 19 : 48, compact ? 25 : 43, compact ? 19 : 48, compact ? 22 : 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.10),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withOpacity(.14)),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.verified_outlined, color: Color(0xFF9ED6FF), size: 15),
                  SizedBox(width: 6),
                  Text('راهی مطمئن برای پیدا کردن متخصص', style: TextStyle(
                    color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600,
                  )),
                ]),
              ),
              SizedBox(height: compact ? 19 : 24),
              Text(
                compact ? 'متخصص موردنظرت را\nپیدا کن، با خیال راحت' : 'برای هر نیازی،\nیک مهارت قابل اعتماد',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 27 : 39,
                  height: 1.45,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'تخصص‌ها را جست‌وجو کن، نمونه‌کارها را ببین و\nبا استادکار مناسب ارتباط بگیر.',
                style: TextStyle(
                  color: const Color(0xFFD8E8F5),
                  fontSize: compact ? 12 : 14,
                  height: 1.9,
                ),
              ),
              SizedBox(height: compact ? 20 : 26),
              Container(
                constraints: const BoxConstraints(maxWidth: 760),
                padding: EdgeInsets.all(compact ? 7 : 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(.12), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: compact
                    ? Column(children: [
                        Row(children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 9),
                            child: Icon(Icons.search_rounded, color: _blue, size: 23),
                          ),
                          Expanded(child: TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => _search(),
                            decoration: const InputDecoration(
                              hintText: 'چه خدمتی نیاز داری؟',
                              border: InputBorder.none,
                              isDense: true,
                              hintStyle: TextStyle(fontSize: 13, color: Color(0xFF9AA7B4)),
                            ),
                          )),
                        ]),
                        const SizedBox(height: 7),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _search,
                            icon: const Icon(Icons.search, size: 18),
                            label: const Text('جستجوی استادکار'),
                            style: FilledButton.styleFrom(
                              backgroundColor: _blue,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                            ),
                          ),
                        ),
                      ])
                    : Row(children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 13),
                          child: Icon(Icons.search_rounded, color: _blue, size: 24),
                        ),
                        Expanded(child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _search(),
                          decoration: const InputDecoration(
                            hintText: 'نام خدمت، تخصص یا استادکار را جست‌وجو کن',
                            border: InputBorder.none,
                            isDense: true,
                            hintStyle: TextStyle(fontSize: 13, color: Color(0xFF9AA7B4)),
                          ),
                        )),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _search,
                          style: FilledButton.styleFrom(
                            backgroundColor: _blue,
                            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 17),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                          ),
                          child: const Text('جستجو'),
                        ),
                      ]),
              ),
              SizedBox(height: compact ? 15 : 18),
              Row(children: [
                const Icon(Icons.location_on_outlined, color: Color(0xFFB7D7EF), size: 17),
                const SizedBox(width: 5),
                const Text('جست‌وجو در شهر', style: TextStyle(color: Colors.white70, fontSize: 11)),
                const SizedBox(width: 8),
                _cityPicker(onDark: true),
              ]),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _sectionHeading(String title, String subtitle, {Widget? action}) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(
            fontSize: 19, fontWeight: FontWeight.w900, color: _ink,
          )),
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(
            fontSize: 11, color: _muted, height: 1.7,
          )),
        ],
      )),
      if (action != null) action,
    ],
  );

  // Website-only category artwork: intentionally independent from the app's icon set.
  IconData _webCategoryIcon(String id) {
    switch (id) {
      case 'motorcycle':
        return Icons.two_wheeler_rounded;
      case 'automotive':
        return Icons.directions_car_filled_rounded;
      case 'heavy_machinery':
        return Icons.agriculture_rounded;
      case 'machining':
        return Icons.precision_manufacturing_rounded;
      case 'spare_parts':
        return Icons.settings_suggest_rounded;
      case 'construction':
        return Icons.construction_rounded;
      case 'electrical':
        return Icons.electrical_services_rounded;
      case 'plumbing':
        return Icons.plumbing_rounded;
      case 'welding':
        return Icons.handyman_rounded;
      case 'cooling':
        return Icons.ac_unit_rounded;
      case 'painting':
        return Icons.format_paint_rounded;
      case 'services':
        return Icons.home_repair_service_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }

  Color _webCategoryAccent(String id) {
    switch (id) {
      case 'motorcycle':
      case 'automotive':
        return const Color(0xFF1769AA);
      case 'heavy_machinery':
      case 'machining':
      case 'welding':
        return const Color(0xFF287C78);
      case 'spare_parts':
      case 'electrical':
        return const Color(0xFF6A63A8);
      case 'construction':
      case 'plumbing':
        return const Color(0xFFB47735);
      case 'cooling':
        return const Color(0xFF3986B7);
      case 'painting':
        return const Color(0xFFB45F83);
      default:
        return const Color(0xFF607D91);
    }
  }

  Widget _webCategoryIconTile(String id, {double size = 42}) {
    final accent = _webCategoryAccent(id);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withOpacity(.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withOpacity(.12)),
      ),
      child: Icon(_webCategoryIcon(id), color: accent, size: size * .54),
    );
  }

  Widget _categoryGrid() => LayoutBuilder(builder: (context, constraints) {
    final compact = constraints.maxWidth < 560;
    final count = compact ? 2 : constraints.maxWidth < 900 ? 3 : constraints.maxWidth < 1160 ? 4 : 6;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: serviceCategories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: count,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: compact ? 1.32 : 1.55,
      ),
      itemBuilder: (context, index) {
        final item = serviceCategories[index];
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: () => _search(categoryId: item.id),
            child: Container(
              padding: EdgeInsets.all(compact ? 12 : 14),
              decoration: BoxDecoration(
                border: Border.all(color: _line),
                borderRadius: BorderRadius.circular(17),
              ),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _webCategoryIconTile(item.id, size: 42),
                        Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, height: 1.5, fontWeight: FontWeight.w800, color: _ink)),
                      ],
                    )
                  : Row(children: [
                      _webCategoryIconTile(item.id, size: 46),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, height: 1.5, fontWeight: FontWeight.w800, color: _ink))),
                    ]),
            ),
          ),
        );
      },
    );
  });

  Widget _workerCard(Worker worker) {
    final avatar = worker.avatarUrl?.trim();
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => WorkerDetailScreen(worker: worker)),
        ),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(color: _line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFFEAF3FB),
                backgroundImage: avatar == null || avatar.isEmpty ? null : NetworkImage(avatar),
                child: avatar == null || avatar.isEmpty
                    ? const Icon(Icons.person_outline, color: _blue)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(worker.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: _ink)),
                const SizedBox(height: 4),
                Text(worker.headline, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: _muted)),
              ])),
              if (worker.isVerified) const Icon(Icons.verified_rounded, color: _blue, size: 19),
            ]),
            const Spacer(),
            Row(children: [
              const Icon(Icons.location_on_outlined, size: 15, color: _muted),
              const SizedBox(width: 3),
              Expanded(child: Text(worker.city, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: _muted))),
              const Icon(Icons.star_rounded, size: 16, color: Color(0xFFE5A12A)),
              const SizedBox(width: 3),
              Text(worker.reviewCount == 0 ? 'بدون امتیاز' : worker.rating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 10, color: _ink, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 11),
            const Divider(height: 1, color: _line),
            const SizedBox(height: 9),
            Row(children: [
              Text(worker.experienceYears.toString() + ' سال سابقه',
                style: const TextStyle(fontSize: 10, color: _muted)),
              const Spacer(),
              const Text('مشاهده پروفایل', style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w900, color: _blue,
              )),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_back_rounded, size: 13, color: _blue),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _workerGrid() => FutureBuilder<List<Worker>>(
    future: _workersFuture,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Padding(
          padding: EdgeInsets.all(36),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (snapshot.hasError) {
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: _line)),
          child: Text(_repository.workersLoadErrorMessage(snapshot.error!),
            style: const TextStyle(color: _muted, fontSize: 12)),
        );
      }
      final workers = snapshot.data ?? <Worker>[];
      if (workers.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: _line)),
          child: const Column(children: [
            Icon(Icons.engineering_outlined, size: 38, color: Color(0xFF91A2B2)),
            SizedBox(height: 10),
            Text('هنوز استادکاری در این شهر ثبت نشده است.',
              style: TextStyle(color: _muted, fontSize: 12)),
          ]),
        );
      }
      return LayoutBuilder(builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final count = compact ? 1 : constraints.maxWidth < 900 ? 2 : 3;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: workers.length > 9 ? 9 : workers.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            crossAxisSpacing: 13,
            mainAxisSpacing: 13,
            mainAxisExtent: 158,
          ),
          itemBuilder: (context, index) => _workerCard(workers[index]),
        );
      });
    },
  );

  Widget _home() {
    final compact = _compact;
    final side = compact ? 15.0 : 30.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(side, compact ? 17 : 30, side, 45),
      children: [
        _hero(),
        SizedBox(height: compact ? 30 : 42),
        _sectionHeading(
          'دسته‌بندی خدمات',
          'از میان تخصص‌های مختلف، خدمت موردنیازت را انتخاب کن.',
          action: TextButton(
            onPressed: () => _openSection(1),
            child: const Text('همه خدمات'),
          ),
        ),
        const SizedBox(height: 16),
        _categoryGrid(),
        SizedBox(height: compact ? 30 : 42),
        _sectionHeading(
          'استادکاران شهر ' + _city,
          'پروفایل، سابقه و امتیازها را بررسی و مقایسه کن.',
          action: TextButton(
            onPressed: () => _openSection(1),
            child: const Text('جستجوی پیشرفته'),
          ),
        ),
        const SizedBox(height: 16),
        _workerGrid(),
        const SizedBox(height: 30),
        Container(
          padding: EdgeInsets.all(compact ? 19 : 26),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3FB),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDCEAF5)),
          ),
          child: compact
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('استادکار هستی؟', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _navy)),
                  const SizedBox(height: 7),
                  const Text('مهارت و تجربه‌ات را معرفی کن تا کاربران راحت‌تر پیدایت کنند.',
                    style: TextStyle(fontSize: 11, color: _muted, height: 1.8)),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () => _openSection(4),
                    style: FilledButton.styleFrom(backgroundColor: _blue),
                    child: const Text('ورود به حساب کاربری'),
                  ),
                ])
              : Row(children: [
                  const Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('استادکار هستی؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _navy)),
                      SizedBox(height: 7),
                      Text('مهارت و تجربه‌ات را معرفی کن تا کاربران راحت‌تر پیدایت کنند.',
                        style: TextStyle(fontSize: 12, color: _muted)),
                    ],
                  )),
                  FilledButton(
                    onPressed: () => _openSection(4),
                    style: FilledButton.styleFrom(backgroundColor: _blue, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)),
                    child: const Text('ورود به حساب کاربری'),
                  ),
                ]),
        ),
        const SizedBox(height: 18),
        _appDownloadBanner(),
      ],
    );
  }

  Widget _appDownloadBanner() {
    final compact = _compact;
    return Container(
      padding: EdgeInsets.all(compact ? 18 : 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_navy, Color(0xFF174D75)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.phone_android_rounded, color: Color(0xFFB9DFFF), size: 30),
                const SizedBox(height: 10),
                const Text('مهارت و نیاز؛ همیشه همراهت',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                const Text('برای دسترسی سریع‌تر، نسخه اندروید برنامه را نصب کن.',
                  style: TextStyle(color: Color(0xFFD8E8F5), fontSize: 11, height: 1.8)),
                const SizedBox(height: 5),
                Text(_appDownloadStatus,
                  style: const TextStyle(color: Color(0xFFB9DFFF), fontSize: 10)),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _appDownloadUrl == null ? null : _downloadApp,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(_appDownloadLoading ? 'در حال بررسی نسخه…' : 'دانلود نسخه اندروید'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _navy,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                const Icon(Icons.phone_android_rounded, color: Color(0xFFB9DFFF), size: 38),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مهارت و نیاز؛ همیشه همراهت',
                        style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                      SizedBox(height: 6),
                      Text('برای دسترسی سریع‌تر، نسخه اندروید برنامه را نصب کن.',
                        style: TextStyle(color: Color(0xFFD8E8F5), fontSize: 12)),
                      SizedBox(height: 5),
                      Text(_appDownloadStatus,
                        style: TextStyle(color: Color(0xFFB9DFFF), fontSize: 10)),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: _appDownloadUrl == null ? null : _downloadApp,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(_appDownloadLoading ? 'در حال بررسی نسخه…' : 'دانلود نسخه اندروید'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _navy,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _downloadApp() async {
    final url = _appDownloadUrl;
    if (url == null) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, webOnlyWindowName: '_blank');
  }

  Widget _content() {
    switch (_section) {
      case 1:
        return SearchScreen(initialCity: _city);
      case 2:
        return const RequestsScreen();
      case 3:
        return const ChatInboxScreen();
      case 4:
        return const ProfileScreen();
      default:
        return _home();
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = _compact;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _canvas,
        body: Column(children: [
          _header(),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: _section == 0
                    ? _home()
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 28, vertical: compact ? 0 : 20),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(compact ? 0 : 18),
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              scaffoldBackgroundColor: _canvas,
                              appBarTheme: const AppBarTheme(
                                backgroundColor: Colors.white,
                                foregroundColor: _navy,
                                elevation: 0,
                                centerTitle: false,
                                titleTextStyle: TextStyle(
                                  color: _navy,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              cardTheme: CardThemeData(
                                color: Colors.white,
                                elevation: 0,
                                margin: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                  side: const BorderSide(color: _line),
                                ),
                              ),
                              dividerTheme: const DividerThemeData(
                                color: _line,
                                thickness: 1,
                                space: 1,
                              ),
                              inputDecorationTheme: InputDecorationTheme(
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(13),
                                  borderSide: const BorderSide(color: _line),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(13),
                                  borderSide: const BorderSide(color: _line),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(13),
                                  borderSide: const BorderSide(color: _blue, width: 1.5),
                                ),
                              ),
                              filledButtonTheme: FilledButtonThemeData(
                                style: FilledButton.styleFrom(
                                  backgroundColor: _blue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1080),
                                child: _content(),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: _line)),
            ),
            child: const Center(
              child: Text('مهارت و نیاز  •  بستری برای یافتن و معرفی خدمات تخصصی',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: _muted)),
            ),
          ),
        ]),
      ),
    );
  }
}
