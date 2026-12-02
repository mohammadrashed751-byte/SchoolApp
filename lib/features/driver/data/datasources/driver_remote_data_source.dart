import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../models/driver_today_trips_model.dart';

abstract class DriverRemoteDataSource {
  Future<DriverTodayTripsModel> getTodayTrips();
}

class DriverRemoteDataSourceImpl implements DriverRemoteDataSource {
  final ApiClient apiClient;
  DriverRemoteDataSourceImpl(this.apiClient);

  Dio get _dio => apiClient.dio;

  @override
  Future<DriverTodayTripsModel> getTodayTrips() async {
    final response =
        await _dio.get<Map<String, dynamic>>(ApiConstants.driverTodayTrips);
    return DriverTodayTripsModel.fromJson(response.data!);
  }
}
