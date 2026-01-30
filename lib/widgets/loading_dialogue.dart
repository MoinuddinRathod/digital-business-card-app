import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/app_textstyles.dart';

Future<dynamic> showLoadingDialogue() {
  return Get.dialog(
    barrierDismissible: false,
    Dialog.fullscreen(
      backgroundColor: Colors.white10,
      child: Center(
        child: Container(
          height: 100,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          padding: EdgeInsets.all(10),
          child: Column(
            children: [
              CircularProgressIndicator(color: Colors.green),
              Text(
                'just second',
                style: AppTextStyle.mediumTextstyle.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
