import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/core/update/update_service.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/features/adhkar/presentation/pages/adhkar_page.dart';
import 'package:noor/features/hadith/presentation/pages/hadith_page.dart';
import 'package:noor/features/more/presentation/pages/more_page.dart';
import 'package:noor/features/prayer_times/presentation/pages/prayer_times_page.dart';
import 'package:noor/features/quran/presentation/pages/quran_page.dart';

/// الهيكل العام: خلفية موحّدة، صفحات محفوظة الحالة، وشريط تنقّل سفلي.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // بعد أول رسمة، نشوف لو فيه تحديث.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        checkForUpdate(context);
      }
    });
  }

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      PrayerTimesPage(onNavigate: _goTo),
      const QuranPage(),
      const AdhkarPage(),
      const HadithPage(),
      MorePage(onNavigate: _goTo),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: _index, children: pages),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).extension<AppPalette>()?.hairline ??
                  AppColors.border,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _goTo,
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.nightlight_outlined),
              selectedIcon: Icon(Icons.nightlight_round),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'المصحف',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome_rounded),
              label: 'الأذكار',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_books_outlined),
              selectedIcon: Icon(Icons.library_books_rounded),
              label: 'الحديث',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'المزيد',
            ),
          ],
        ),
      ),
    );
  }
}