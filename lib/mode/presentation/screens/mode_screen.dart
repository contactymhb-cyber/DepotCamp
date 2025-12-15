import "package:auto_route/annotations.dart";
import "package:depotcamp/app/domain/entities/client.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/core/presentation/helpers/snackbars.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:depotcamp/mode/presentation/widgets/mode_toggle_tile.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class ModeScreen extends StatefulWidget {
  const ModeScreen({super.key});

  @override
  State<ModeScreen> createState() => _ModeScreenState();
}

class _ModeScreenState extends State<ModeScreen> {
  // Track which mode is currently being updated
  String? _currentlyUpdatingMode;

  @override
  Widget build(BuildContext context) => BlocListener<HomeCubit, HomeState>(
      listenWhen: (HomeState previous, HomeState current) {
        // Only listen when alerts actually change (not on every state update)
        return previous.alertSuccess != current.alertSuccess ||
            previous.alertFailure != current.alertFailure;
      },
      listener: (BuildContext context, HomeState state) {
        // Reset currently updating mode when update is complete
        if (!state.updatingMode) {
          _currentlyUpdatingMode = null;
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (BuildContext context, HomeState state) {
              if (state.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              final Client? client = state.client;

              return SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: <Widget>[
                      // ==== Logo ====
                      Image.asset(
                        "assets/icons/logo.png",
                        fit: BoxFit.contain,
                        height: 150.h,
                      ),

                      verticalSpace(15),

                      // ==== Title ====
                      Text(
                        "Gestionnaire de cellule",
                        style: CustomTextStyles.font28MainBlueBold,
                        textAlign: TextAlign.center,
                      ),
                      verticalSpace(6),
                      Text(
                        "Alertez nos techniciens et gérez votre cellule comme si vous y étiez !",
                        style: CustomTextStyles.font14MainBlueBold.copyWith(
                          fontSize: 18.sp,
                          color: ColorsManager.lightBlueColor,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      verticalSpace(15),

                      // ==== Mode hivernage ====
                      ModeToggleTile(
                        icon: "assets/icons/snowflake.png",
                        title: "Mode hivernage*",
                        description:
                            "Ce mode vous permet de solliciter nos techniciens à mettre votre véhicule en hivernage.",
                        value: client?.isModeHivernage ?? false,
                        onChanged: (bool val) {
                          _currentlyUpdatingMode = "hivernage";
                          context.read<HomeCubit>().setMode(
                            isModeHivernage: val,
                          );
                        },
                        isUpdating:
                            state.updatingMode &&
                            _currentlyUpdatingMode == "hivernage",
                      ),

                      verticalSpace(16),

                      // ==== Charge complète ====
                      ModeToggleTile(
                        icon: "assets/icons/charge.png",
                        title: "Charge complète*",
                        description:
                            "Ce mode vous permet de solliciter nos techniciens à mettre vos batteries cellule en charge.",
                        value: client?.isModeChargeComplete ?? false,
                        onChanged: (bool val) {
                          _currentlyUpdatingMode = "charge";
                          context.read<HomeCubit>().setMode(
                            isModeChargeComplete: val,
                          );
                        },
                        isUpdating:
                            state.updatingMode &&
                            _currentlyUpdatingMode == "charge",
                      ),

                      verticalSpace(16),

                      // ==== Test étanchéité ====
                      ModeToggleTile(
                        icon: "assets/icons/drops.png",
                        title: "Test étanchéité*",
                        description:
                            "Des forts orages ? Un doute ? Demandez à nos techniciens de se rendre dans votre camping-car afin d'effectuer un rapide contrôle.",
                        value: client?.isModeTestEtancheite ?? false,
                        onChanged: (bool val) {
                          _currentlyUpdatingMode = "etancheite";
                          context.read<HomeCubit>().setMode(
                            isModeTestEtancheite: val,
                          );
                        },
                        isUpdating:
                            state.updatingMode &&
                            _currentlyUpdatingMode == "etancheite",
                      ),

                      verticalSpace(16),

                      // ==== Vérrouiller ====
                      ModeToggleTile(
                        icon: "assets/icons/padlock.png",
                        title: "Vérrouiller*",
                        description:
                        "Vérrouiller l'accès à mon véhicule, aux visiteurs sans rendez-vous.",
                        value: client?.lockNonScheduledVisitors ?? false,
                        onChanged: (bool val) {
                          _currentlyUpdatingMode = "lockVisitors";
                          context.read<HomeCubit>().setMode(
                            lockNonScheduledVisitors: val,
                          );
                        },
                        isUpdating:
                        state.updatingMode &&
                            _currentlyUpdatingMode == "lockVisitors",
                      ),

                      verticalSpace(15),

                      // ==== Footer note ====
                      Text(
                        // "*Une fois cochée, la demande est aussitôt envoyée à nos techniciens qui s'occuperont de votre demande dans les plus brefs délais. Nous vous garantissons la bonne exécution de votre demande sous un délai maximum de 5 jours ouvrés.",
                        "Une fois cochée, votre demande sera traitée par nos techniciens sous un délai de 72 heures ouvrées.",
                        style: CustomTextStyles.font14GreyRegular,
                        textAlign: TextAlign.start,
                      ),

                      verticalSpace(48),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
}
