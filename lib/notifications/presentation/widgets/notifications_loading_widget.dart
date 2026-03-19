import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class NotificationsLoadingWidget extends StatelessWidget {
  const NotificationsLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: EdgeInsets.all(16.w),
        itemCount: 5,
        separatorBuilder: (BuildContext context, int index) =>
            verticalSpace(12),
        itemBuilder: (BuildContext context, int index) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: <Widget>[
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
              ),
              horizontalSpace(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(height: 14.h, color: Colors.grey.shade300),
                    verticalSpace(8),
                    Container(height: 12.h, color: Colors.grey.shade300),
                    verticalSpace(4),
                    Container(
                      width: 80.w,
                      height: 10.h,
                      color: Colors.grey.shade300,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
