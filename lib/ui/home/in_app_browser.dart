import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../admin/onboarding_links/controller/onboarding_links_controller.dart';

class InAppBrowserScreen extends StatefulWidget {
  final String url;
  final String title;

  const InAppBrowserScreen({
    super.key,
    required this.url,
    this.title = "ShowPhaze",
  });

  @override
  State<InAppBrowserScreen> createState() => _InAppBrowserScreenState();
}

class _InAppBrowserScreenState extends State<InAppBrowserScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) => NavigationDecision.navigate,
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (url) {
            setState(() {
              _isLoading = false;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: blackColor,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
                onTap: () {
                  Get.back();
                },
                child: const CustomText(
                  text: "Back to App",
                  textSize: 12,
                  textColor: whiteColor,
                  underline: true,
                )),
            CustomText(
              text: widget.title,
              textColor: whiteColor,
              textSize: 14,
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}

class GustoWebViewScreen extends StatefulWidget {
  const GustoWebViewScreen({super.key});

  @override
  State<GustoWebViewScreen> createState() => _GustoWebViewScreenState();
}

class _GustoWebViewScreenState extends State<GustoWebViewScreen> {
  WebViewController? _webViewController;
  late final OnboardingLinksController _linksController;

  @override
  void initState() {
    super.initState();
    _linksController = Get.put(OnboardingLinksController());

    // Reactively build the WebView once links finish loading
    ever(_linksController.contractorTypeLinks, (_) {
      _tryInitWebView();
    });

    // If links were already loaded (controller reused), init immediately
    if (!_linksController.isLoading.value &&
        _linksController.contractorTypeLinks.isNotEmpty) {
      _tryInitWebView();
    }
  }

  void _tryInitWebView() {
    final url = _resolveUrl();
    if (url == null || url.isEmpty) return;
    if (_webViewController != null) return; // already initialised

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) => NavigationDecision.navigate,
        ),
      )
      ..loadRequest(Uri.parse(url));

    if (mounted) {
      setState(() {
        _webViewController = controller;
      });
    }
  }

  /// Returns the onboarding link URL matching the current user's contractor
  /// type. Only `1099` and `V.C.` types are supported; returns null otherwise.
  String? _resolveUrl() {
    final contractorType =
        Get.find<Storage>().restoreUserData().contractorType ?? '';

    if (contractorType != '1099' && contractorType != 'V.C.') return null;

    final match = _linksController.contractorTypeLinks.firstWhereOrNull(
      (link) => link.contractorType == contractorType,
    );
    return match?.link;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
                onTap: () {
                  Get.back();
                },
                child: const CustomText(
                  text: "Back to App",
                  textSize: 12,
                  textColor: blackColor,
                  underline: true,
                )),
            const CustomText(
              text: "ShowPhaze",
              textColor: blackColor,
              textSize: 14,
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (_linksController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_webViewController == null) {
          return const Center(
            child: CustomText(
              text: "No onboarding link available for your contractor type.",
              textColor: blackColor,
              textSize: 14,
            ),
          );
        }

        return WebViewWidget(controller: _webViewController!);
      }),
    );
  }
}
