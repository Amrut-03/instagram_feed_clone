import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/feed/data/datasources/mock_post_data_source.dart';
import 'features/feed/data/repositories/post_repository_impl.dart';
import 'features/feed/domain/usecases/get_posts.dart';
import 'features/feed/presentation/bloc/feed_bloc.dart';
import 'features/feed/presentation/pages/feed_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Dependency injection wired at the top level.
    final dataSource = MockPostDataSource();
    final repository = PostRepositoryImpl(dataSource: dataSource);
    final getPosts = GetPosts(repository);

    return MaterialApp(
      title: 'Instagram Feed',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: BlocProvider(
        create: (_) => FeedBloc(getPosts: getPosts),
        child: const FeedPage(),
      ),
    );
  }
}
