import 'package:relic/relic.dart';

import '../controllers/profile_controller.dart';

/// Mounts `/avatars/:file`: public profile photos (random file names).
class AvatarRoutes implements RouterInjectable {
  AvatarRoutes(this._controller);

  final ProfileController _controller;

  @override
  void injectIn(RelicRouter router) {
    router.get('/avatars/:file', _controller.avatar);
  }
}
