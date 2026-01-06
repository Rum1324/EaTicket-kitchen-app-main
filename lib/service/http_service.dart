import 'dart:developer';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:eaticket_kitchen_app/app_config.dart';
import 'package:eaticket_kitchen_app/data/mock_meals.dart';
import 'package:eaticket_kitchen_app/data/mock_service_data.dart';
import 'package:eaticket_kitchen_app/models/meal.dart';
import 'package:eaticket_kitchen_app/models/service_data.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class HTTPService {
  void showSnackBar(BuildContext context, String msg) {
    log(msg);
    if (context.mounted) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.black,
          content: Text(
            msg,
            style: const TextStyle(color: Colors.redAccent, letterSpacing: 0.5),
          ),
        ));
      });
    }
  }

  Future<List<Meal>?> fetchAvailableMenu(BuildContext context) async {
    if (AppConfig.skipFetchAvailableMenu) {
      log('fetched dummy!!!');
      return mockAvailableMeals;
    } else {
      try {
        final response = await http
            .get(Uri.parse('${AppConfig.serverAddress}/menu/available/'));
        final List<dynamic> parsedJson = jsonDecode(response.body);

        if (response.statusCode == 200) {
          return parsedJson.map((json) => Meal.fromJson(json)).toList();
        } else {
          if (context.mounted) {
            log('Status Code: ${response.statusCode.toString()}');
            log(response.body);
            showSnackBar(context, response.body);
          }
        }
      } catch (e) {
        log(e.toString());
        if (context.mounted) {
          showSnackBar(context, e.toString());
        }
      }
      return null;
    }
  }

  Future<List<ServiceData>?> fetchServiceData(BuildContext context) async {
    if (AppConfig.skipFetchAvailableMenu) {
      log('fetched dummy service data!!!');
      return mockServiceData;
    } else {
      try {
        final response = await http
            .get(Uri.parse('${AppConfig.serverAddress}/kitchen/service_data/'));
        final decodedResponse = utf8.decode(response.bodyBytes);
        // log(decodedResponse);
        final Map<String, dynamic> parsedJson = jsonDecode(decodedResponse);

        if (response.statusCode == 200) {
          final List<dynamic> serviceDataList = parsedJson["menu_items"];
          // log(serviceDataList.toString());
          return serviceDataList
              .map((json) => ServiceData.fromJson(json))
              .toList();
        } else {
          if (context.mounted) {
            log('Status Code: ${response.statusCode.toString()}');
            log(response.body);
            showSnackBar(context, response.body);
          }
        }
      } catch (e) {
        log(e.toString());
        if (context.mounted) {
          showSnackBar(context, e.toString());
        }
      }
      return null;
    }
  }

  Future<void> updateMealStockNum(
      BuildContext context, Map<String, int> updatedStockDataMap) async {
    if (AppConfig.skipFetchAvailableMenu) {
      log('updated dummy service data!!!');
      return;
    } else {
      try {
        log('Updating - ${updatedStockDataMap.keys.first} - ${updatedStockDataMap.values.first}');
        final response = await http.post(Uri.parse(
            "${AppConfig.serverAddress}/kitchen/service_data/${updatedStockDataMap.keys.first}/${updatedStockDataMap.values.first}/"));
        if (response.statusCode == 200) {
          log("Stock update successful");
        } else {
          final errorMsg = "サーバーエラー: ${response.statusCode} - ${response.body}";
          log(errorMsg);
          throw Exception(errorMsg);
        }
      } catch (e) {
        log('Stock update error: $e');
        throw Exception('在庫数の更新に失敗しました: $e');
      }
    }
  }

  Future<bool> uploadPDFToServer(BuildContext context) async {
    final dio = Dio();

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);

        String fileName = result.files.single.name;
        String filePath = file.path;

        bool proceed = true;

        if (context.mounted) {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {
              return AlertDialog(
                content: Text(
                  '$fileNameをアップロードしますか？',
                  style: TextStyle(fontSize: 22),
                ),
                actionsAlignment: MainAxisAlignment.spaceAround,
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        proceed = false;
                      },
                      child: const Text(
                        'いいえ',
                        style: TextStyle(fontSize: 18),
                      )),
                  TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        proceed = true;
                      },
                      child: const Text(
                        'はい',
                        style: TextStyle(fontSize: 18),
                      ))
                ],
              );
            },
          );
        }

        if (proceed) {
          final response =
              dio.post('${AppConfig.serverAddress}/kitchen/menu/weekly/',
                  options: Options(
                    contentType: 'multipart/form-data',
                  ),
                  data: FormData.fromMap({
                    'menu_pdf': await MultipartFile.fromFile(filePath,
                        filename: fileName,
                        contentType: DioMediaType('application', 'pdf')),
                    "type": "application/pdf"
                  }), onSendProgress: (int sent, int total) {
            log('$sent / $total');
          });
          log(response.toString());
        } else {
          log('File upload cancelled!');
        }
        return true;
      } else {
        log('No file selected or file path is null');
        if (context.mounted) {
          showSnackBar(context, 'ファイルが選択されていません');
        }
        return false;
      }
    } catch (e) {
      log('Error during file upload: $e');
      if (context.mounted) {
        showSnackBar(context, 'ファイル選択エラー: $e');
      }
      return false;
    }
  }
}
  // Future<List<Eaticket>?> fetchUserEatickets(
  //     BuildContext context, EaticketUser user) async {
  //   if (AppConfig.skipAuth) {
  //     return mockEatickets;
  //   } else {
  //     try {
  //       final userid = user.uid;
  //       final idToken = await user.getIdToken!();
  //       final response = await http.get(
  //           Uri.parse('${AppConfig.serverAddress}/eaticket/id/$userid/'),
  //           // Uri.parse('http://127.0.0.1:8000/eaticket/id/$userid'),
  //           headers: {
  //             'Accept': 'application/json',
  //             'Authorization': 'Bearer $idToken'
  //           });
  //       List<dynamic> parsedJson = jsonDecode(response.body);

  //       if (response.statusCode == 200) {
  //         List<Eaticket> eatickets =
  //             parsedJson.map((json) => Eaticket.fromJson(json)).toList();
  //         return eatickets;
  //       } else {
  //         if (context.mounted) {
  //           log('Status Code: ${response.statusCode.toString()}');
  //           log(response.body);
  //           showSnackBar(context, response.body);
  //         }
  //       }
  //     } catch (e) {
  //       log(e.toString());
  //       if (context.mounted) {
  //         showSnackBar(context, e.toString());
  //       }
  //     }
  //     return null;
  //   }
  // }
