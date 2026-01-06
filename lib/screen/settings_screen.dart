import 'dart:developer';
import 'dart:io';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:eaticket_kitchen_app/models/service_data.dart';
import 'package:eaticket_kitchen_app/provider/service_data_provider.dart';
import 'package:eaticket_kitchen_app/theme/colors.dart';
import 'package:eaticket_kitchen_app/widget/editable_text_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eaticket_kitchen_app/service/http_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:data_table_2/data_table_2.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Start polling when the screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(serviceDataListProvider.notifier).startPolling(context);
    });
  }

  @override
  void dispose() {
    // Stop polling when the screen is disposed
    ref.read(serviceDataListProvider.notifier).stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<ServiceData>? serviceDataList =
        ref.watch(serviceDataListProvider);
    if (serviceDataList == null) {
      return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 200),
            child: Text('データの読み込み時にエラーが起こりました。'),
          ));
    } else if (serviceDataList.isEmpty) {
      ref.watch(serviceDataListProvider.notifier).updateServiceData(context);
      return const Center(child: CircularProgressIndicator());
    } else {
      return ServiceDataTableView(
        ref: ref,
        serviceDataList: serviceDataList,
      );
    }
  }
}

class ServiceDataTableView extends StatefulWidget {
  ServiceDataTableView(
      {super.key, required this.ref, required this.serviceDataList});
  final WidgetRef ref;
  final List<ServiceData> serviceDataList;
  final httpService = HTTPService();

  DataColumn2 _getDataColumn(String label) {
    return DataColumn2(
        label: AutoSizeText(
          label,
          maxFontSize: 28,
          maxLines: 1,
          softWrap: true,
          // style: TextStyle(fontSize: 25),
        ),
        headingRowAlignment: MainAxisAlignment.center);
  }

  @override
  State<ServiceDataTableView> createState() => _ServiceDataTableViewState();
}

class _ServiceDataTableViewState extends State<ServiceDataTableView> {
  final List<DataRow> dataRowList = [];

  static Future<String?> showEditingDialog(
      BuildContext context, String title, String editingValue) async {
    return showDialog(
      context: context,
      builder: (context) =>
          TextEditingDialog(title: title, editingValue: editingValue),
    );
  }

  Future<void> _editStockNumber(int index) async {
    final newAmount = await showEditingDialog(
        context,
        '${widget.serviceDataList[index].mealName}の在庫数を設定',
        widget.serviceDataList[index].stockNum.toString());
    if (newAmount != null) {
      try {
        final newStockNum = int.parse(newAmount);
        setState(() {
          widget.serviceDataList[index].stockNum = newStockNum;
        });
        
        log('Updating stock number to: $newAmount for ${widget.serviceDataList[index].mealName} (${widget.serviceDataList[index].ticketType})');
        
        // Update server using ticketType (English identifier)
        if (context.mounted) {
          await widget.httpService.updateMealStockNum(context, {
            widget.serviceDataList[index].ticketType: newStockNum
          });
        }
        
        log('Stock number successfully updated on server');
      } catch (e) {
        log('Error updating stock number: $e');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('在庫数の更新に失敗しました: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      child: SizedBox(
        height: MediaQuery.of(context).size.height - 240,
        // width: MediaQuery.of(context).size.width - 170,
        child: Column(
          children: [
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                    child: Text('在庫',
                        style: Theme.of(context).textTheme.headlineLarge)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // SizedBox(
                    //   height: 60,
                    //   child: ElevatedButton.icon(
                    //       label: Text(
                    //         '情報を更新',
                    //         style: TextStyle(fontSize: 30),
                    //       ),
                    //       onPressed: () => widget.ref
                    //           .read(serviceDataListProvider.notifier)
                    //           .updateServiceData(context),
                    //       icon: Icon(
                    //         Icons.refresh,
                    //         size: 40,
                    //       )),
                    // ),
                    // SizedBox(height: 10),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                          onPressed: () async {
                            log('Menu upload function called');
                            final proceeding = await widget.httpService
                                .uploadPDFToServer(context);
                            if (context.mounted && proceeding) {
                              log("after await; message");
                              showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) {
                                    return AlertDialog(
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: Text("OK"))
                                      ],
                                      content: Text(
                                        "アップロード完了",
                                        style: TextStyle(fontSize: 27),
                                      ),
                                    );
                                  });
                            }
                          },
                          child: Text(
                            'メニューPDFをアップロード',
                            style: TextStyle(fontSize: 20),
                          )),
                    ),
                  ],
                )
              ],
            ),
            SizedBox(height: 20),
            Expanded(
                child: Container(
              decoration: BoxDecoration(border: Border.all(width: 1)),
              child: DataTable2(
                isVerticalScrollBarVisible: true,
                border: TableBorder.all(),
                headingTextStyle: Theme.of(context).textTheme.headlineMedium,
                headingRowHeight: 100,
                headingRowDecoration:
                    BoxDecoration(color: kDataTableHeadingColor),
                dataRowHeight: 70,
                columns: [
                  widget._getDataColumn('メニュー'),
                  widget._getDataColumn('在庫数'),
                  widget._getDataColumn('中学生予約'),
                  widget._getDataColumn('高校生予約'),
                  widget._getDataColumn('AI 売り上げ予想'),
                ],
                // rows: getDataRow(),
                rows: List<DataRow>.generate(
                  widget.serviceDataList.length,
                  (index) => DataRow(
                      color: WidgetStateProperty.all(kDataTableRowColor),
                      cells: [
                        DataCell(
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              widget.serviceDataList[index].mealName,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 23),
                            ),
                          ),
                        ),
                        DataCell(
                          InkWell(
                            onTap: () => _editStockNumber(index),
                            onLongPress: kIsWeb || Platform.isAndroid || Platform.isIOS
                                ? () => _editStockNumber(index)
                                : null,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Align(
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      widget.serviceDataList[index].stockNum.toString(),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.edit,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              widget.serviceDataList[index].reservationJr
                                  .toString(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        DataCell(
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              widget.serviceDataList[index].reservationSr
                                  .toString(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        DataCell(
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              widget.serviceDataList[index].predictedSales
                                  .toString(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ]),
                ),
              ),
            ))
          ],
        ),
      ),
    );
  }
}

// RefreshIndicator(
//         onRefresh: () => httpService.fetchAvailableMenu(context),
//         child: SingleChildScrollView(
