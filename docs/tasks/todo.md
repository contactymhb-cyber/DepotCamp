# Add Market Price Feature

## 1. Backend (Firebase Functions)
- [x] Update `firebase_functions/functions/updateClient.js` to accept and process the `marketPrice` field from the request body. Add it to validation/updatableFields.

## 2. Backoffice (Flutter Web)
- [x] Update `backoffice/lib/repository/client.dart` to include `marketPrice` (double?) in the `Client` class (fields, constructor, copyWith, fromJson).
- [x] Update `backoffice/lib/ui/widgets/pricing_section.dart` to display an editable field for `marketPrice`. Add a method to edit and save it.
- [x] Update `backoffice/lib/ui/client_information.dart` to pass `marketPrice` into `PricingSection`.
- [x] `admin_repository.dart` and `client_cubit.dart`'s `updateClient` already accepts a generic map or specific fields, so I will update `updateClient` if it has specific arguments, otherwise pass `marketPrice`. Wait, `ClientCubit.updateClient` takes named parameters, so add `marketPrice` to it.

## 3. Mobile App (Flutter Mobile)
- [x] Update `lib/app/domain/entities/client.dart` to include `marketPrice` (double?).
- [x] Update `lib/app/data/models/client_model.dart` to handle JSON serialization of `marketPrice`.
- [x] Update `lib/home/presentation/screens/home_screen.dart` (around line ~488) to:
    - Display `marketPrice` if it is not null.
    - If `marketPrice` is null, fall back to `sellPrice`.
    - If both are null, fall back to `'37 000'`.

## 4. Deployment & Verification
- [ ] Deploy Cloud Functions to `dev` environment (`depot-camp---dev`).
- [ ] Test editing `marketPrice` in the backoffice.
- [ ] Verify `marketPrice` is displayed correctly in the Mobile App's home screen.
