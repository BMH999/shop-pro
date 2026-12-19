import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_datasource.dart';
import '../models/task_model.dart';

/// Concrete implementation of [TaskRepository] backed by [TaskRemoteDataSource].
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({required TaskRemoteDataSource remoteDataSource})
      : this._(remoteDataSource);

  TaskRepositoryImpl._(this._remoteDataSource);

  final TaskRemoteDataSource _remoteDataSource;

  @override
  Future<List<TaskEntity>> getTasks() => _remoteDataSource.getTasks();

  @override
  Future<TaskEntity> getTaskById(String id) => _remoteDataSource.getTaskById(id);

  @override
  Future<TaskEntity> createTask(CreateTaskParams params) =>
      _remoteDataSource.createTask(params);

  @override
  Future<TaskEntity> updateTask(TaskEntity task) =>
      _remoteDataSource.updateTask(TaskModel.fromEntity(task));

  @override
  Future<TaskEntity> patchTaskStatus({
    required String id,
    required TaskStatus status,
  }) =>
      _remoteDataSource.patchTaskStatus(id: id, status: status);

  @override
  Future<void> deleteTask(String id) => _remoteDataSource.deleteTask(id);
}
