import 'package:get_storage/get_storage.dart';

class TokenStorageService {
  TokenStorageService(this._box);
  final GetStorage _box;
  static const _access = 'accessToken';
  static const _refresh = 'refreshToken';
  static const _email = 'userEmail';

  String? get accessToken => _box.read<String>(_access);
  String? get refreshToken => _box.read<String>(_refresh);
  String? get userEmail => _box.read<String>(_email);
  bool get hasToken => (accessToken ?? '').isNotEmpty;

  Future<void> save({String? accessToken, String? refreshToken, String? userEmail}) async {
    if (accessToken != null) await _box.write(_access, accessToken);
    if (refreshToken != null) await _box.write(_refresh, refreshToken);
    if (userEmail != null) await _box.write(_email, userEmail);
  }

  Future<void> clear() async {
    await _box.remove(_access);
    await _box.remove(_refresh);
    await _box.remove(_email);
  }
}
