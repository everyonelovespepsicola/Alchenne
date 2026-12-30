/*
* Operações de integração com WS (API)
*/

import 'package:alchemy/core/services/api.dart';

class CustomAPI extends API {
  static CustomAPI? _api;

  CustomAPI();

  static CustomAPI instance() {
    _api ??= CustomAPI();
    return _api!;
  }
}
