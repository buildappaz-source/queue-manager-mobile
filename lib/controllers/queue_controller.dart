import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/push_service.dart';
import '../theme/app_colors.dart';

class QueueGetXController extends GetxController {
  final ApiService api;
  final PushService pushService;
  final AuthUser initialUser;
  final BootstrapData initialData;

  QueueGetXController({
    required this.api,
    required this.pushService,
    required this.initialUser,
    required this.initialData,
  });

  // Reactive state using GetX .obs
  final tabIndex = 0.obs; // 0: queue/home, 1: reserve, 2: notifications, 3: profile
  final step = 1.obs; // 1: company, 2: branch, 3: service/ticket
  final selectedCompanyId = ''.obs;
  final selectedBranchId = ''.obs;
  final receptionistMode = false.obs;
  final busy = false.obs;
  final errorMsg = RxnString();
  final resSuccess = RxnString();
  final lang = 'az'.obs;
  
  // User & Data state
  late Rx<AuthUser> user;
  late Rx<BootstrapData> bootstrapData;
  final wsConnected = false.obs;

  // Form controllers
  final codeCtrl = TextEditingController();
  final searchCtrl = TextEditingController();
  final guestCtrl = TextEditingController();
  final cardCtrl = TextEditingController();

  final resServiceId = ''.obs;
  final resDate = DateFormat('yyyy-MM-dd').format(DateTime.now()).obs;
  final resSlot = '10:30'.obs;

  final timeSlots = ['09:30', '10:00', '10:30', '11:00', '14:00', '15:00', '16:00'];

  @override
  void onInit() {
    super.onInit();
    user = initialUser.obs;
    bootstrapData = initialData.obs;
    lang.value = initialUser.preferredLang;
    selectedCompanyId.value = initialUser.selectedCompanyId ?? '';
    selectedBranchId.value = initialUser.selectedBranchId ?? '';

    if (selectedCompanyId.value.isNotEmpty && selectedBranchId.value.isNotEmpty) {
      step.value = 3;
    } else if (selectedCompanyId.value.isNotEmpty) {
      step.value = 2;
    }
  }

  @override
  void onClose() {
    codeCtrl.dispose();
    searchCtrl.dispose();
    guestCtrl.dispose();
    cardCtrl.dispose();
    super.onClose();
  }

  void changeTab(int idx) {
    tabIndex.value = idx;
  }

  void navigateToStudioScreen(String target) {
    switch (target) {
      case 'company':
        tabIndex.value = 0;
        step.value = 1;
        break;
      case 'branch':
        tabIndex.value = 0;
        step.value = 2;
        break;
      case 'queue':
        tabIndex.value = 0;
        step.value = 3;
        break;
      case 'reserve':
        tabIndex.value = 1;
        break;
      case 'notifications':
        tabIndex.value = 2;
        break;
      case 'profile':
        tabIndex.value = 3;
        break;
    }
  }

  void showSnack(String title, String msg, {bool isError = false}) {
    Get.snackbar(
      title,
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? Colors.red.shade800 : AppColors.primary,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
      icon: Icon(isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, color: Colors.white),
    );
  }

  Future<void> refreshData() async {
    try {
      final next = await api.bootstrap();
      bootstrapData.value = next;
    } catch (_) {}
  }

  Future<void> updateLang(String nextLang) async {
    lang.value = nextLang;
    try {
      await api.updateProfile({'preferredLang': nextLang});
    } catch (_) {}
  }
}
