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
class AnomaliesReportScreen extends StatefulWidget {
  final List<Anomaly> anomalies;

  const AnomaliesReportScreen({required this.anomalies, super.key});

  @override
  State<AnomaliesReportScreen> createState() => _AnomaliesReportScreenState();
}

class _AnomaliesReportScreenState extends State<AnomaliesReportScreen> {
  String? _clientUid;
  late List<Anomaly> _displayedAnomalies;

  @override
  void initState() {
    super.initState();
    _clientUid = context.read<AuthCubit>().currentUser?.uid;
    _displayedAnomalies = widget.anomalies;
    // Log screen view
    getIt<AnalyticsService>().logScreenView(
      screenName: "Anomalies Report Screen",
    );
  }

  void _markAsRead(Anomaly anomaly) {
    if (_clientUid != null) {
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

  @override
  Widget build(BuildContext context) =>
      BlocListener<AnomalyCubit, AnomalyState>(
        listener: (BuildContext context, AnomalyState state) {
          state.maybeWhen(
            loaded: (List<Anomaly> anomalies, int unreadCount) {
              // Update displayed anomalies when state changes
              if (mounted) {
                setState(() {
                  _displayedAnomalies = anomalies;
                });
              }
            },
            orElse: () {},
          );
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(backgroundColor: Colors.transparent),
          extendBodyBehindAppBar: true,
          body: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                // Header section with logo and texts (always visible)
                Container(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Column(
                    children: <Widget>[
                      const SizedBox(height: 50),
                      // Logo
                      Image.asset(
                        "assets/icons/logo-search.png",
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

                // Content area (anomalies list)
                if (_displayedAnomalies.isEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 60.h),
                    child: const AnomalyEmptyWidget(),
                  )
                else
                  Column(
                    children: <Widget>[
                      Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 48),
                        color: const Color(0xFFEAEAEA),
                      ),
                      // Anomalies list
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: _displayedAnomalies.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            Container(
                              height: 4,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 48,
                              ),
                              color: const Color(0xFFEAEAEA),
                            ),
                        itemBuilder: (BuildContext context, int index) {
                          final Anomaly anomaly = _displayedAnomalies[index];
                          return AnomalyItemWidget(
                            anomaly: anomaly,
                            onTap: () => _showImageViewer(anomaly),
                            onImageTap: () => _showImageViewer(anomaly),
                            // Don't force read appearance - show actual status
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
                          "*Suite à la mise en service de votre véhicule, "
                          "nous vous informons avoir constaté un certain nombre"
                          " d'anomalies. Attention cela ne relève en rien de"
                          " l'état d'un contrôle technique et ces anomalies"
                          " peuvent apparaîtrent ou avoir été oubliées lors"
                          " de nos vérifications.",
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.justify,
                        ),
                      ),

                      // Extra padding at bottom
                      SizedBox(height: 40.h),
                    ],
                  ),
              ],
            ),
          ),
        ),
      );
}
