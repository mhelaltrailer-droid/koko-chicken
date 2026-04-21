import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:koko_chicken/core/app_config.dart';
import 'package:koko_chicken/services/whatsapp_service.dart';

class WhatsAppFab extends StatefulWidget {
  const WhatsAppFab({super.key});

  @override
  State<WhatsAppFab> createState() => _WhatsAppFabState();
}

class _WhatsAppFabState extends State<WhatsAppFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final dx = math.sin(t * math.pi * 2) * 6;
        final rot = math.sin(t * math.pi * 2) * 0.06;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.rotate(
            angle: rot,
            child: FloatingActionButton(
              onPressed: () => WhatsAppService().openChat(
                AppConfig.whatsappPhone,
                message: 'Hi Koko Chicken',
              ),
              child: const Icon(Icons.chat),
            ),
          ),
        );
      },
    );
  }
}
