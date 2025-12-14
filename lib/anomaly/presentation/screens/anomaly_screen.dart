import "package:auto_route/auto_route.dart";
import "package:depotcamp/anomaly/domain/entities/anomaly.dart";
import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_cubit.dart";
import "package:depotcamp/anomaly/presentation/state/cubit/anomaly_state.dart";
import "package:depotcamp/anomaly/presentation/widgets/anomaly_empty_widget.dart";
import "package:depotcamp/anomaly/presentation/widgets/anomaly_item_widget.dart";
import "package:depotcamp/app/presentation/services/analytics_service.dart";
import "package:depotcamp/app/presentation/services/crashlytics_service.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app_dependency_tree.dart";
import "package:depotcamp/login/presentation/state/cubit/auth_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";
import "package:photo_view/photo_view.dart";

@RoutePage()
class AnomalyScreen extends StatefulWidget {
  const AnomalyScreen({super.key});

  @override
  State<AnomalyScreen> createState() => _AnomalyScreenState();
}

class _AnomalyScreenState extends State<AnomalyScreen> {
  bool _isRefreshing = false;
  String? _clientUid;

  @override
  void initState() {
    super.initState();
    _clientUid = context.read<AuthCubit>().currentUser?.uid;
    _loadAnomalies();
    // Log screen view
    getIt<AnalyticsService>().logScreenView(screenName: "Anomaly Screen");
  }

  void _loadAnomalies() {
    if (_clientUid != null) {
      try {
        context.read<AnomalyCubit>().loadAnomalies(_clientUid!);
      } catch (e, stack) {
        getIt<CrashlyticsService>().logError(
          e,
          stack,
          reason: "Failed to load anomalies",
        );
      }
    }
  }

  Future<void> _handleRefresh() async {
    if (_clientUid == null) return;

    setState(() => _isRefreshing = true);
    try {
      await context.read<AnomalyCubit>().refresh(_clientUid!);
      // Log refresh event
      await getIt<AnalyticsService>().logAnomalyListRefreshed();
    } catch (e, stack) {
      getIt<CrashlyticsService>().logError(
        e,
        stack,
        reason: "Failed to refresh anomalies",
      );
    }
    if (mounted) {
      setState(() => _isRefreshing = false);
    }
  }

  void _markAsRead(Anomaly anomaly) {
    if (anomaly.isUnread && _clientUid != null) {
      try {
        context.read<AnomalyCubit>().markAsRead(anomaly.id, _clientUid!);
        // Log mark as read event
        getIt<AnalyticsService>().logAnomalyMarkedAsRead(anomalyId: anomaly.id);
      } catch (e, stack) {
        getIt<CrashlyticsService>().logError(
          e,
          stack,
          reason: "Failed to mark anomaly as read",
        );
      }
    }
  }

  Future<void> _showImageViewer(Anomaly anomaly) async {
    // Log anomaly viewed event
    await getIt<AnalyticsService>().logAnomalyViewed(anomalyId: anomaly.id);
    
    // Mark as read when viewing image
    _markAsRead(anomaly);

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: <Widget>[
            // Photo view
            PhotoView(
              imageProvider: NetworkImage(anomaly.imageUrl),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
              backgroundDecoration: const BoxDecoration(
                color: Colors.transparent,
              ),
              loadingBuilder: (BuildContext context, ImageChunkEvent? event) =>
                  const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
              errorBuilder:
                  (
                    BuildContext context,
                    Object error,
                    StackTrace? stackTrace,
                  ) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(Icons.error, color: Colors.white, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          "Impossible de charger l'image",
                          style: GoogleFonts.poppins(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
            ),
            // Close button
            Positioned(
              top: 40.h,
              right: 16.w,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() => Container(
        padding: EdgeInsets.symmetric(vertical: 100.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            CircularProgressIndicator(
              color: ColorsManager.mainBlueColor,
              strokeWidth: 3.w,
            ),
            SizedBox(height: 24.h),
            Text(
              "Récupération des anomalies en cours...",
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SingleChildScrollView(
      child: Column(
        children: <Widget>[
          // Header section with logo and texts (always visible)
          Container(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Column(
              children: <Widget>[
                // Logo
                Image.asset(
                  "assets/icons/logo.png",
                  height: 150.h,
                  width: 220.w,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 16.h),
                // Title
                Text(
                  "Anomalie détectée(s)",
                  style: GoogleFonts.poppins(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
                    color: ColorsManager.mainBlueColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                // Subtitle
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32.w),
                  child: Text(
                    "Liste des problèmes à corriger.",
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorsManager.mainBlueColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          // Divider (always visible)
          Divider(height: 1, color: Colors.grey.shade300),

          // Content area (loading, empty, list, or error)
          BlocBuilder<AnomalyCubit, AnomalyState>(
            builder: (BuildContext context, AnomalyState state) => state.when(
              initial: _buildLoadingIndicator,
              loading: _buildLoadingIndicator,
              loaded: (List<Anomaly> anomalies, int unreadCount) {
                if (anomalies.isEmpty) {
                  return Container(
                    padding: EdgeInsets.symmetric(vertical: 60.h),
                    child: const AnomalyEmptyWidget(),
                  );
                }

                return Column(
                  children: <Widget>[
                    // Anomalies list
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.only(top: 16.h),
                      itemCount: anomalies.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Anomaly anomaly = anomalies[index];
                        return AnomalyItemWidget(
                          anomaly: anomaly,
                          onTap: () => _showImageViewer(anomaly),
                          onImageTap: () => _showImageViewer(anomaly),
                        );
                      },
                    ),

                    // Bottom message section
                    Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 24.h,
                      ),
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        "Suite à l'examen de votre véhicule par notre atelier, nous vous informons avoir découvert un certain nombre de points qui nous semble essentiels de corriger avant la remise de votre véhicule aux nouveaux acheteurs.",
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                    ),
                  ],
                );
              },
              error: (String message) => Container(
                padding: EdgeInsets.symmetric(vertical: 80.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
                    SizedBox(height: 16.h),
                    Text(
                      "Une erreur s'est produite",
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: Text(
                        message,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Extra padding for refresh button
          SizedBox(height: 80.h),
        ],
      ),
    ),

    // Refresh button at bottom
    floatingActionButton: Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: ElevatedButton(
        onPressed: _isRefreshing ? null : _handleRefresh,
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorsManager.mainBlueColor,
          disabledBackgroundColor: ColorsManager.mainBlueColor.withOpacity(0.6),
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: _isRefreshing
            ? SizedBox(
                height: 20.h,
                width: 20.w,
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                "Actualiser",
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    ),
    floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
  );
}
