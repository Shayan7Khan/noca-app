import 'package:noca/core/enums/env.dart';

class Config {
  final Env _env;
  final String _stageBaseUrl = 'https://testnoca-apis.antonx.co.uk';
  final String _testBaseUrl = 'http://192.168.10.12:3002';
  // final String _testBaseUrl = 'https://testnoca-apis.antonx.co.uk';
  final String _productionBaseUrl = "https://noca-apis.antonx.co.uk";
  late String _baseUrl = "";

  /// Getters
  Env get env => _env;
  String get baseUrl => _baseUrl;

  /// Constructor
  Config(this._env) {
    _setupBaseUrl();
  }

  _setupBaseUrl() {
    if (_env == Env.production) {
      _baseUrl = _productionBaseUrl;
    } else if (_env == Env.test) {
      _baseUrl = _testBaseUrl;
    } else if (_env == Env.stage) {
      _baseUrl = _stageBaseUrl;
    }
  }
}
