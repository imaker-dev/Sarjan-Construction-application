import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';

class OperationGate extends StatelessWidget {
  final AccessController? access;
  final String? operation;
  final List<String>? anyOf;
  final List<String>? allOf;
  final String? permission;
  final bool Function(AccessController access)? customCheck;
  final Widget child;
  final Widget fallback;

  const OperationGate({
    super.key,
    this.access,
    this.operation,
    this.anyOf,
    this.allOf,
    this.permission,
    this.customCheck,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  bool _isAllowed(AccessController ctrl) {
    if (operation != null && !ctrl.hasOperation(operation!)) return false;
    if (anyOf != null && !ctrl.hasAnyOperation(anyOf!)) return false;
    if (allOf != null && !ctrl.hasAllOperations(allOf!)) return false;
    if (permission != null && !ctrl.hasPermission(permission!)) return false;
    if (customCheck != null && !customCheck!(ctrl)) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (access != null) {
      return _isAllowed(access!) ? child : fallback;
    }

    return BlocSelector<AuthBloc, AuthState, AccessController>(
      selector: (state) => state.access,
      builder: (context, ctrl) => _isAllowed(ctrl) ? child : fallback,
    );
  }
}
