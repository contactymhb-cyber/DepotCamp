import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black, size: 28),
          onPressed: () {},
        ),
      ),
      body: Stack(
        children: [
          // ==== Background pattern ====
          // Positioned.fill(
          //   child: Image.asset(
          //     'assets/images/bg_vehicles.png', // repeated vehicles image
          //     fit: BoxFit.cover,
          //   ),
          // ),

          // ==== Chat content ====
          Column(
            children: [
              verticalSpace(10),

              // ==== Logo ====
              Image.asset('assets/icons/logo.png', fit: BoxFit.contain),

              verticalSpace(10),

              // ==== Live Chat banner ====
              horizontalSpace(6),
              Image.asset(
                'assets/icons/live-chat.png',
                fit: BoxFit.contain,
                width: 100.w,
              ),

              verticalSpace(20),

              // ==== Chat bubbles ====
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  children: [
                    _buildMessage("Bonjour !", isMe: false),
                    _buildMessage(
                      "Bonjour, en quoi puis-je vous aider ?",
                      isMe: true,
                    ),
                    _buildMessage(
                      "Pouvez-vous me donner des nouvelles de la vente de mon camping car ?",
                      isMe: false,
                    ),
                    _buildMessage("Oui bien-sûr", isMe: true),
                    _buildMessage(
                      "Nous avons eu de nombreuses touches sur votre véhicule mais nous n’avons toujours pas d’offre sérieuse. Nous sommes confiants et revenons très vite vers vous.",
                      isMe: true,
                    ),
                  ],
                ),
              ),

              // ==== Message input ====
              _buildMessageInput(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, {required bool isMe}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isMe ? ColorsManager.mainGreenColor : Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        constraints: BoxConstraints(maxWidth: 280.w),
        child: Text(
          text,
          style: isMe
              ? CustomTextStyles.font16GreyMedium.copyWith(color: Colors.white)
              : CustomTextStyles.font16DarkGreyRegular,
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: "Écrire un message...",
                hintStyle: CustomTextStyles.font16GreyRegular,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.r),
                  borderSide: BorderSide(color: Colors.grey.withOpacity(0.4)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 14.w),
              ),
            ),
          ),
          horizontalSpace(10),
          Container(
            width: 45.w,
            height: 45.w,
            decoration: BoxDecoration(
              color: ColorsManager.mainGreenColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.send, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
