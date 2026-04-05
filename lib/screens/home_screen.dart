import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import '../widgets/post_card.dart';
import '../widgets/error_state_widget.dart';

/// Home screen that fetches posts from the API and displays them in a list.
/// Manages loading, success, and error states internally.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();

  // State variables
  List<Post> _posts = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Load posts when the screen first opens
    _loadPosts();
  }

  /// Fetches posts from the API and updates the UI state accordingly.
  Future<void> _loadPosts() async {
    // Reset to loading state (used for both initial load and retry)
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final posts = await _apiService.fetchPosts();
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      // Show the error message from our service
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──
          SliverAppBar.large(
            backgroundColor: theme.colorScheme.surfaceContainerLowest,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Posts Feed',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                if (!_isLoading && _errorMessage == null)
                  Text(
                    '${_posts.length} posts loaded',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            actions: [
              // Refresh button in the app bar
              if (!_isLoading)
                IconButton(
                  onPressed: _loadPosts,
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Refresh',
                ),
              const SizedBox(width: 8),
            ],
          ),

          // ── Content ──
          if (_isLoading)
            const SliverFillRemaining(child: _LoadingState())
          else if (_errorMessage != null)
            SliverFillRemaining(
              child: ErrorStateWidget(
                message: _errorMessage!,
                onRetry: _loadPosts,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 24),
              sliver: SliverList.builder(
                itemCount: _posts.length,
                itemBuilder: (context, index) => PostCard(post: _posts[index]),
              ),
            ),
        ],
      ),
    );
  }
}

/// Skeleton loading state shown while data is being fetched.
class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator.adaptive(),
        const SizedBox(height: 16),
        Text(
          'Loading posts…',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
        ),
      ],
    );
  }
}
