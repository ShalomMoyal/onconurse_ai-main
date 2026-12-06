import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/auth/presentation/lock_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/notes/presentation/notes_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../../features/drugs/presentation/drugs_screen.dart';

final appRouter = GoRouter(initialLocation: '/lock', routes: [
  GoRoute(path: '/lock', builder: (_, __) => const LockScreen()),
  GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
  GoRoute(path: '/chat', builder: (_, __) => const ChatScreen()),
  GoRoute(path: '/library', builder: (_, __) => const LibraryScreen()),
  GoRoute(path: '/notes', builder: (_, __) => const NotesScreen()),
  GoRoute(path: '/tasks', builder: (_, __) => const TasksScreen()),
  GoRoute(path: '/drugs', builder: (_, __) => const DrugsScreen()),
]);

