import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/prediction_selection.dart';

final selectionProvider =
    NotifierProvider<SelectionController, List<PredictionSelection>>(
      SelectionController.new,
    );

class SelectionController extends Notifier<List<PredictionSelection>> {
  @override
  List<PredictionSelection> build() => [];
  void select(PredictionSelection selection) {
    final alreadySelected = state.any(
      (s) =>
          s.matchId == selection.matchId &&
          s.market == selection.market &&
          s.selection == selection.selection,
    );
    if (alreadySelected) {
      remove(selection.matchId);
      return;
    }
    state = [...state.where((s) => s.matchId != selection.matchId), selection];
  }

  void remove(String matchId) {
    state = state.where((s) => s.matchId != matchId).toList();
  }

  void clear() {
    state = [];
  }
}
