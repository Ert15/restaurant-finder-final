import 'package:flutter/material.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/widgets/empty_view.dart';
import 'package:restaurant_finder/core/widgets/error_view.dart';
import 'package:restaurant_finder/core/widgets/loading_view.dart';

/// One widget decides which of the FOUR states to show:
/// loading, error (with Retry), empty (with an action), data.
/// Both lists in the app use it (R21).
class ListStateView extends StatelessWidget {
  const ListStateView({
    super.key,
    required this.loading,
    required this.error,
    required this.isEmpty,
    required this.emptyText,
    required this.emptyActionLabel,
    required this.onEmptyAction,
    required this.onRetry,
    required this.builder,
  });

  final bool loading;
  final ApiException? error;
  final bool isEmpty;
  final String emptyText;
  final String emptyActionLabel;
  final VoidCallback onEmptyAction;
  final VoidCallback onRetry;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final problem = error;
    if (problem != null) return ErrorView(error: problem, onRetry: onRetry);
    if (loading && isEmpty) return const LoadingView();
    if (isEmpty) {
      return EmptyView(
        text: emptyText,
        actionLabel: emptyActionLabel,
        onAction: onEmptyAction,
      );
    }
    return builder(context);
  }
}
