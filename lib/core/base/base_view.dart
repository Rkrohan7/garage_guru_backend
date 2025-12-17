import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'base_view_model.dart';

/// Base widget for views that use a ViewModel.
/// Automatically creates and provides the ViewModel to the widget tree.
class BaseView<T extends BaseViewModel> extends StatefulWidget {
  final T Function() viewModelBuilder;
  final Widget Function(BuildContext context, T viewModel, Widget? child)
  builder;
  final Function(T viewModel)? onViewModelReady;
  final Function(T viewModel)? onDispose;
  final bool disposeViewModel;

  const BaseView({
    super.key,
    required this.viewModelBuilder,
    required this.builder,
    this.onViewModelReady,
    this.onDispose,
    this.disposeViewModel = true,
  });

  @override
  State<BaseView<T>> createState() => _BaseViewState<T>();
}

class _BaseViewState<T extends BaseViewModel> extends State<BaseView<T>> {
  late T _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModelBuilder();
    _viewModel.init();
    widget.onViewModelReady?.call(_viewModel);
  }

  @override
  void dispose() {
    widget.onDispose?.call(_viewModel);
    if (widget.disposeViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<T>.value(
      value: _viewModel,
      child: Consumer<T>(
        builder: (context, viewModel, child) {
          return widget.builder(context, viewModel, child);
        },
      ),
    );
  }
}

/// Extension on BaseViewModel for convenient UI state handling
extension ViewModelStateExtension on BaseViewModel {
  Widget buildWhen({
    required Widget Function() onLoading,
    required Widget Function() onError,
    required Widget Function() onData,
  }) {
    if (isLoading) return onLoading();
    if (hasError) return onError();
    return onData();
  }
}
