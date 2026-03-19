import "package:depotcamp/core/domain/entities/params.dart";

class ParamsLogin extends Params {
  final String email;
  final String password;

  const ParamsLogin({required this.email, required this.password});
}

class ParamsResetPassword extends Params {
  final String email;

  const ParamsResetPassword({required this.email});
}

class ParamsSaveFCMToken extends Params {
  final String uid;
  final String token;
  final String email;

  const ParamsSaveFCMToken({
    required this.uid,
    required this.token,
    required this.email,
  });
}
