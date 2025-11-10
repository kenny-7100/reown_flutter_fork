import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'package:reown_appkit/modal/pages/connect_wallet_page.dart';
import 'package:reown_appkit/modal/services/magic_service/i_magic_service.dart';
import 'package:reown_appkit/modal/constants/key_constants.dart';
import 'package:reown_appkit/modal/constants/style_constants.dart';
import 'package:reown_appkit/modal/widgets/buttons/social_login_buttons_view.dart';
import 'package:reown_appkit/modal/widgets/widget_stack/i_widget_stack.dart';
import 'package:reown_appkit/modal/widgets/modal_provider.dart';
import 'package:reown_appkit/modal/widgets/lists/wallets_list.dart';
import 'package:reown_appkit/modal/widgets/value_listenable_builders/explorer_service_items_listener.dart';
import 'package:reown_appkit/modal/widgets/navigation/navbar.dart';
import 'package:reown_appkit/modal/widgets/navigation/navbar_action_button.dart';
import 'package:reown_appkit/reown_appkit.dart';

class ReownAppKitModalMainWalletsPage extends StatefulWidget {
  const ReownAppKitModalMainWalletsPage({this.onBack})
    : super(key: KeyConstants.walletListShortPageKey);

  final VoidCallback? onBack;

  @override
  State<ReownAppKitModalMainWalletsPage> createState() =>
      _AppKitModalMainWalletsPageState();
}

class _AppKitModalMainWalletsPageState
    extends State<ReownAppKitModalMainWalletsPage> {
  IMagicService get _magicService => GetIt.I<IMagicService>();
  IWidgetStack get _widgetStack => GetIt.I<IWidgetStack>();

  @override
  void initState() {
    super.initState();
    _magicService.isFarcasterEnabled.addListener(_enabledListener);
  }

  void _enabledListener() {
    setState(() {});
  }

  List<AppKitSocialOption> get _socials {
    final modalInstance = ModalProvider.of(context).instance;
    List<AppKitSocialOption> socials = List.from(
      modalInstance.featuresConfig.socials,
    )..remove(AppKitSocialOption.Email);
    return socials;
  }

  bool get _socialsEnabled => _socials.isNotEmpty;

  bool get _emailEnabled {
    final modalInstance = ModalProvider.of(context).instance;
    return modalInstance.featuresConfig.socials.contains(
      AppKitSocialOption.Email,
    );
  }

  bool get _showMainWallets {
    final modalInstance = ModalProvider.of(context).instance;
    return modalInstance.featuresConfig.showMainWallets;
  }

  @override
  void dispose() {
    _magicService.isFarcasterEnabled.removeListener(_enabledListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = ModalProvider.of(context).instance;

    final isSignIn = _emailEnabled || _socialsEnabled;
    return ModalNavbar(
      title: isSignIn ? 'Sign in' : 'Wallet Connect',
      leftAction: NavbarActionButton(
        asset: 'lib/modal/assets/icons/chevron_left.svg',
        action: () {
          service.closeModal();
          widget.onBack?.call();
        },
      ),
      divider: false,
      safeAreaLeft: true,
      safeAreaRight: true,
      safeAreaBottom: false,
      body: ExplorerServiceItemsListener(
        builder: (context, initialised, items, _) {
          if (!initialised) {
            return const WalletsList(isLoading: true, itemList: []);
          }
          if (!_showMainWallets && (_emailEnabled || _socialsEnabled)) {
            items.clear();
          }
          final itemsCount = min(kShortWalletListCount, items.length);
          final itemsToShow = items.getRange(0, itemsCount);
          return WalletsList(
            onTapWallet: (data) {
              service.selectWallet(data);
              _widgetStack.push(const ConnectWalletPage());
            },
            firstItem: Visibility(
              visible: _emailEnabled || _socialsEnabled,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0.0),
                child: Column(
                  children: [SocialLoginButtonsView(), _LoginDivider()],
                ),
              ),
            ),
            itemList: itemsToShow.toList(),
            bottomItems: [],
          );
        },
      ),
    );
  }
}

class _LoginDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeColors = ReownAppKitModalTheme.colorsOf(context);
    final themeData = ReownAppKitModalTheme.getDataOf(context);
    return Row(
      children: [
        Expanded(child: Divider(color: themeColors.grayGlass005, height: 0.0)),
        Padding(
          padding: const EdgeInsets.only(left: kPadding12, right: kPadding12),
          child: Text(
            'Or',
            style: themeData.textStyles.small400.copyWith(
              color: themeColors.foreground200,
            ),
          ),
        ),
        Expanded(child: Divider(color: themeColors.grayGlass005, height: 0.0)),
      ],
    );
  }
}