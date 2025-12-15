import 'package:flutter/material.dart';

class QRCodeInputWidget extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onSubmitted;

  const QRCodeInputWidget({
    Key? key,
    required this.controller,
    required this.onSubmitted,
  }) : super(key: key);

  @override
  State<QRCodeInputWidget> createState() => _QRCodeInputWidgetState();
}

class _QRCodeInputWidgetState extends State<QRCodeInputWidget> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        FocusScope.of(context).requestFocus(_focusNode);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      decoration: InputDecoration(
        hintText: 'Scan or enter QR code',
        prefixIcon: const Icon(Icons.qr_code),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
      ),
      onSubmitted: (value) {
        if (value.isNotEmpty) {
          widget.onSubmitted(value);
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              widget.controller.clear();
              FocusScope.of(context).requestFocus(_focusNode);
            }
          });
        }
      },
    );
  }
}
