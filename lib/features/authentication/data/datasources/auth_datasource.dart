import 'package:auravision/core/constants/api_urls.dart';
import 'package:dio/dio.dart';

import '../../../../core/services/api_service.dart';
import '../models/login_model.dart';

class AuthDatasource {
  Future<LoginModel> login(
    String username,
    String password,
    bool rememberMe,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.login,
      headers: {"X-Platform": "mobile"},
      data: FormData.fromMap({
        "username": username,
        "password": password,
        "remember_me": rememberMe ? 1 : 0,
      }),
    );
    return LoginModel.fromMap(result.data);
  }
}
