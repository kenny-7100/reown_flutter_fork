import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'package:reown_appkit/modal/theme/public/appkit_modal_theme.dart';
import 'package:reown_appkit/modal/widgets/toast/toast_presenter.dart';
import 'package:reown_appkit/modal/widgets/widget_stack/i_widget_stack.dart';
import 'package:reown_appkit/modal/widgets/widget_stack/transition_container.dart';
import 'package:reown_appkit/modal/widgets/miscellaneous/content_loading.dart';
import 'package:reown_appkit/modal/widgets/miscellaneous/responsive_container.dart';

class ModalContainer extends StatefulWidget {
  const ModalContainer({super.key, this.startWidget});

  final Widget? startWidget;

  @override
  State<ModalContainer> createState() => _ModalContainerState();
}

class _ModalContainerState extends State<ModalContainer> {
  IWidgetStack get _widgetStack => GetIt.I<IWidgetStack>();
  bool _initialized = false;
  Widget? _currentScreen;

  @override
  void initState() {
    super.initState();
    _widgetStack.addListener(_widgetStackUpdated);

    if (widget.startWidget != null) {
      _widgetStack.push(widget.startWidget!, renderScreen: true);
    } else {
      _widgetStack.addDefault();
    }

    _initialize();
  }

  @override
  void dispose() {
    _widgetStack.removeListener(_widgetStackUpdated);
    super.dispose();
  }

  void _initialize() => setState(() => _initialized = true);

  void _widgetStackUpdated() {
    //
    try {
      _currentScreen = _widgetStack.getCurrent();
    } catch (_) {}
    setState(() {});
  }

  bool get _isLoading => !_initialized || _currentScreen == null;

  @override
  Widget build(BuildContext context) {
    final themeColors = ReownAppKitModalTheme.colorsOf(context);
    final radiuses = ReownAppKitModalTheme.radiusesOf(context);
    final maxRadius = 24.0;
    final innerContainerBorderRadius = BorderRadius.all(Radius.circular(maxRadius));

    return ResponsiveContainer(
      child: Padding(
        padding: const EdgeInsets.only(
          left: 24.0,
          right: 24.0,
          bottom: 24.0,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Color(0xff1f1f1f), width: 1),
            borderRadius: innerContainerBorderRadius,
            color: themeColors.background125,
          ),
          child: ClipRRect(
            borderRadius: innerContainerBorderRadius,
            child: Stack(
              children: [
                TransitionContainer(
                  child: _isLoading ? const ContentLoading() : _currentScreen!,
                ),
                const ToastPresenter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
