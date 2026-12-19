import 'package:bloc_test/bloc_test.dart';
import 'package:crud_api_integration/core/config/api_config.dart';
import 'package:crud_api_integration/core/error/api_exception.dart';
import 'package:crud_api_integration/core/theme/app_theme.dart';
import 'package:crud_api_integration/features/tasks/domain/entities/task_entity.dart';
import 'package:crud_api_integration/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:crud_api_integration/features/tasks/presentation/bloc/task_event.dart';
import 'package:crud_api_integration/features/tasks/presentation/bloc/task_state.dart';
import 'package:crud_api_integration/features/tasks/presentation/pages/task_list_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTaskBloc extends MockBloc<TaskEvent, TaskState> implements TaskBloc {}

class MockApiConfig extends Mock implements ApiConfig {}

void main() {
  late MockTaskBloc mockBloc;
  late MockApiConfig mockApiConfig;

  setUp(() {
    mockBloc = MockTaskBloc();
    mockApiConfig = MockApiConfig();
    when(() => mockApiConfig.endpointUrl)
        .thenReturn('https://demo.free.beeceptor.com/api/tasks');
  });

  Widget buildSubject() {
    return MaterialApp(
      theme: AppTheme.light,
      home: BlocProvider<TaskBloc>.value(
        value: mockBloc,
        child: TaskListPage(apiConfig: mockApiConfig),
      ),
    );
  }

  testWidgets('renders CircularProgressIndicator while loading', (tester) async {
    when(() => mockBloc.state)
        .thenReturn(const TaskState(status: TaskListStatus.loading));

    await tester.pumpWidget(buildSubject());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders tasks and summary counts when loaded', (tester) async {
    const task = TaskEntity(
      id: '101',
      title: 'Prepare senior interview demo',
      description: 'Verify Beeceptor CRUD endpoints',
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
      assignee: 'Engineer',
    );

    when(() => mockBloc.state).thenReturn(
      const TaskState(
        status: TaskListStatus.loaded,
        tasks: [task],
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('Prepare senior interview demo'), findsOneWidget);
    expect(find.text('Engineer'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);
    expect(find.text('New Task'), findsOneWidget);
  });

  testWidgets('shows Beeceptor configuration CTA on endpointNotConfigured error',
      (tester) async {
    when(() => mockBloc.state).thenReturn(
      const TaskState(
        status: TaskListStatus.failure,
        errorMessage: 'Endpoint not configured yet.',
        errorType: ApiErrorType.endpointNotConfigured,
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('Configure Beeceptor CRUD API'), findsOneWidget);
    expect(find.text('Configure API URL'), findsOneWidget);
  });
}
