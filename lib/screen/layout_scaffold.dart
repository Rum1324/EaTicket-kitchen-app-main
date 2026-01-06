import 'dart:developer';

import 'package:eaticket_kitchen_app/provider/active_page_provider.dart';
import 'package:eaticket_kitchen_app/provider/service_data_provider.dart';
import 'package:eaticket_kitchen_app/screen/ticket_validation_screen.dart';
import 'package:eaticket_kitchen_app/widget/custom_app_bar.dart';
import 'package:eaticket_kitchen_app/screen/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LayoutScaffold extends ConsumerStatefulWidget {
  const LayoutScaffold({super.key});

  @override
  ConsumerState<LayoutScaffold> createState() => _TabsScreenState();
}

class _TabsScreenState extends ConsumerState<LayoutScaffold> {
  bool isError = false;
  String mainAppErrorMessage = '';

  void setIsError(bool error) {
    setState(() {
      isError = error;
    });
  }

  void setMainAppErrorMessage(String msg) {
    setState(() {
      mainAppErrorMessage = msg;
    });
  }

  void _selectPage(int index) {
    ref.read(activePageIndexProvider.notifier).setActivePageIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final activePageIndex = ref.watch(activePageIndexProvider);

    // Create all pages once and keep them in memory
    final List<Widget> pages = [
      TicketValidationScreen(
          setIsError: setIsError,
          setMainAppErrorMessage: setMainAppErrorMessage),
      RefreshIndicator(
        child: SettingsScreen(),
        onRefresh: () async {
          return ref
              .read(serviceDataListProvider.notifier)
              .updateServiceData(context);
        },
      ),
    ];

    // Show error state if there's an error
    if (isError) {
      return Scaffold(
        body: Center(
          child: Text(
            mainAppErrorMessage,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.onTertiary,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 15),
          child: Column(
            children: [
              const CustomAppBar(),
              Expanded(
                child: IndexedStack(
                  index: activePageIndex,
                  children: pages,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: const Color.fromRGBO(205, 213, 255, 1),
          iconSize: 40,
          selectedFontSize: 20,
          unselectedFontSize: 18,
          onTap: _selectPage,
          currentIndex: activePageIndex,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.set_meal), label: "食券使用"),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: "管理画面"),
          ],
        ),
      ),
    );
  }
}


// Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "読み込まれた食券：",
//                     style: Theme.of(context)
//                         .textTheme
//                         .headlineSmall!
//                         .copyWith(fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(
//                     height: 10,
//                   ),
//                   Text(
//                     _lastScannedCode,
//                     // "TestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTest",
//                     overflow: TextOverflow.ellipsis,
//                     style: Theme.of(context).textTheme.headlineMedium,
//                   ),
//                 ],
//               ),