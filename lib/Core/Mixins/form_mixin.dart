import 'package:flutter/material.dart';

/// A mixin that provides focus node management for forms.
///
/// Usage:
/// ```dart
/// class _MyFormState extends State<MyForm> with FormMixin {
///   late final FocusNode _nameFocusNode;
///   late final FocusNode _emailFocusNode;
///
///   @override
///   void initState() {
///     super.initState();
///     _nameFocusNode = createFocusNode();
///     _emailFocusNode = createFocusNode();
///   }
///
///   @override
///   Widget build(BuildContext context) {
///     return TextFormField(
///       focusNode: _nameFocusNode,
///       textInputAction: TextInputAction.next,
///       onFieldSubmitted: (_) => focusNext(_nameFocusNode),
///     );
///   }
/// }
/// ```
mixin FormMixin<T extends StatefulWidget> on State<T> {
  final List<FocusNode> _managedFocusNodes = [];

  /// Creates and registers a new [FocusNode] that will be automatically
  /// disposed when the state is disposed.
  FocusNode createFocusNode() {
    final node = FocusNode();
    _managedFocusNodes.add(node);
    return node;
  }

  /// Moves focus to the next focus node in the list.
  /// If [currentNode] is the last node, unfocuses instead.
  void focusNext(FocusNode currentNode) {
    final currentIndex = _managedFocusNodes.indexOf(currentNode);
    if (currentIndex == -1) {
      currentNode.unfocus();
      return;
    }

    if (currentIndex + 1 < _managedFocusNodes.length) {
      _managedFocusNodes[currentIndex + 1].requestFocus();
    } else {
      currentNode.unfocus();
    }
  }

  /// Moves focus to the previous focus node in the list.
  /// If [currentNode] is the first node, does nothing.
  void focusPrevious(FocusNode currentNode) {
    final currentIndex = _managedFocusNodes.indexOf(currentNode);
    if (currentIndex <= 0) return;

    _managedFocusNodes[currentIndex - 1].requestFocus();
  }

  /// Requests focus on the node at the given [index].
  void focusField(int index) {
    if (index >= 0 && index < _managedFocusNodes.length) {
      _managedFocusNodes[index].requestFocus();
    }
  }

  /// Unfocuses all managed focus nodes.
  void unfocusAll() {
    for (final node in _managedFocusNodes) {
      node.unfocus();
    }
  }

  /// Returns true if any of the managed focus nodes has focus.
  bool get hasFocus => _managedFocusNodes.any((node) => node.hasFocus);

  @override
  void dispose() {
    for (final node in _managedFocusNodes) {
      node.dispose();
    }
    _managedFocusNodes.clear();
    super.dispose();
  }
}

/// A mixin that provides both form validation and focus management.
///
/// Combines [FormMixin] capabilities with form key management.
mixin FormValidationMixin<T extends StatefulWidget> on State<T>, FormMixin<T> {
  late final GlobalKey<FormState> formKey;

  @override
  void initState() {
    super.initState();
    formKey = GlobalKey<FormState>();
  }

  /// Validates the form and returns true if valid.
  bool validateForm() {
    unfocusAll();
    return formKey.currentState?.validate() ?? false;
  }

  /// Saves the form state.
  void saveForm() {
    formKey.currentState?.save();
  }

  /// Resets the form to its initial state.
  void resetForm() {
    formKey.currentState?.reset();
  }
}
