import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/core/theme/app_colors.dart';
import 'package:movies/features/browse/presentation/screens/browse_tab.dart';
import 'package:movies/features/home/presentation/bloc/home_bloc.dart';
import 'package:movies/features/home/presentation/bloc/home_event.dart';
import 'package:movies/features/home/presentation/screens/home_tab.dart';
import 'package:movies/features/profile/presentation/screens/profile_tab.dart';
import 'package:movies/features/search/presentation/screens/search_tab.dart';
import 'package:movies/shared/widgets/active_nav_bar_icon.dart';
import 'package:movies/shared/widgets/inactive_nav_bar_icon.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTab(onSeeMore: () => _selectTab(2)),
      const SearchTab(),
      const BrowseTab(),
      const ProfileTab(),
    ];

    return BlocProvider(
      create: (_) => HomeBloc()..add(GetMoviesEvent()),
      child: Scaffold(
        body: SafeArea(bottom: false, child: tabs[_currentIndex]),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BottomNavigationBar(
              backgroundColor: AppColors.surface,
              elevation: 0,
              currentIndex: _currentIndex,
              onTap: _selectTab,
              items: const [
                BottomNavigationBarItem(
                  icon: InactiveNavBarIcon(iconName: 'home'),
                  activeIcon: ActiveNavBarIcon(iconName: 'home'),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: InactiveNavBarIcon(iconName: 'search'),
                  activeIcon: ActiveNavBarIcon(iconName: 'search'),
                  label: 'Search',
                ),
                BottomNavigationBarItem(
                  icon: InactiveNavBarIcon(iconName: 'explore'),
                  activeIcon: ActiveNavBarIcon(iconName: 'explore'),
                  label: 'Browse',
                ),
                BottomNavigationBarItem(
                  icon: InactiveNavBarIcon(iconName: 'profile'),
                  activeIcon: ActiveNavBarIcon(iconName: 'profile'),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
