import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'network_info.dart';

// This is the correct code for the older package version
class NetworkInfoImpl implements NetworkInfo {
  final InternetConnectionChecker connectionChecker;

  NetworkInfoImpl(this.connectionChecker);

  @override
  Future<bool> get isConnected => connectionChecker.hasConnection;
}
