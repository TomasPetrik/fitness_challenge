import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_rest_client.g.dart';

@RestApi()
abstract class AuthRestClient {
  factory AuthRestClient(Dio dio, {String? baseUrl}) = _AuthRestClient;

  @POST('/api/v1/auth/register')
  Future<dynamic> register(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/login')
  Future<dynamic> login(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/forgot-password')
  Future<dynamic> forgotPassword(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/request-code')
  Future<dynamic> requestCode(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/verify-code')
  Future<dynamic> verifyCode(@Body() Map<String, dynamic> body);

  @POST('/api/v1/auth/logout')
  Future<dynamic> logout();

  @POST('/api/v1/auth/logout-all')
  Future<dynamic> logoutAll();

  @GET('/api/v1/auth/me')
  Future<dynamic> me();

  @GET('/api/v1/auth/sessions')
  Future<dynamic> sessions();

  @DELETE('/api/v1/auth/sessions/{id}')
  Future<dynamic> deleteSession(@Path('id') String id);

  @GET('/api/v1/me/entitlements')
  Future<dynamic> entitlements();
}
