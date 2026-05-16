// ignore: depend_on_referenced_packages
import 'package:envied/envied.dart';
part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(obfuscate: true, varName: 'MAP_API_KEY')
  static final String mapApiKey = _Env.mapApiKey;
}
