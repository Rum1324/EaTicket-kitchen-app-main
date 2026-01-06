import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:eaticket_kitchen_app/app_config.dart';
import 'package:http/http.dart' as http;
import 'package:eaticket_kitchen_app/models/response_schema.dart';
import 'package:eaticket_kitchen_app/service/keyboard_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_config/flutter_config.dart';
import 'package:just_audio/just_audio.dart' as audio;

class TicketValidationScreen extends StatefulWidget {
  const TicketValidationScreen(
      {super.key,
      required this.setIsError,
      required this.setMainAppErrorMessage});

  final Function setIsError;
  final Function setMainAppErrorMessage;

  @override
  State<TicketValidationScreen> createState() => _TicketValidationScreenState();
}

class _TicketValidationScreenState extends State<TicketValidationScreen> {
  final KeyboardService _keyboardService = KeyboardService();
  final player = audio.AudioPlayer();
  final TextEditingController _debugController = TextEditingController();
  final FocusNode _debugFocusNode = FocusNode();

  final activePageIndex = 0;
  var displayTextColor = Colors.black;
  final ScrollController scrollController = ScrollController();

  String currentScannedCode = "";
  late Row currentScannedCodeRow;
  Map<String, String> displayValidationResponse = {};
  final logList = <Row>[];

  void _onValidation(bool success) async {
    if (player.playing) {
      await player.stop();
    }
    if (success) {
      await player.setAsset('assets/SFX/ok.mp3');
    } else {
      await player.setAsset('assets/SFX/error.mp3');
    }
    try {} catch (e) {
      log(e.toString());
    }
    await player.play();
    await player.stop();
  }

  String _getCurrentTimestamp() {
    final now = DateTime.now();

    // Format with padding to ensure two digits
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');

    return '$hour:$minute:$second';
  }

  void _addNewLog(String input) async {
    final ValidationResponseSchema response = await _validateTicket(input);
    displayValidationResponse = {
      "mealDisplay": response.mealDisplay,
      "msg": response.msg
    };
    if (mounted) {
      displayTextColor = response.code == 200
          ? Theme.of(context).colorScheme.onSurface
          : const Color.fromRGBO(216, 83, 66, 1.0);
      currentScannedCodeRow = Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            flex: 8,
            child: Text(
              response.timestamp,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium!
                  .copyWith(color: displayTextColor),
            ),
          ),
          Expanded(
              flex: 10,
              child: AutoSizeText(
                response.meal,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium!
                    .copyWith(color: displayTextColor),
                maxLines: 1,
                softWrap: true,
              )),
          const SizedBox(
            width: 100,
          ),
          Expanded(
              flex: 20,
              child: Center(
                child: AutoSizeText(
                  response.msg,
                  maxLines: 1,
                  softWrap: true,
                  textAlign: TextAlign.start,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium!
                      .copyWith(color: displayTextColor),
                ),
              ))
        ],
      );
      setState(() {
        logList.add(currentScannedCodeRow);
      });
      if (logList.length > 5) {
        scrollController.animateTo(
            scrollController.position.maxScrollExtent + 50,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut);
      }
    }
  }

  Future<ValidationResponseSchema> _validateTicket(String qrcode) async {
    final url = Uri.parse(
        "${AppConfig.serverAddress}/eaticket/validate/${qrcode.trim()}/");
    try {
      final response = await http.get(url);
      final decodedResponse = utf8.decode(response.bodyBytes);
      final Map<String, dynamic> responseData = jsonDecode(decodedResponse);
      if (response.statusCode >= 500) {
        _onValidation(false);
        setState(() {
          widget.setIsError(true);
          widget.setMainAppErrorMessage('''サーバーとの接続に失敗しました。インターネット接続をご確認いただき、
              しばらくしてから再度お試しください。\n 
              それでも問題が解決しない場合は、
              お手数ですがxiaolinstechclub@gmail.comまでお問い合わせください。''');
        });
      }

      log(responseData.toString());

      if (response.statusCode == 200) {
        _onValidation(true);
        log(response.toString());
        return ValidationResponseSchema(
            code: response.statusCode,
            timestamp: _getCurrentTimestamp(),
            meal: responseData["data"]["ticket_type"],
            mealDisplay: responseData["data"]["ticket_type"],
            msg: responseData['message']);
      }
      if (response.statusCode == 400) {
        // ticket already used
        _onValidation(false);
        log(response.statusCode.toString());
        log(response.toString());
        return ValidationResponseSchema(
            code: response.statusCode,
            timestamp: _getCurrentTimestamp(),
            meal: responseData["data"]["ticket_type"],
            mealDisplay: responseData["data"]["ticket_type_ja"],
            msg: responseData['message']);
      } else if (response.statusCode == 404) {
        // ticket not found or user not found
        _onValidation(false);
        log(response.statusCode.toString());
        log(response.toString());
        return ValidationResponseSchema(
            code: response.statusCode,
            timestamp: _getCurrentTimestamp(),
            meal: "該当なし",
            mealDisplay: "該当なし",
            msg: responseData['message']);
      } else if (response.statusCode == 500) {
        // internal server error
        log(response.toString());
        return ValidationResponseSchema(
            code: response.statusCode,
            timestamp: _getCurrentTimestamp(),
            meal: "該当なし",
            mealDisplay: "該当なし",
            msg: responseData['message']);
      } else {
        _onValidation(false);
        log(response.statusCode.toString());
        log(response.body.toString());
        return ValidationResponseSchema(
            code: response.statusCode,
            timestamp: _getCurrentTimestamp(),
            meal: responseData['result'],
            mealDisplay: responseData['result'],
            msg: responseData['msg']);
      }
    } catch (error) {
      // _onValidation(false);
      log(error.toString());
      _onValidation(false);
      // setState(() {
      // widget.setIsError(true);
      // widget.setMainAppErrorMessage(error.toString());
      // });
      return ValidationResponseSchema(
          code: 500,
          meal: '不明なエラー',
          mealDisplay: '不明なエラー',
          timestamp: _getCurrentTimestamp(),
          msg: error.toString());
    }

    // finalResponse = DefaultResponseSchema(code: response.statusCode, result: result, msg: msg)

    // return response;
  }

  @override
  void initState() {
    super.initState();
    if (!AppConfig.enableDebug) {
      _keyboardService.inputStream.listen((String input) {
        // Only process keyboard input if debug field is NOT focused
        // if (!AppConfig.enableDebug || !_debugFocusNode.hasFocus) {
        setState(() {
          currentScannedCode = input;
          _addNewLog(input);
        });
        // }
      });
    }

    _onValidation(true);
  }

  @override
  void dispose() {
    super.dispose();
    _keyboardService.dispose();
    _debugController.dispose();
    _debugFocusNode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return mainValidationCard(context);
  }

  Card mainValidationCard(BuildContext context) {
    return Card(
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 160,
            decoration:
                const BoxDecoration(color: Color.fromRGBO(205, 213, 255, 1)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 60),
              child: displayValidationResponse.isNotEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AutoSizeText(
                          currentScannedCode,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 20,
                              color: Theme.of(context).colorScheme.surface,
                              fontWeight: FontWeight.bold),
                          maxLines: 1,
                          softWrap: true,
                        ),
                        AutoSizeText(
                          "${displayValidationResponse['mealDisplay']!}  ${displayValidationResponse['msg']!}",
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: displayTextColor,
                          ),
                          maxLines: 1,
                          softWrap: true,
                        ),
                      ],
                    )
                  : const Center(
                      child: Text(
                        '食券をスキャンして開始',
                        style: TextStyle(
                            fontSize: 45, fontWeight: FontWeight.bold),
                      ),
                    ),
            ),
          ),
          Expanded(
            child: Container(
              // height: MediaQuery.of(context).size.height - 400,
              decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .shadow
                      .withValues(alpha: 0.1)),
              child: logListView(),
            ),
          ),
          if (AppConfig.enableDebug)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _debugController,
                focusNode: _debugFocusNode,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Debug: Enter ticket code',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    debugPrint('submitted value: $value');
                    setState(() {
                      currentScannedCode = value;
                      _addNewLog(value);
                    });
                    _debugController.clear();
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget? logListView() {
    if (logList.isEmpty) {
      return null;
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              reverse: true,
              itemCount: logList.length,
              itemBuilder: (context, index) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 15),
                    child: logList[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
