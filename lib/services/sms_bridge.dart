import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'message_service.dart';

class SmsBridge {
  SmsBridge(this._messageService);

  final MessageService _messageService;
  static const _channel =
      MethodChannel('expense_tracker_flutter_app/sms_bridge');

  Future<void> startListening() async {
    _channel.setMethodCallHandler(_handleIncomingCall);
    await _requestSmsPermission();
  }

  Future<void> _requestSmsPermission() async {
    try {
      await _channel.invokeMethod('requestSmsPermission');
    } catch (err) {
      debugPrint('SMS permission request skipped: $err');
    }
  }

  Future<void> _handleIncomingCall(MethodCall call) async {
    if (call.method != 'onSmsReceived') {
      return;
    }

    final message = _extractMessage(call.arguments);
    if (message != null && message.isNotEmpty) {
      await _messageService.sendIncomingMessage(message);
    }
  }

  String? _extractMessage(dynamic arguments) {
    if (arguments is Map) {
      final Object? value =
          arguments['messageBody'] ?? arguments['message'] ?? arguments['body'];
      return value is String ? value : null;
    }
    if (arguments is String) {
      return arguments;
    }
    return null;
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
  }
}
