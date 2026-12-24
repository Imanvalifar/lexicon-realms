import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/word_item.dart';
import '../../domain/usecases/load_curriculum.dart';

enum CurriculumStatus { initial, loading, ready, failure }

class CurriculumState extends Equatable {
  const CurriculumState({
    required this.status,
    this.bundle,
    this.errorMessage,
  });

  const CurriculumState.initial() : this(status: CurriculumStatus.initial);

  final CurriculumStatus status;
  final CurriculumBundle? bundle;
  final String? errorMessage;

  CurriculumState copyWith({
    CurriculumStatus? status,
    CurriculumBundle? bundle,
    String? errorMessage,
  }) {
    return CurriculumState(
      status: status ?? this.status,
      bundle: bundle ?? this.bundle,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, bundle, errorMessage];
}

class CurriculumCubit extends Cubit<CurriculumState> {
  CurriculumCubit(this._loadCurriculum) : super(const CurriculumState.initial());

  final LoadCurriculumUseCase _loadCurriculum;

  Future<void> load() async {
    if (state.bundle != null || state.status == CurriculumStatus.loading) return;
    emit(state.copyWith(status: CurriculumStatus.loading));
    final result = await _loadCurriculum();
    result.fold(
      onSuccess: (bundle) => emit(CurriculumState(status: CurriculumStatus.ready, bundle: bundle)),
      onFailure: (failure) => emit(CurriculumState(
        status: CurriculumStatus.failure,
        errorMessage: failure.message,
      )),
    );
  }

  Map<String, WordItem> wordByIdMap() {
    final words = state.bundle?.words ?? const <WordItem>[];
    return {for (final w in words) w.id: w};
  }
}
