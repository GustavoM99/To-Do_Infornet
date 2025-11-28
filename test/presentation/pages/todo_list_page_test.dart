import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:to_do_infornet/domain/entities/todo_entity.dart';
import 'package:to_do_infornet/domain/usecases/get_todos_usecase.dart';
import 'package:to_do_infornet/presentation/controllers/todo_controller.dart';
import 'package:to_do_infornet/presentation/pages/todo_list_page.dart';

import 'todo_list_page_test.mocks.dart';

@GenerateMocks([GetTodosUseCase])
void main() {
  late MockGetTodosUseCase mockGetTodosUseCase;

  setUp(() {
    mockGetTodosUseCase = MockGetTodosUseCase();
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  const testTodos = [
    TodoEntity(id: 1, title: 'Test Todo 1', completed: false),
    TodoEntity(id: 2, title: 'Test Todo 2', completed: true),
  ];

  Widget createWidgetUnderTest() {
    return GetMaterialApp(
      home: const TodoListPage(),
      initialBinding: BindingsBuilder(() {
        Get.put<TodoController>(
          TodoController(getTodosUseCase: mockGetTodosUseCase),
        );
      }),
    );
  }

  testWidgets('should display loading indicator when loading',
      (WidgetTester tester) async {
    when(mockGetTodosUseCase.call())
        .thenAnswer((_) async => const Right(testTodos));

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('should display list of todos when loaded successfully',
      (WidgetTester tester) async {
    when(mockGetTodosUseCase.call())
        .thenAnswer((_) async => const Right(testTodos));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('Test Todo 1'), findsOneWidget);
    expect(find.text('Test Todo 2'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(2));
  });

  testWidgets('should display floating action button',
      (WidgetTester tester) async {
    when(mockGetTodosUseCase.call())
        .thenAnswer((_) async => const Right(testTodos));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}

