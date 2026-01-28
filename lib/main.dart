import 'package:flutter/foundation.dart' hide Summary;
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart';
import 'models/summary.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wikipedia Reader',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        textTheme: const TextTheme(
          displaySmall: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
          bodyLarge: TextStyle(fontSize: 16, height: 1.6),
        ),
      ),
      home: const ArticleView(),
    );
  }
}

class ArticleModel {
  Future<Summary> getRandomArticleSummary() async {
    final url = Uri.https(
      'en.wikipedia.org',
      '/api/rest_v1/page/random/summary',
    );
    final response = await get(url);

    if (response.statusCode != 200) {
      throw const HttpException('Failed to fetch article');
    }

    return Summary.fromJson(jsonDecode(response.body));
  }
}

class ArticleViewModel extends ChangeNotifier {
  final ArticleModel model;
  Summary? summary;
  String? errorMessage;
  bool loading = false;

  ArticleViewModel(this.model) {
    getRandomArticleSummary();
  }

  Future<void> getRandomArticleSummary() async {
    debugPrint('Fetching random article...');
    loading = true;
    notifyListeners();

    try {
      summary = await model.getRandomArticleSummary();
      debugPrint('Successfully fetched article: ${summary?.titles.normalized}');
      errorMessage = null;
    } on HttpException catch (error) {
      debugPrint('HttpException: ${error.message}');
      errorMessage = error.message;
      summary = null;
    } catch (e) {
      debugPrint('Unexpected error: $e');
      errorMessage = 'An unexpected error occurred: $e';
      summary = null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

class ArticleView extends StatefulWidget {
  const ArticleView({super.key});

  @override
  State<ArticleView> createState() => _ArticleViewState();
}

class _ArticleViewState extends State<ArticleView> {
  final viewModel = ArticleViewModel(ArticleModel());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wikipedia Reader'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surface.withAlpha(200),
            ],
          ),
        ),
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, child) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: switch ((
                viewModel.loading,
                viewModel.summary,
                viewModel.errorMessage,
              )) {
                (true, _, _) => const Center(
                  key: ValueKey('loading'),
                  child: CircularProgressIndicator(),
                ),
                (false, _, String message) => Center(
                  key: const ValueKey('error'),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(height: 16),
                        Text(message, textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: viewModel.getRandomArticleSummary,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                ),
                (false, null, null) => const Center(
                  key: ValueKey('empty'),
                  child: Text('Click the button below to start'),
                ),
                (false, Summary summary, null) => RefreshIndicator(
                  onRefresh: viewModel.getRandomArticleSummary,
                  child: ArticlePage(
                    key: ValueKey(summary.pageid),
                    summary: summary,
                    nextArticleCallback: viewModel.getRandomArticleSummary,
                  ),
                ),
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: viewModel.loading ? null : viewModel.getRandomArticleSummary,
        icon: const Icon(Icons.shuffle),
        label: const Text('Random Article'),
      ),
    );
  }
}

class ArticlePage extends StatelessWidget {
  const ArticlePage({
    super.key,
    required this.summary,
    required this.nextArticleCallback,
  });

  final Summary summary;
  final VoidCallback nextArticleCallback;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
        bottom: 100,
        left: 16,
        right: 16,
      ),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (summary.originalImage != null)
              Image.network(
                summary.originalImage!.source,
                height: 300,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 300,
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.titles.normalized,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  if (summary.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      summary.description!,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurfaceVariant.withOpacity(0.8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(),
                  ),
                  Text(
                    summary.extract,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: nextArticleCallback,
                      icon: const Icon(Icons.shuffle),
                      label: const Text('Next Random Article'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
