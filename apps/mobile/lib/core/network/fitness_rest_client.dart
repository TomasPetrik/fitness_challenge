import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'fitness_rest_client.g.dart';

@RestApi()
abstract class FitnessRestClient {
  factory FitnessRestClient(Dio dio, {String? baseUrl}) = _FitnessRestClient;

  @POST('/api/v1/devices/register')
  Future<dynamic> register(@Body() Map<String, dynamic> body);

  @GET('/api/v1/app/config')
  Future<dynamic> appConfig({
    @Query('platform') required String platform,
    @Query('build') required int build,
  });

  @GET('/api/v1/trainings')
  Future<dynamic> trainings({
    @Query('limit') required int limit,
    @Query('cursor') String? cursor,
    @Query('omit_samples') bool? omitSamples,
  });

  @GET('/api/v1/trainings/{clientId}')
  Future<dynamic> training(@Path('clientId') String clientId);

  @POST('/api/v1/trainings')
  Future<dynamic> uploadTrainings(@Body() Map<String, dynamic> body);

  @POST('/api/v1/trainings/supersede')
  Future<dynamic> supersede(@Body() Map<String, dynamic> body);

  @POST('/api/v1/trainings/restore')
  Future<dynamic> restoreTrainings(@Body() Map<String, dynamic> body);

  @GET('/api/v1/trainings/archive')
  Future<dynamic> trainingArchive();

  @GET('/api/v1/profile')
  Future<dynamic> profile();

  @PUT('/api/v1/profile')
  Future<dynamic> uploadProfile(@Body() Map<String, dynamic> body);

  @GET('/api/v1/settings')
  Future<dynamic> settings();

  @PUT('/api/v1/settings')
  Future<dynamic> uploadSettings(@Body() Map<String, dynamic> body);

  @GET('/api/v1/training-plans')
  Future<dynamic> trainingPlans();

  @PUT('/api/v1/training-plans')
  Future<dynamic> uploadTrainingPlans(@Body() Map<String, dynamic> body);

  @POST('/api/v1/debug/api-call-logs')
  Future<dynamic> uploadApiCallLogs(@Body() Map<String, dynamic> body);

  @DELETE('/api/v1/debug/api-call-logs')
  Future<dynamic> deleteApiCallLogs();
}
