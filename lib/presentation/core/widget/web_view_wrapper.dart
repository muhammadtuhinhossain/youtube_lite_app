import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtubu_lite/core/constants/app_color.dart';
import 'package:youtubu_lite/presentation/core/widget/full_screen_loading_overlay.dart';
class WebViewWrapper extends StatefulWidget {
  const WebViewWrapper({super.key, required this.url, required this.title});

  final String url;
  final String title;

  @override
  State<WebViewWrapper> createState() => _WebViewWrapperState();
}

class _WebViewWrapperState extends State<WebViewWrapper> {

  final ValueNotifier<bool> _isloading=ValueNotifier(false);
  late final WebViewController _controller;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) => _isloading.value,
          onPageFinished: (String url) {
            _isloading.value= false;
            _controller.runJavaScript('''
            var navBar = document.querySelector('ytm-pivot-bar-renderer');
            if(navBar) navBar.style.display = 'none';
            ''');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: _isloading,
        builder: (context, isLoading, child){
          return FullScreenLoadingOverlay(
              isLoading: isLoading,
              child: Scaffold(
                appBar: AppBar(
                  backgroundColor: AppColors.backgroundDark,
                  title: Padding(
                    padding: const EdgeInsets.only(left: 90),
                    child: Text(widget.title,
                      style: TextStyle(color: Colors.white,fontWeight: FontWeight.w600,fontSize: 20),),
                  ),
                  leading: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_ios,color: Colors.white,),
                  ),
                ),
                body: WebViewWidget(controller: _controller),
              ),
          );
        },
        );
  }
}
