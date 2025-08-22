import 'package:coinkeeper/core/database/providers.dart';
import 'package:coinkeeper/core/error/failure.dart';
import 'package:coinkeeper/core/usecase/usecase.dart';
import 'package:coinkeeper/features/categories/data/repositories/category_repository_impl.dart';
import 'package:coinkeeper/features/categories/domain/entities/category.dart';
import 'package:coinkeeper/features/categories/domain/repositories/category_repository.dart';
import 'package:coinkeeper/features/categories/domain/usecases/add_category_usecase.dart';
import 'package:coinkeeper/features/categories/domain/usecases/delete_category_usecase.dart';
import 'package:coinkeeper/features/categories/domain/usecases/reorder_categories_usecase.dart';
import 'package:coinkeeper/features/categories/domain/usecases/update_category_usecase.dart';
import 'package:coinkeeper/features/categories/domain/usecases/watch_categories_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

class CategoryState {
  const CategoryState({
    required this.loading,
    required this.items,
    required this.error,
  });

  factory CategoryState.initial() => const CategoryState(
    loading: true,
    items: <CategoryEntity>[],
    error: None(),
  );

  final bool loading;
  final List<CategoryEntity> items;
  final Option<Failure> error;

  CategoryState copyWith({
    bool? loading,
    List<CategoryEntity>? items,
    Option<Failure>? error,
  }) {
    return CategoryState(
      loading: loading ?? this.loading,
      items: items ?? this.items,
      error: error ?? this.error,
    );
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final dao = ref.watch(categoryDaoProvider);
  return CategoryRepositoryImpl(dao);
});

final watchCategoriesUseCaseProvider = Provider((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return WatchCategoriesUseCase(repo);
});

final addCategoryUseCaseProvider = Provider((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return AddCategoryUseCase(repo);
});

final updateCategoryUseCaseProvider = Provider((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return UpdateCategoryUseCase(repo);
});

final deleteCategoryUseCaseProvider = Provider((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return DeleteCategoryUseCase(repo);
});

final reorderCategoriesUseCaseProvider = Provider((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return ReorderCategoriesUseCase(repo);
});

final categoryNotifierProvider =
    StateNotifierProvider<CategoryNotifier, CategoryState>((ref) {
      final watch = ref.watch(watchCategoriesUseCaseProvider);
      final add = ref.watch(addCategoryUseCaseProvider);
      final update = ref.watch(updateCategoryUseCaseProvider);
      final del = ref.watch(deleteCategoryUseCaseProvider);
      final reorder = ref.watch(reorderCategoriesUseCaseProvider);
      return CategoryNotifierWithReorder(watch, add, update, del, reorder)
        ..subscribe();
    });

class CategoryNotifier extends StateNotifier<CategoryState> {
  CategoryNotifier(this._watch, this._add, this._update, this._delete)
    : super(CategoryState.initial());

  final WatchCategoriesUseCase _watch;
  final AddCategoryUseCase _add;
  final UpdateCategoryUseCase _update;
  final DeleteCategoryUseCase _delete;

  Future<void> subscribe() async {
    final streamEither = await _watch(const NoParams());
    streamEither.match(
      (l) => state = state.copyWith(loading: false, error: Some(l)),
      (stream) async {
        await for (final either in stream) {
          either.match(
            (l) => state = state.copyWith(loading: false, error: Some(l)),
            (items) => state = state.copyWith(
              loading: false,
              error: const None(),
              items: items,
            ),
          );
        }
      },
    );
  }

  Future<Option<Failure>> add({
    required String name,
    required int iconCode,
    required int colorValue,
  }) async {
    final res = await _add(
      AddCategoryParams(name: name, iconCode: iconCode, colorValue: colorValue),
    );
    return res.match((l) => Some(l), (_) => const None());
  }

  Future<Option<Failure>> update({
    required int id,
    required String name,
    required int iconCode,
    required int colorValue,
  }) async {
    final res = await _update(
      UpdateCategoryParams(
        id: id,
        name: name,
        iconCode: iconCode,
        colorValue: colorValue,
      ),
    );
    return res.match((l) => Some(l), (_) => const None());
  }

  Future<Option<Failure>> delete(int id) async {
    final res = await _delete(id);
    return res.match((l) => Some(l), (_) => const None());
  }
}

class CategoryNotifierWithReorder extends CategoryNotifier {
  CategoryNotifierWithReorder(
    super.watch,
    super.add,
    super.update,
    super.del,
    this._reorder,
  );

  final ReorderCategoriesUseCase _reorder;

  Future<Option<Failure>> reorderByIds(List<int> orderedIds) async {
    final res = await _reorder(orderedIds);
    return res.match((l) => Some(l), (_) => const None());
  }
}
