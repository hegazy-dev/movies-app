import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/core/constants/app_assets.dart';
import 'package:movies/core/state/ui_state.dart';
import 'package:movies/features/auth/data/data_sources/auth_data_source.dart';
import 'package:movies/features/auth/presentation/screens/login_screen.dart';
import 'package:movies/features/home/data/models/movie_model.dart';
import 'package:movies/features/profile/data/repositories/profile_repository.dart';
import 'package:movies/features/profile/presentation/bloc/history_bloc.dart';
import 'package:movies/features/profile/presentation/bloc/history_event.dart';
import 'package:movies/features/profile/presentation/bloc/watchlist_bloc.dart';
import 'package:movies/features/profile/presentation/bloc/watchlist_event.dart';
import 'package:movies/features/profile/presentation/screens/update_profile_screen.dart';
import 'package:movies/features/profile/presentation/widgets/empty_watchlist.dart';
import 'package:movies/features/profile/presentation/widgets/movie_grid.dart';
import 'package:movies/features/profile/presentation/widgets/profile_action_buttons.dart';
import 'package:movies/features/profile/presentation/widgets/profile_header.dart';
import 'package:movies/features/profile/presentation/widgets/profile_tabs.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text('Please sign in.'));

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              WatchlistBloc()..add(GetWatchlistEvent(userId: user.uid)),
        ),
        BlocProvider(
          create: (_) => HistoryBloc()..add(GetHistoryEvent(userId: user.uid)),
        ),
      ],
      child: _ProfileTabView(user: user),
    );
  }
}

class _ProfileTabView extends StatefulWidget {
  final User user;

  const _ProfileTabView({required this.user});

  @override
  State<_ProfileTabView> createState() => _ProfileTabViewState();
}

class _ProfileTabViewState extends State<_ProfileTabView> {
  late Future<UserProfile> _profile = ProfileRepository().getProfile(
    widget.user,
  );
  int _selectedTab = 0;
  bool _signingOut = false;

  void _reloadWatchlist() {
    context.read<WatchlistBloc>().add(
      GetWatchlistEvent(userId: widget.user.uid),
    );
  }

  void _reloadHistory() {
    context.read<HistoryBloc>().add(GetHistoryEvent(userId: widget.user.uid));
  }

  void _refreshMovies() {
    _reloadWatchlist();
    _reloadHistory();
  }

  Future<void> _editProfile(UserProfile? profile) async {
    if (profile == null) {
      setState(() => _profile = ProfileRepository().getProfile(widget.user));
      return;
    }
    final updated = await Navigator.push<UserProfile>(
      context,
      MaterialPageRoute(builder: (_) => UpdateProfileScreen(profile: profile)),
    );

    if (mounted && updated != null) {
      setState(() => _profile = Future.value(updated));
    }
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    final navigator = Navigator.of(context);

    try {
      await AuthDataSource().signOut();
    } catch (_) {
      if (FirebaseAuth.instance.currentUser != null) {
        if (!mounted) return;
        setState(() => _signingOut = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sign out. Try again.')),
        );
        return;
      }
    }

    if (navigator.mounted) {
      navigator.pushNamedAndRemoveUntil(LoginScreen.routeName, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final watchlist = context.watch<WatchlistBloc>().state.moviesState;
    final history = context.watch<HistoryBloc>().state.moviesState;
    final showingWatchlist = _selectedTab == 0;

    return Column(
      children: [
        ColoredBox(
          color: const Color(0xFF212121),
          child: Column(
            children: [
              const SizedBox(height: 18),
              FutureBuilder<UserProfile>(
                future: _profile,
                builder: (context, snapshot) {
                  final profile = snapshot.data;
                  final name = profile?.name ?? widget.user.displayName ?? '';

                  return Column(
                    children: [
                      ProfileHeader(
                        userName: name.isEmpty ? 'Movie fan' : name,
                        avatarPath:
                            AppAssets.avatars[profile?.avatarIndex ??
                                AppAssets.defaultAvatarIndex],
                        wishListCount: watchlist.data?.length ?? 0,
                        historyCount: history.data?.length ?? 0,
                      ),
                      const SizedBox(height: 12),
                      ProfileActionButtons(
                        onEditProfile: () => _editProfile(profile),
                        onExit: _signingOut ? null : _signOut,
                      ),
                      if (snapshot.hasError)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text(
                            'Could not load your profile. Tap Edit Profile to retry.',
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              ProfileTabs(
                selectedIndex: _selectedTab,
                onTabChanged: (index) => setState(() => _selectedTab = index),
              ),
            ],
          ),
        ),
        Expanded(
          child: _buildMovies(
            showingWatchlist ? watchlist : history,
            emptyLabel: showingWatchlist
                ? 'Your watchlist is empty'
                : 'Your viewing history is empty',
            retry: showingWatchlist ? _reloadWatchlist : _reloadHistory,
          ),
        ),
      ],
    );
  }

  Widget _buildMovies(
    UiState<List<MovieModel>> state, {
    required String emptyLabel,
    required VoidCallback retry,
  }) {
    return switch (state.status) {
      UiStateStatus.initial ||
      UiStateStatus.loading => const Center(child: CircularProgressIndicator()),
      UiStateStatus.empty => EmptyWatchlist(label: emptyLabel),
      UiStateStatus.error => Center(
        child: TextButton(
          onPressed: retry,
          child: const Text('Could not load movies. Retry'),
        ),
      ),
      UiStateStatus.success => MovieGrid(
        movies: state.data!,
        onMovieClosed: _refreshMovies,
      ),
    };
  }
}
