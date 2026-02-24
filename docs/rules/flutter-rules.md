# Flutter Rules & Use Cases (Clean Architecture + DI + Error Handling)

## Architecture & Structure
- Use **Clean Architecture** with three layers:
  1. **Data**  
     - `models` (DTOs/parsing)  
     - `datasource` (e.g., `{feature}_source_api.dart`, `{feature}_source_locale_database.dart`; abstract + impl, split if >500 LOC)  
     - `repository` (implements domain repository)
  2. **Domain**  
     - `entities` (business entities)  
     - `repository` (abstract repo)  
     - `usecases` (all use case classes)
  3. **Presentation**  
     - `screens` (pages; file `_screen.dart`, class `Screen`)  
     - `state` (Cubits; if multiple, each Cubit in its own subfolder)  
     - `widgets` (UI components)
- Feature structure:  
  - `app` feature: app-specific (routing, theming, non-reusable widgets)  
  - `core` feature: reusable code (also with 3 layers)  
  - Other features (auth, home, settings, …) follow the same clean architecture.
- `main.dart` must **not** contain the app widget. Put it in `app/presentation/screens/` named after the project, e.g., `renegade_fanatasy_app.dart` with class `RenegadeFantasyApp`.

## State Management & DI
- State management: **Cubit** by default (unless instructed otherwise).
- Dependency Injection: **GetIt** by default.  
  - Each feature has `{feature}_injection.dart` (at feature root) with `injectFeatureDependencies(GetIt)`.  
  - Global `lib/app_dependency_tree.dart` holds one GetIt instance and `initAppDependencies()` that calls each feature’s injection function.
  - **Never directly inject dependencies in `app_dependency_tree.dart`**. All dependency registrations must be done in their respective feature injection files (e.g., `app_injection.dart`, `home_injection.dart`, `login_injection.dart`). The `app_dependency_tree.dart` should only call the feature injection functions, not register dependencies directly. This includes Firebase services, data sources, repositories, use cases, and any other dependencies - they must all be registered in their feature's injection file.

## Naming Conventions
- Use cases: file by action `get_user_profile.dart`; class `UseCaseGetUserProfile` implementing a use case from `core/domain/usecases/master_usecases.dart`.
- Screens: file `_screen`, class `Screen` (e.g., `splash_screen.dart`, `SplashScreen`).
- Cubits: short name + `Cubit` (file `login_cubit.dart`; state `login_state.dart`).
- Repositories (domain): file `_repository`, class `Repository` (e.g., `login_repository.dart`, `LoginRepository`).  
  Data-layer repos: add `impl` (`login_repository_impl.dart`, `LoginRepositoryImpl`).
- Datasources: `login_source_api.dart` & `login_source_api_impl.dart`; classes `LoginSourceApi` and `LoginSourceApiImpl`.
- Models: extend the domain entity when applicable (e.g., `UserProfileModel extends UserProfile`).

## Routing & Localization
- Routing: prefer **auto_route**; run build_runner when needed.
- Localization: use **l10n**; translation files under `assets/lang/app_en.arb`; configure via `l10n.yaml`.

## Code Quality
- Always write maintainable, testable, robust, sophisticated code; follow **SOLID**, clean architecture, and good DI practices.
- Never use Provider, BlocProvider, RepositoryProvider, or Riverpod unless explicitly specified; default to Cubit for state management and GetIt for dependency injection.
- Prefer `freezed` for UI state to leverage `copyWith`; if not using `freezed` and using sealed state classes, all state classes must extend `Equatable`.
- **Always specify variable and field types explicitly**, even when the inferred type is obvious; do not use `var`/implicit dynamic. Example: `final User user = User(...);` and `final dynamic raw = ...;`.
- Data sources must expose an abstract class + implementation. If the abstract contract grows to 10+ functions, split into separate files (interface file and implementation file). Otherwise, keep both in the same file with the abstract class first and its implementation immediately below.
- **Never create a function that returns a Widget.** When a widget needs to be created, it must be created as a class widget. If that widget is only used in a single place and has no potential for reuse, create it as a private class widget prefixed with `_` in the same file as the screen/widget. If that widget can be used in more than one place, it must be moved to its own separate file and placed in the `presentation/widgets/` folder of the corresponding feature.
- If you add environments to a Flutter project, they must follow the pattern shown below and be placed at `app/environment/environment.dart`:
```dart
import "dart:io";
import "package:firebase_core/firebase_core.dart";
import "package:vodafone_driver_card/app/ui/resources/assets.dart";
import "package:vodafone_driver_card/app/ui/resources/constants.dart";
import "package:vodafone_driver_card/core/data/models/exceptions.dart";

class Environment {
  Environment._();

  static const String _env = String.fromEnvironment("ENV", defaultValue: "intest");
  static Flavor get flavor => _env.toFlavor;
}

enum Flavor { dev, prod, pie, intest }

extension FlavorExtensions on Flavor {
  String get readableName => switch (this) {
    Flavor.dev => "dev",
    Flavor.pie => "pie",
    Flavor.intest => "intest",
    Flavor.prod => "prod",
  };

  String get logo => switch (this) {
    Flavor.pie => Assets.images.logoPie,
    Flavor.dev => Assets.images.logoDev,
    Flavor.prod => Assets.images.logoProd,
    Flavor.intest => Assets.images.logoTest,
  };

  String get appName => switch (this) {
    Flavor.pie => Constants.appNamePie,
    Flavor.dev => Constants.appNameDev,
    Flavor.prod => Constants.appName,
    Flavor.intest => Constants.appNameTest,
  };

  FirebaseOptions get firebaseOptions {
    switch (this) {
      case Flavor.dev:
        throw const InvalidInputException(message: "Non Configured platform for environment dev");
      case Flavor.pie:
        throw const InvalidInputException(message: "Non Configured platform for environment pie");
      case Flavor.prod:
        throw const InvalidInputException(message: "Non Configured platform for environment prod");
      case Flavor.intest:
        if (Platform.isAndroid) {
          return const FirebaseOptions(
            apiKey: "AIzaSyAFjqdzaq0VLLBa6DOpPrzbt7yA6dcpMgw",
            appId: "1:695728650157:android:f000f316ec20613dec9324",
            messagingSenderId: "695728650157",
            projectId: "vfa-4800",
            storageBucket: "vfa-4800.firebasestorage.app",
          );
        } else if (Platform.isIOS) {
          return const FirebaseOptions(
            apiKey: "AIzaSyC-ireMC14KAGZ3AHRn8QT_9Kf6mKV1-ng",
            appId: "1:695728650157:ios:81022699deae1ce5ec9324",
            messagingSenderId: "695728650157",
            projectId: "vfa-4800",
            storageBucket: "vfa-4800.firebasestorage.app",
            iosBundleId: "com.vodafone.automotive.blehub.mobile.ios.vfa.test",
          );
        } else {
          throw const InvalidInputException(message: "Unsupported platform");
        }
    }
  }

  _APIS get apis => _APIS.instance;
}

class _APIS {
  _APIS._();
  static _APIS get instance => _APIS._();
}

extension _StringExtensions on String {
  Flavor get toFlavor {
    if (this == "dev") return Flavor.dev;
    if (this == "prod") return Flavor.prod;
    if (this == "pie") return Flavor.pie;
    if (this == "intest") return Flavor.intest;
    throw InvalidInputException(message: "invalid flavor string: $this");
  }
}
```

## Use Case Interfaces
```dart
import "package:dartz/dartz.dart";

/// use cases with parameters
abstract class UseCase<T, P> { T call(P param); }
abstract class UseCaseFuture<T, P> { Future<T> call(P param); }
abstract class UseCaseEither<L, R, P> { Either<L, R> call(P param); }
abstract class UseCaseEitherString<R, P> { Either<String, R> call(P param); }
abstract class UseCaseFutureEither<L, R, P> { Future<Either<L, R>> call(P param); }
abstract class UseCaseFutureEitherString<R, P> { Future<Either<String, R>> call(P param); }
abstract class UseCaseStream<T, P> { Stream<T> call(P param); }
abstract class UseCaseStreamEither<L, R, P> { Stream<Either<L, R>> call(P param); }

/// use cases with no params
abstract class UseCaseNoParams<T> { T call(); }
abstract class UseCaseFutureNoParams<T> { Future<T> call(); }
abstract class UseCaseEitherNoParams<L, R> { Either<L, R> call(); }
abstract class UseCaseEitherStringNoParams<R> { Either<String, R> call(); }
abstract class UseCaseFutureEitherNoParams<L, R> { Future<Either<L, R>> call(); }
abstract class UseCaseFutureEitherStringNoParams<R> { Future<Either<String, R>> call(); }
abstract class UseCaseStreamNoParams<T> { Stream<T> call(); }
abstract class UseCaseStreamEitherNoParams<L, R> { Stream<Either<L, R>> call(); }
```

## Params Pattern
- If a use case needs 2+ params, wrap them in a params class `ParamUseCase{Name}`; group per feature in `{feature}/domain/entities/params.dart`. All params extend `Params`.

Base Params:
```dart
abstract class Params {
  const Params();
}
```

Example params:
```dart
import "package:vodafone_driver_card/app/domain/entities/car_key.dart";
import "package:vodafone_driver_card/core/domain/entities/params.dart";
import "package:vodafone_driver_card/localizations/cubit/locale_cubit.dart";

class ParamsToggleDriverCard extends Params {
  final String boxId;
  final bool enabled;
  ParamsToggleDriverCard({required this.boxId, required this.enabled});
}

class ParamsUpdateCarKeyName extends Params {
  final String? macAddress;
  final String name;
  final String? signature;
  ParamsUpdateCarKeyName({required this.name, this.macAddress, this.signature});
}

class ParamsSetCarKeyAutoMode extends Params {
  final CarKey carKey;
  final bool autoMode;
  ParamsSetCarKeyAutoMode({required this.carKey, required this.autoMode});
}

class ParamsAddCard extends Params {
  final CarKey carKey;
  final Translator translator;
  ParamsAddCard({required this.carKey, required this.translator});
}

class ParamsGetCarKey extends Params {
  final String? macAddress;
  final String? signature;
  ParamsGetCarKey({this.macAddress, this.signature});
}
```

## Use Case Example (params + translation)
```dart
import "package:dartz/dartz.dart";
import "package:vodafone_driver_card/app/domain/entities/failures.dart";
import "package:vodafone_driver_card/app/domain/entities/guest_car_key.dart";
import "package:vodafone_driver_card/app/domain/entities/master_car_key.dart";
import "package:vodafone_driver_card/core/domain/entities/failures.dart";
import "package:vodafone_driver_card/core/domain/usecases/usecase_master.dart";
import "package:vodafone_driver_card/flutter_extensions/lib/flutter_extensions.dart";
import "package:vodafone_driver_card/home/domain/entities/params.dart";
import "package:vodafone_driver_card/home/domain/repository/cars_keys_repository.dart";

class UseCaseAddCarKey implements UseCaseFutureEitherString<Unit, ParamsAddCard> {
  final CarsKeysRepository _repository;
  UseCaseAddCarKey({required CarsKeysRepository repository})
      : _repository = repository;

  @override
  Future<Either<String, Unit>> call(ParamsAddCard param) async {
    final Either<Failure, Unit> result =
        param.carKey is MasterCarKey
            ? await _repository.addMasterCarKey(param.carKey as MasterCarKey)
            : await _repository.addGuestCarKey(param.carKey as GuestCarKey);
    return result.bimap((Failure failure) {
      if (failure is DuplicateCarKeyFailure) {
        return param.translator.duplicatedCardDetected(
          param.carKey.macAddress.toUpperCase(),
        );
      } else if (failure is ExpiredCarKeyFailure) {
        return param.translator.addedCardHasExpiredSince(
          param.carKey.macAddress.toUpperCase(),
          (param.carKey as GuestCarKey).expiration.format_ddMMyyyy_HHmm(),
        );
      } else {
        return "error.unknown";
      }
    }, (Unit success) => success);
  }
}
```

## Repository Example (implements domain repo, returns Either)
```dart
import "package:dartz/dartz.dart";
import "package:vodafone_driver_card/app/domain/entities/biometric_status.dart";
import "package:vodafone_driver_card/app/domain/repository/app_settings_repository.dart";
import "package:vodafone_driver_card/core/domain/entities/failures.dart";
import "../datasource/app_settings_source_cache.dart";

class AppSettingsRepositoryImpl extends AppSettingsRepository {
  final AppSettingsSourceCache _sourceCache;
  AppSettingsRepositoryImpl({required AppSettingsSourceCache sourceCache})
      : _sourceCache = sourceCache;

  @override
  Future<Either<Failure, bool>> hasSeenOnBoarding() async {
    try {
      return Right(await _sourceCache.getOnBoardingSeenStatus());
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }

  @override
  Future<Either<Failure, BiometricStatus>> getBiometricAccessStatus() async {
    try {
      return Right(await _sourceCache.getBiometricAccessStatus());
    } catch (e, st) {
      return Left(UnknownFailure(message: e.toString(), stacktrace: st));
    }
  }
  // ...other methods similarly wrapping _sourceCache in Either
}
```

## Data Source Example (throws custom exceptions)
```dart
import "package:flutter_secure_storage/flutter_secure_storage.dart";
import "package:local_auth/local_auth.dart";
import "../models/biometric_status_model.dart";
import "../models/exceptions.dart";

abstract class AppSettingsSourceCache {
  Future<bool> getOnBoardingSeenStatus();
  Future<void> setOnBoardingSeenStatus();
  Future<BiometricStatusModel> enableBiometricAccess(BiometricType type);
  Future<BiometricStatusModel> getBiometricAccessStatus();
  // ...other methods
}

class AppSettingsSourceCacheImpl extends AppSettingsSourceCache {
  final FlutterSecureStorage _secureStorage;
  AppSettingsSourceCacheImpl({required FlutterSecureStorage secureStorage})
      : _secureStorage = secureStorage;

  static const String _keyOnBoarding = "_keyOnBoardingSeenStatusKey";
  static const String _keyBiometricAccessStatus = "_keyBioMetricAccessStatus";
  static const String _keyBiometricAccessType = "_keyBioMetricAccessType";

  @override
  Future<bool> getOnBoardingSeenStatus() async {
    try {
      final String? data = await _secureStorage.read(key: _keyOnBoarding);
      return data == null ? false : num.tryParse(data)?.toInt() == 1;
    } catch (e, st) {
      throw CacheReadException(message: e.toString(), stacktrace: st);
    }
  }

  @override
  Future<BiometricStatusModel> enableBiometricAccess(BiometricType type) async {
    try {
      await _secureStorage.write(
        key: _keyBiometricAccessType,
        value: type.toString(),
      );
      await _secureStorage.write(key: _keyBiometricAccessStatus, value: "1");
      return BiometricStatusModel(authenticated: true, type: type);
    } catch (e, st) {
      throw CacheWriteException(message: e.toString(), stacktrace: st);
    }
  }

  @override
  Future<BiometricStatusModel> getBiometricAccessStatus() async {
    try {
      final String? typeString =
          await _secureStorage.read(key: _keyBiometricAccessType);
      final String? data =
          await _secureStorage.read(key: _keyBiometricAccessStatus);
      final bool enabled =
          data == null || data.isEmpty ? false : num.tryParse(data)?.toInt() == 1;
      return BiometricStatusModel(
        authenticated: enabled,
        type: BiometricType.values.firstWhere(
          (t) => t.toString() == typeString,
          orElse: () => BiometricType.strong,
        ),
      );
    } catch (e, st) {
      throw CacheReadException(message: e.toString(), stacktrace: st);
    }
  }
}
```

## Failure Base
```dart
import "package:equatable/equatable.dart";

abstract class Failure extends Equatable {
  final String? code;
  final String? message;
  final StackTrace? stacktrace;

  const Failure({ this.code, this.message, this.stacktrace });

  @override
  List<Object?> get props => <Object?>[code, message, stacktrace];

  @override
  bool? get stringify => true;
}
```

## App-level Failures (examples)
```dart
import "package:vodafone_driver_card/core/domain/entities/failures.dart";

class DuplicateDriverCardFailure extends Failure {
  const DuplicateDriverCardFailure({ super.code, super.message, super.stacktrace });
}

class DuplicateCarKeyFailure extends Failure {
  const DuplicateCarKeyFailure({ super.code, super.message, super.stacktrace });
}

class ExpiredCarKeyFailure extends Failure {
  const ExpiredCarKeyFailure({ super.code, super.message, super.stacktrace });
}
// ... (others similar)
```

## Exceptions → Failures (mapping examples)
```dart
import "package:vodafone_driver_card/app/domain/entities/failures.dart";
import "package:vodafone_driver_card/core/data/models/exceptions.dart";
import "package:vodafone_driver_card/core/domain/entities/failures.dart";

class DuplicateDriverCardException extends BaseException {
  const DuplicateDriverCardException({ super.code, super.message, super.stacktrace });
  @override
  Failure get toFailure => DuplicateDriverCardFailure(
    message: message, code: code, stacktrace: stacktrace,
  );
}

class DuplicateCarKeyException extends BaseException {
  const DuplicateCarKeyException({ super.code, super.message, super.stacktrace });
  @override
  Failure get toFailure => DuplicateCarKeyFailure(
    message: message, code: code, stacktrace: stacktrace,
  );
}

class ExpiredCarKeyException extends BaseException {
  const ExpiredCarKeyException({ super.code, super.message, super.stacktrace });
  @override
  Failure get toFailure => ExpiredCarKeyFailure(
    message: message, code: code, stacktrace: stacktrace,
  );
}
```

## Error Handling Workflow
- Data source throws custom exceptions (`{feature}/data/models/exceptions.dart`).
- Repository catches and returns `Either<Failure, T>`.
- Use case maps to `Either<String, T>` using translator.
- Cubit folds and forwards message to UI; **log** failures/exceptions whenever they occur.

## Lint & Analyzer Baseline (must be applied to every Flutter project)
Use this exact `analysis_options.yaml` unless a project explicitly overrides it. Keep it in sync across projects:
```yaml
analyzer:
  strong-mode:
    implicit-dynamic: false
  exclude:
    # Excluding all the autogenerated files
    [ "**/*.g.dart", "**/*.freezed.dart", "lib/generated_plugin_registrant.dart", "build/**","lib/localizations/generated/**" ]
  errors:
    missing_required_param: error
    missing_return: error
    todo: ignore
    parameter_assignments: error
    avoid_empty_else: warning
    avoid_print: warning
    avoid_relative_lib_imports: error
    empty_statements: error
    no_duplicate_case_values: error
    prefer_void_to_null: error
    throw_in_finally: error
    unrelated_type_equality_checks: error

linter:
  rules:
    - always_declare_return_types
    - always_put_required_named_parameters_first
    - always_specify_types
    - always_use_package_imports
    - annotate_overrides # Protect against unintentionally overriding superclass members
    - avoid_catching_errors
    - avoid_classes_with_only_static_members
    - avoid_dynamic_calls
    - avoid_empty_else
    - avoid_field_initializers_in_const_classes # Prevents unnecessary initialization in const classes
    - avoid_final_parameters
    - avoid_function_literals_in_foreach_calls # Avoids us from using foreach as a function [recommended]
    - avoid_init_to_null
    - avoid_multiple_declarations_per_line # Avoids -> var a, b,c;
    - avoid_null_checks_in_equality_operators
    - avoid_print # Should be avoided in production code
    - avoid_private_typedef_functions
    - avoid_redundant_argument_values
    - avoid_relative_lib_imports
    - avoid_return_types_on_setters
    - avoid_returning_null_for_void
    - avoid_single_cascade_in_expression_statements
    - avoid_slow_async_io
    - avoid_types_as_parameter_names
    - avoid_unnecessary_containers
    - avoid_unused_constructor_parameters
    - avoid_void_async # This allows usage of the await keyword and prevents operations from running in parallel.
    - await_only_futures
    - camel_case_extensions
    - camel_case_types
    - cancel_subscriptions
    - cascade_invocations
    - cast_nullable_to_non_nullable
    - close_sinks
    # Waiting for "is not a recognized lint rule" error to be solved - combinators_ordering # https://github.com/dart-lang/linter/blob/main/lib/src/rules/combinators_ordering.dart
    - comment_references
    - conditional_uri_does_not_exist # https://github.com/dart-lang/linter/blob/main/lib/src/rules/conditional_uri_does_not_exist.dart
    - constant_identifier_names
    - control_flow_in_finally # Must use finally after try catch block
    - curly_braces_in_flow_control_structures
    - depend_on_referenced_packages
    - directives_ordering # Follows dart style. Fully supported by IDEs and no manual effort for a consistent style
    # Waiting for "is not a recognized lint rule" error to be solved - discarded_futures
    - empty_catches # Must add a comment for empty catch
    - empty_constructor_bodies
    - empty_statements
    - exhaustive_cases
    - file_names
    - flutter_style_todos
    - hash_and_equals
    - implementation_imports
    - collection_methods_unrelated_type
    - join_return_with_assignment
    - library_names # https://github.com/dart-lang/linter/blob/main/lib/src/rules/library_names.dart
    - library_prefixes # https://github.com/dart-lang/linter/blob/main/lib/src/rules/library_prefixes.dart
    - lines_longer_than_80_chars
    - literal_only_boolean_expressions
    - no_duplicate_case_values
    - no_leading_underscores_for_library_prefixes
    - no_leading_underscores_for_local_identifiers
    - no_logic_in_create_state
    - non_constant_identifier_names
    - noop_primitive_operations
    - null_check_on_nullable_type_parameter
    - null_closures
    - only_throw_errors
    - overridden_fields # Highlights unintentionally overridden fields.
    - package_names
    - parameter_assignments
    - prefer_asserts_in_initializer_lists # https://github.com/dart-lang/linter/blob/main/lib/src/rules/prefer_asserts_in_initializer_lists.dart
    - prefer_collection_literals
    - prefer_conditional_assignment
    - prefer_const_constructors # Make runtime faster
    - prefer_const_constructors_in_immutables
    - prefer_const_declarations
    - prefer_const_literals_to_create_immutables # Make runtime faster
    - prefer_contains # Faster and is easier to read than indexOf
    - prefer_double_quotes
    - prefer_equal_for_default_values
    - prefer_expression_function_bodies
    - prefer_final_fields
    - prefer_final_in_for_each
    - prefer_final_locals
    - prefer_for_elements_to_map_fromIterable
    - prefer_function_declarations_over_variables
    - prefer_generic_function_type_aliases
    - prefer_if_elements_to_conditional_expressions
    - prefer_if_null_operators # Dart has a special operator for this, we should use it
    - prefer_initializing_formals
    - prefer_inlined_adds
    - prefer_interpolation_to_compose_strings
    - prefer_is_empty
    - prefer_is_not_empty
    - prefer_is_not_operator
    - prefer_iterable_whereType
    - prefer_mixin
    - prefer_null_aware_method_calls
    - prefer_null_aware_operators
    - prefer_spread_collections
    - prefer_typing_uninitialized_variables
    - prefer_void_to_null
    - provide_deprecation_message
    - recursive_getters
    - require_trailing_commas
    - secure_pubspec_urls # only https allowed
    - sized_box_shrink_expand
    - slash_for_doc_comments
    - sort_child_properties_last
    - sort_unnamed_constructors_first
    - throw_in_finally
    - tighten_type_of_initializing_formals # Help the compiler at compile time with non-null asserts rather than crashing at runtime
    - type_init_formals
    - unawaited_futures
    - unnecessary_await_in_return
    - unnecessary_brace_in_string_interps
    - unnecessary_const
    - unnecessary_getters_setters
    - unnecessary_lambdas
    - unnecessary_late
    - unnecessary_new
    - unnecessary_null_aware_assignments
    # Waiting for "is not a recognized lint rule" error to be solved - unnecessary_null_aware_operator_on_extension_on_nullable
    - unnecessary_null_checks
    - unnecessary_null_in_if_null_operators
    - unnecessary_nullable_for_final_variable_declarations
    - unnecessary_overrides
    - unnecessary_parenthesis
    - unnecessary_raw_strings
    - unnecessary_statements
    - unnecessary_string_escapes
    - unnecessary_string_interpolations
    - unnecessary_this
    # Waiting for "is not a recognized lint rule" error to be solved - unnecessary_to_list_in_spreads
    - unrelated_type_equality_checks
    - use_build_context_synchronously # https://github.com/dart-lang/linter/blob/main/lib/src/rules/use_build_context_synchronously.dart
    - use_full_hex_values_for_flutter_colors
    - use_function_type_syntax_for_parameters
    - use_is_even_rather_than_modulo
    - use_key_in_widget_constructors
    - use_named_constants
    - use_rethrow_when_possible
    - use_to_and_as_if_applicable
    - valid_regexps
    - void_checks
```


