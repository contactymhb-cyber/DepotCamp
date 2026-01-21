import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/admin_repository.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/add_client/add_client_cubit.dart';
import 'package:depotcamp_backoffice/state/add_client/add_client_state.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../input_validators.dart';
import 'dialog_select_vehicle_location.dart';

class DialogCreateClient extends StatefulWidget {
  const DialogCreateClient({super.key});

  @override
  State<DialogCreateClient> createState() => _DialogCreateClientState();
}

class _DialogCreateClientState extends State<DialogCreateClient> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _vehicleBrandController = TextEditingController();
  final TextEditingController _vehiclePlateController = TextEditingController();
  final TextEditingController _vehicleModelController = TextEditingController();
  final TextEditingController _sellPriceController = TextEditingController();
  final TextEditingController _offerPriceController = TextEditingController();
  final TextEditingController _referralPlate1Controller =
      TextEditingController();
  final TextEditingController _referralPlate2Controller =
      TextEditingController();
  final TextEditingController _referralPlate3Controller =
      TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _vehicleBrandController.dispose();
    _vehiclePlateController.dispose();
    _vehicleModelController.dispose();
    _sellPriceController.dispose();
    _offerPriceController.dispose();
    _referralPlate1Controller.dispose();
    _referralPlate2Controller.dispose();
    _referralPlate3Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AddClientCubit cubit = AddClientCubit(
      clientRepository: context.read<ClientRepository>(),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocConsumer<AddClientCubit, AddClientState>(
        bloc: cubit,
        listener: (context, state) async {
          if (state.isSubmitted) {
            Navigator.of(context).pop();
          }
          if (state.alertFailure != null) {
            context.read<ClientCubit>().emitAddClientFailure(
              state.alertFailure!,
            );
            context.read<ClientCubit>().clearAlerts();
          }
          if (state.alertSuccess != null) {
            context.read<ClientCubit>().emitAddClientSuccess(
              state.alertSuccess!,
            );

            context.read<ClientCubit>().clearAlerts();
          }
        },
        builder: (context, state) {
          return Dialog(
            backgroundColor: const Color(0xFFF8F8F8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              width: MediaQuery.of(context).size.width * .7,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue[700],
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_add, color: Colors.white),
                          const SizedBox(width: 10),
                          const Text(
                            'Ajouter un client',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                    // Form Content
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Client Information Section
                            _buildSectionTitle('Informations client'),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _TextField(
                                    label: 'Prénom *',
                                    controller: _firstNameController,
                                    validator:
                                        InputValidators.validateFirstName,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _TextField(
                                    label: 'Nom *',
                                    controller: _lastNameController,
                                    validator: InputValidators.validateLastName,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _TextField(
                                    label: 'E-mail *',
                                    controller: _emailController,
                                    validator: InputValidators.validateEmail,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _TextField(
                                    label: 'Téléphone *',
                                    controller: _phoneController,
                                    validator:
                                        InputValidators.validatePhoneFrance,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _TextField(
                                    label: 'Mot de passe *',
                                    controller: TextEditingController(
                                      text: state.password ?? "",
                                    ),
                                    readOnly: true,
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.refresh),
                                      onPressed: () => cubit.generatePassword(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Vehicle Information Section
                            _buildSectionTitle('Informations véhicule'),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color:
                                        state.vehicleStatus ==
                                            VehicleStatus.enVente
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.orange.withOpacity(0.1),
                                  ),
                                  child: ToggleButtons(
                                    borderRadius: BorderRadius.circular(8),
                                    selectedColor:
                                        state.vehicleStatus ==
                                            VehicleStatus.enVente
                                        ? Colors.green[700]
                                        : Colors.orange[700],
                                    fillColor:
                                        state.vehicleStatus ==
                                            VehicleStatus.enVente
                                        ? Colors.green.withOpacity(0.2)
                                        : Colors.orange.withOpacity(0.2),
                                    isSelected: [
                                      state.vehicleStatus ==
                                          VehicleStatus.enVente,
                                      state.vehicleStatus ==
                                          VehicleStatus.vendu,
                                    ],
                                    onPressed: (index) {
                                      cubit.updateVehicleStatus(
                                        index == 0
                                            ? VehicleStatus.enVente
                                            : VehicleStatus.vendu,
                                      );
                                    },
                                    children: const [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        child: Text('En vente'),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        child: Text('Vendu'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _TextField(
                                    label: 'Marque véhicule *',
                                    controller: _vehicleBrandController,
                                    validator:
                                        InputValidators.validateVehicleBrand,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _TextField(
                                    label: 'Modèle *',
                                    controller: _vehicleModelController,
                                    validator:
                                        InputValidators.validateVehicleModel,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _TextField(
                                    label: 'Immatriculation *',
                                    controller: _vehiclePlateController,
                                    validator: InputValidators
                                        .validateVehiclePlateFrance,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _TextField(
                                    label: 'Prix souhaité (optionnel)',
                                    controller: _sellPriceController,
                                    validator:
                                        InputValidators.validatePriceOptional,
                                    suffixText: '€',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _TextField(
                                    label: 'Localisation du véhicule *',
                                    controller: TextEditingController(
                                      text: state.vehicleLocation == null
                                          ? ""
                                          : state.vehicleLocation!.display,
                                    ),
                                    readOnly: true,
                                    validator:
                                        InputValidators.validateVehicleLocation,
                                    suffixIcon: IconButton(
                                      onPressed: () async =>
                                          _onSelectVehicleLocation(
                                            context: context,
                                            cubit: cubit,
                                            initialLocation:
                                                state.vehicleLocation,
                                          ),
                                      icon: Icon(
                                        Icons.edit_location_alt_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _TextField(
                                    label: 'Prix rachat immédiat (optionnel)',
                                    controller: _offerPriceController,
                                    validator:
                                        InputValidators.validatePriceOptional,
                                    suffixText: '€',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Referral Section
                            _buildSectionTitle('Mode (optionnel)'),
                            const SizedBox(height: 16),
                            CheckboxListTile(
                              value: state.isModeHivernage,
                              title: Text("Mode hivernnage"),
                              onChanged: (value) {
                                if (value != null) {
                                  cubit.setModeHivernage(value);
                                }
                              },
                            ),
                            CheckboxListTile(
                              value: state.isModeChargeComplete,
                              title: Text("Mode charge complète"),
                              onChanged: (value) {
                                if (value != null) {
                                  cubit.setModeChargeComplete(value);
                                }
                              },
                            ),
                            CheckboxListTile(
                              value: state.isModeTestEtancheite,
                              title: Text("Mode test étanchéité"),
                              onChanged: (value) {
                                if (value != null) {
                                  cubit.setModeTestEtancheite(value);
                                }
                              },
                            ),
                            const SizedBox(height: 24),
                            _buildSectionTitle('Parrainage (optionnel)'),
                            const SizedBox(height: 16),
                            _TextField(
                              label: 'Plaque n°1',
                              controller: _referralPlate1Controller,
                              validator:
                                  InputValidators.validateVehiclePlateOptional,
                            ),
                            const SizedBox(height: 12),
                            _TextField(
                              label: 'Plaque n°2',
                              controller: _referralPlate2Controller,
                              validator:
                                  InputValidators.validateVehiclePlateOptional,
                            ),
                            const SizedBox(height: 12),
                            _TextField(
                              label: 'Plaque n°3',
                              controller: _referralPlate3Controller,
                              validator:
                                  InputValidators.validateVehiclePlateOptional,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Actions
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Annuler'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () async {
                              if (state.isLoading) return;
                              if (_formKey.currentState?.validate() ?? false) {
                                await cubit.createClient(
                                  environment: context.read<Environment>(),
                                  firstName: _firstNameController.text,
                                  lastName: _lastNameController.text,
                                  email: _emailController.text,
                                  phone: _phoneController.text,
                                  vehicleBrand: _vehicleBrandController.text,
                                  vehicleModel: _vehicleModelController.text,
                                  plate: _vehiclePlateController.text,
                                  sellPrice: _sellPriceController.text,
                                  offerPrice: _offerPriceController.text,
                                  referralPlate1:
                                      _referralPlate1Controller.text,
                                  referralPlate2:
                                      _referralPlate2Controller.text,
                                  referralPlate3:
                                      _referralPlate3Controller.text,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[700],
                              foregroundColor: Colors.white,
                            ),
                            child: Builder(
                              builder: (context) {
                                if (state.isLoading) {
                                  return CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 4,
                                    ),
                                    constraints: BoxConstraints.tightFor(
                                      width: 18,
                                      height: 18,
                                    ),
                                  );
                                }
                                return const Text('Ajouter le client');
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _onSelectVehicleLocation({
    required BuildContext context,
    required AddClientCubit cubit,
    Location? initialLocation,
  }) async {
    final Location? location = await DialogSelectVehicleLocation.show(
      context,
      initialLocation: initialLocation ?? Location(lat: 43.94854525350725, lng: 4.692372737406122),
    );

    if (location != null) {
      debugPrint(
        'CreateClient SelectedVehicleLocation: ${location.lat}, ${location.lng}',
      );
      cubit.setVehicleLocation(location);
    }
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.grey[800],
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.controller,
    required this.label,
    this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.validator,
    this.suffixIcon,
    this.suffixText,
  });

  final String label;
  final bool enabled;
  final bool readOnly;
  final Widget? suffixIcon;
  final String? suffixText;
  final ValueChanged<String>? onChanged;
  final TextEditingController controller;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    enabled: enabled,
    onChanged: onChanged,
    readOnly: readOnly,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      suffixIcon: suffixIcon,
      suffixText: suffixText,
    ),
  );
}
