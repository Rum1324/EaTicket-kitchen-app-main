import 'package:flutter/material.dart';

class TextEditingDialog extends StatefulWidget {
  const TextEditingDialog(
      {super.key, required this.title, required this.editingValue});

  final String title;
  final String editingValue;

  @override
  State<TextEditingDialog> createState() => _TextEditingDialogState();
}

class _TextEditingDialogState extends State<TextEditingDialog> {
  final controller = TextEditingController();
  final focusNode = FocusNode();
  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // TextFormFieldに初期値を代入する
    controller.text = widget.editingValue;
    focusNode.addListener(
      () {
        // フォーカスが当たったときに文字列が選択された状態にする
        if (focusNode.hasFocus) {
          controller.selection = TextSelection(
              baseOffset: 0, extentOffset: controller.text.length);
        }
      },
    );
  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            '変更を確認',
            style: TextStyle(fontSize: 18),
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          content: const Text(
            '変更を保存しますか？',
            style: TextStyle(fontSize: 22),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'いいえ',
                  style: TextStyle(fontSize: 18),
                )),
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).pop(controller.text);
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

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: TextFormField(
        style: TextStyle(fontSize: 35),
        // textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        autofocus: true,
        focusNode: focusNode,
        controller: controller,
        onFieldSubmitted: (value) {
          Navigator.of(context).pop(controller.text);
        },
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
            onPressed: () {
              Navigator.pop(context, null);
            },
            child: Text(
              'キャンセル',
              style: TextStyle(fontSize: 15),
            )),
        TextButton(
            onPressed: () {
              // Navigator.of(context).pop(controller.text);
              _showConfirmationDialog();
            },
            child: const Text(
              '完了',
              style: TextStyle(fontSize: 20),
            ))
      ],
    );
  }
}
