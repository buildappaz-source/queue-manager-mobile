import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/queue_controller.dart';
import 'models/models.dart';
import 'screens/auth_screen.dart';
import 'screens/customer_home_screen.dart';
import 'services/api_service.dart';
import 'services/push_service.dart';
import 'services/ws_service.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QueueManagerApp());
}

class QueueManagerApp extends StatefulWidget {
  const QueueManagerApp({super.key});

  @override
  State<QueueManagerApp> createState() => _QueueManagerAppState();
}

class _QueueManagerAppState extends State<QueueManagerApp> {
  final ApiService _api = ApiService();
  final QueueWsService _ws = QueueWsService();
  final PushService _push = PushService();

  bool _ready = false;
  bool _wsConnected = false;
  String _lang = 'az';
  AuthUser? _user;
  BootstrapData _data = BootstrapData(
    companies: [],
    branches: [],
    services: [],
    tickets: [],
    reservations: [],
    notifications: [],
  );

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    _lang = await AppConfig.getSavedLang();
    await _api.init();
    await _push.initialize();

    _ws.onConnectionChange = (connected) {
      if (mounted) setState(() => _wsConnected = connected);
    };
    _ws.onEvent = (evt) {
      final type = evt['type']?.toString() ?? '';
      if (type == 'state:changed' || type == 'notification:created') {
        _refreshData();
      }
    };
    _ws.connect(_api.baseUrl);

    try {
      final authed = await _api.authStatus();
      _user = authed;
      if (authed != null) {
        _lang = authed.preferredLang;
        await _refreshData();
        await _push.syncTokenWithBackend(_api);
      }
    } catch (_) {
      _user = null;
    }

    if (mounted) setState(() => _ready = true);
  }

  Future<void> _refreshData() async {
    try {
      final next = await _api.bootstrap();
      if (mounted) {
        setState(() => _data = next);
        if (Get.isRegistered<QueueGetXController>()) {
          Get.find<QueueGetXController>().bootstrapData.value = next;
        }
      }
    } catch (_) {}
  }

  Future<void> _changeLang(String nextLang) async {
    await AppConfig.setSavedLang(nextLang);
    if (mounted) setState(() => _lang = nextLang);
    if (Get.isRegistered<QueueGetXController>()) {
      Get.find<QueueGetXController>().lang.value = nextLang;
    }
  }

  Future<void> _handleAuthenticated(AuthUser user) async {
    setState(() {
      _user = user;
      _lang = user.preferredLang;
    });
    await AppConfig.setSavedLang(user.preferredLang);
    await _refreshData();
    await _push.syncTokenWithBackend(_api);

    // Register or update GetX controller
    if (Get.isRegistered<QueueGetXController>()) {
      Get.delete<QueueGetXController>();
    }
    Get.put(QueueGetXController(
      api: _api,
      pushService: _push,
      initialUser: user,
      initialData: _data,
    ));
  }

  Future<void> _handleLogout() async {
    await _push.unregisterFromBackend(_api);
    await _api.logout();
    if (Get.isRegistered<QueueGetXController>()) {
      Get.delete<QueueGetXController>();
    }
    if (mounted) setState(() => _user = null);
  }

  Future<void> _handleServerUrlChanged(String newUrl) async {
    await _api.updateBaseUrl(newUrl);
    _ws.reconnect(_api.baseUrl);
    await _refreshData();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ws.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Queue Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.scaffoldBg,
      ),
      home: !_ready
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          : _user == null
              ? AuthScreen(
                  api: _api,
                  lang: _lang,
                  onChangeLang: _changeLang,
                  onAuthenticated: _handleAuthenticated,
                )
              : Builder(
                  builder: (ctx) {
                    if (!Get.isRegistered<QueueGetXController>()) {
                      Get.put(QueueGetXController(
                        api: _api,
                        pushService: _push,
                        initialUser: _user!,
                        initialData: _data,
                      ));
                    }
                    return CustomerHomeScreen(
                      api: _api,
                      pushService: _push,
                      lang: _lang,
                      onChangeLang: _changeLang,
                      user: _user!,
                      onUserUpdate: (u) => setState(() => _user = u),
                      onLogout: _handleLogout,
                      data: _data,
                      wsConnected: _wsConnected,
                      onRefresh: _refreshData,
                      onServerUrlChanged: _handleServerUrlChanged,
                    );
                  },
                ),
    );
  }
}
