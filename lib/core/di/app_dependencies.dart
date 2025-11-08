import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/data/datasources/auth_local_data_source.dart';
import 'package:my_project/data/datasources/restroom_local_data_source.dart';
import 'package:my_project/data/repositories/auth_repository_impl.dart';
import 'package:my_project/data/repositories/restroom_repository_impl.dart';
import 'package:my_project/data/storage/secure_storage.dart';
import 'package:my_project/data/storage/shared_preferences_storage.dart';
import 'package:my_project/domain/usecases/authenticate_user.dart';
import 'package:my_project/domain/usecases/get_current_user.dart';
import 'package:my_project/domain/usecases/get_recommended_restrooms.dart';
import 'package:my_project/domain/usecases/get_restroom_filter.dart';
import 'package:my_project/domain/usecases/logout_user.dart';
import 'package:my_project/domain/usecases/register_user.dart';
import 'package:my_project/domain/usecases/save_recommended_restrooms.dart';
import 'package:my_project/domain/usecases/save_restroom_filter.dart';
import 'package:my_project/domain/usecases/update_profile.dart';

class AppDependencies {
  const AppDependencies({
    required this.authenticateUser,
    required this.registerUser,
    required this.getCurrentUser,
    required this.logoutUser,
    required this.updateProfile,
    required this.getRecommendedRestrooms,
    required this.saveRecommendedRestrooms,
    required this.getRestroomFilter,
    required this.saveRestroomFilter,
    required this.initialRoute,
    required this.connectivity,
  });

  final AuthenticateUser authenticateUser;
  final RegisterUser registerUser;
  final GetCurrentUser getCurrentUser;
  final LogoutUser logoutUser;
  final UpdateProfile updateProfile;
  final GetRecommendedRestrooms getRecommendedRestrooms;
  final SaveRecommendedRestrooms saveRecommendedRestrooms;
  final GetRestroomFilter getRestroomFilter;
  final SaveRestroomFilter saveRestroomFilter;
  final String initialRoute;
  final Connectivity connectivity;

  static Future<AppDependencies> bootstrap() async {
    final sharedStorage = await SharedPreferencesStorage.create();
    final secureStorage = await SecureKeyValueStorage.create();
    final authLocalDataSource = AuthLocalDataSourceImpl(secureStorage);
    final restroomLocalDataSource = RestroomLocalDataSourceImpl(sharedStorage);
    final authRepository = AuthRepositoryImpl(authLocalDataSource);
    final restroomRepository = RestroomRepositoryImpl(restroomLocalDataSource);

    final authenticateUser = AuthenticateUser(authRepository);
    final registerUser = RegisterUser(authRepository);
    final getCurrentUser = GetCurrentUser(authRepository);
    final logoutUser = LogoutUser(authRepository);
    final updateProfile = UpdateProfile(authRepository);

    final connectivity = Connectivity();

    return AppDependencies(
      authenticateUser: authenticateUser,
      registerUser: registerUser,
      getCurrentUser: getCurrentUser,
      logoutUser: logoutUser,
      updateProfile: updateProfile,
      getRecommendedRestrooms: GetRecommendedRestrooms(restroomRepository),
      saveRecommendedRestrooms: SaveRecommendedRestrooms(restroomRepository),
      getRestroomFilter: GetRestroomFilter(restroomRepository),
      saveRestroomFilter: SaveRestroomFilter(restroomRepository),
      initialRoute: AppRouter.home,
      connectivity: connectivity,
    );
  }
}
