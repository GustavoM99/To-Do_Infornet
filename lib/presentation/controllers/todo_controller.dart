import 'package:get/get.dart';
import '../../data/models/todo_model.dart';
import '../../domain/entities/todo_entity.dart';
import '../../domain/usecases/get_todos_usecase.dart';

class TodoController extends GetxController {
  final GetTodosUseCase getTodosUseCase;

  TodoController({required this.getTodosUseCase});

  final RxList<TodoEntity> todos = <TodoEntity>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOffline = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadTodos();
  }

  Future<void> loadTodos() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await getTodosUseCase();

    result.fold(
      (failure) {
        errorMessage.value = failure.message;
        if (failure.message.contains('Nenhum dado em cache')) {
          isOffline.value = true;
        }
      },
      (todoList) {
        todos.value = todoList;
        isOffline.value = false;
      },
    );

    isLoading.value = false;
  }

  Future<void> refreshTodos() async {
    await loadTodos();
  }

  void toggleTodoStatus(int index) {
    final todo = todos[index];
    final updatedTodo = TodoModel(
      id: todo.id,
      title: todo.title,
      completed: !todo.completed,
    );
    todos[index] = updatedTodo;
  }
}

