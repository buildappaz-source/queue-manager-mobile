import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l18n/app_i18n.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/push_service.dart';
import '../theme/app_colors.dart';
import '../widgets/studio_blocks.dart';

extension _IterableFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    return it.moveNext() ? it.current : null;
  }
}

class CustomerHomeScreen extends StatefulWidget {
  final ApiService api;
  final PushService pushService;
  final String lang;
  final ValueChanged<String> onChangeLang;
  final AuthUser user;
  final ValueChanged<AuthUser> onUserUpdate;
  final VoidCallback onLogout;
  final BootstrapData data;
  final bool wsConnected;
  final Future<void> Function() onRefresh;
  final Future<void> Function(String url) onServerUrlChanged;

  const CustomerHomeScreen({
    super.key,
    required this.api,
    required this.pushService,
    required this.lang,
    required this.onChangeLang,
    required this.user,
    required this.onUserUpdate,
    required this.onLogout,
    required this.data,
    required this.wsConnected,
    required this.onRefresh,
    required this.onServerUrlChanged,
  });

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  static const _brand = AppColors.primary;

  void _handleStudioNavigate(String target) {
    switch (target) {
      case 'company':
        setState(() {
          _tabIndex = 0;
          _step = 1;
        });
        break;
      case 'branch':
        setState(() {
          _tabIndex = 0;
          _step = 2;
        });
        break;
      case 'queue':
        setState(() {
          _tabIndex = 0;
          _step = 3;
        });
        break;
      case 'reserve':
        setState(() => _tabIndex = 1);
        break;
      case 'notifications':
        setState(() => _tabIndex = 2);
        break;
      case 'profile':
        setState(() => _tabIndex = 3);
        break;
    }
  }

  int _tabIndex = 0; // 0: queue, 1: reserve, 2: notifications, 3: profile
  int _step = 1; // 1: company, 2: branch, 3: service
  String _selectedCompanyId = '';
  String _selectedBranchId = '';

  final _codeCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final _guestCtrl = TextEditingController();
  final _cardCtrl = TextEditingController();

  bool _receptionistMode = false;
  bool _busy = false;
  String? _errorMsg;
  String? _resSuccess;

  String _resServiceId = '';
  String _resDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  String _resSlot = '10:30';

  static const _timeSlots = ['09:30', '10:00', '10:30', '11:00', '14:00', '15:00', '16:00'];

  @override
  void initState() {
    super.initState();
    _selectedCompanyId = widget.user.selectedCompanyId ?? '';
    _selectedBranchId = widget.user.selectedBranchId ?? '';
    if (_selectedCompanyId.isNotEmpty && _selectedBranchId.isNotEmpty) {
      _step = 3;
    } else if (_selectedCompanyId.isNotEmpty) {
      _step = 2;
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _searchCtrl.dispose();
    _guestCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  int _aheadCount(Ticket tk) {
    return widget.data.tickets.where((o) {
      return o.branchId == tk.branchId &&
          o.serviceId == tk.serviceId &&
          o.status == 'waiting' &&
          o.createdAt.compareTo(tk.createdAt) < 0;
    }).length;
  }

  Future<void> _findByCode(AppI18n t) async {
    setState(() => _errorMsg = null);
    try {
      final company = await widget.api.findCompanyByCode(_codeCtrl.text.trim().toUpperCase());
      setState(() {
        _selectedCompanyId = company.id;
        _selectedBranchId = '';
        _step = 2;
      });
    } catch (_) {
      setState(() => _errorMsg = t.companyNotFound);
    }
  }

  Future<void> _confirmBranch() async {
    if (_selectedCompanyId.isEmpty || _selectedBranchId.isEmpty) return;
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    try {
      final updated = await widget.api.updateProfile({
        'selectedCompanyId': _selectedCompanyId,
        'selectedBranchId': _selectedBranchId,
      });
      widget.onUserUpdate(updated);
      setState(() => _step = 3);
    } catch (e) {
      setState(() => _errorMsg = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _takeTicket(QueueService srv) async {
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    try {
      final guest = _receptionistMode && _guestCtrl.text.trim().isNotEmpty
          ? _guestCtrl.text.trim()
          : widget.user.fullName;
      await widget.api.issueTicket(
        companyId: _selectedCompanyId,
        branchId: _selectedBranchId,
        serviceId: srv.id,
        customerDisplayName: guest,
        source: _receptionistMode ? 'receptionist' : 'mobile',
      );
      if (_receptionistMode) _guestCtrl.clear();
      await widget.onRefresh();
    } catch (e) {
      setState(() => _errorMsg = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showSwitchServiceSheet(Ticket tk, AppI18n t) async {
    final options = widget.data.services
        .where((s) => s.branchId == tk.branchId && s.id != tk.serviceId && s.isActive)
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${t.switchService} (${tk.ticketNumber})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              if (options.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(t.noData, textAlign: TextAlign.center),
                )
              else
                ...options.map((srv) => ListTile(
                      leading: Text(srv.prefix,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: _brand, fontFamily: 'monospace')),
                      title: Text(srv.localizedName(widget.lang)),
                      trailing: const Icon(Icons.arrow_forward_rounded, size: 18),
                      onTap: () async {
                        Navigator.pop(ctx);
                        try {
                          await widget.api.transferTicket(tk.id, srv.id);
                          await widget.onRefresh();
                        } catch (e) {
                          setState(() => _errorMsg = e.toString().replaceFirst('Exception: ', ''));
                        }
                      },
                    )),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: () => Navigator.pop(ctx), child: Text(t.cancel)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editServerUrl(AppI18n t) async {
    final ctrl = TextEditingController(text: widget.api.baseUrl);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.serverUrl),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t.cancel)),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(t.save)),
        ],
      ),
    );
    if (updated != null && updated.isNotEmpty) {
      await widget.onServerUrlChanged(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppI18n(widget.lang);
    final myNotifications = widget.data.notifications.where((n) => n.recipientUid == widget.user.id).toList();
    final unreadCount = myNotifications.where((n) => !n.read).length;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${t.welcomeBack}, ${widget.user.fullName}',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            const Text(
              'Queue Manager',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Tooltip(
              message: widget.wsConnected ? t.liveConnected : t.reconnecting,
              child: Icon(
                Icons.circle,
                size: 10,
                color: widget.wsConnected ? AppColors.success : AppColors.warning,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: IndexedStack(
          index: _tabIndex,
          children: [
            _buildQueueTab(t),
            _buildReserveTab(t),
            _buildNotificationsTab(t, myNotifications, unreadCount),
            _buildProfileTab(t),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primarySoft,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.confirmation_number_outlined),
            selectedIcon: const Icon(Icons.confirmation_number, color: _brand),
            label: t.ticketsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month, color: _brand),
            label: t.reserveTab,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications, color: _brand),
            ),
            label: t.notificationsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person, color: _brand),
            label: t.profileTab,
          ),
        ],
      ),
    );
  }

  Widget _buildQueueTab(AppI18n t) {
    final activeCompanies = widget.data.companies
        .where((c) => c.status == 'active' || c.status == 'pending')
        .toList();
    final q = _searchCtrl.text.trim().toLowerCase();
    final filteredCompanies = q.isEmpty
        ? activeCompanies
        : activeCompanies
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.code.toLowerCase().contains(q) ||
                c.city.toLowerCase().contains(q))
            .toList();

    final selectedCompany = widget.data.companies.where((c) => c.id == _selectedCompanyId).firstOrNull;
    final companyBranches = widget.data.branches
        .where((b) => b.companyId == _selectedCompanyId && b.isActive)
        .toList();
    final selectedBranch = widget.data.branches.where((b) => b.id == _selectedBranchId).firstOrNull;
    final branchServices = widget.data.services
        .where((s) => s.branchId == _selectedBranchId && s.isActive)
        .toList();

    final myTickets = widget.data.tickets
        .where((tk) =>
            tk.customerUid == widget.user.id &&
            (tk.status == 'waiting' || tk.status == 'called' || tk.status == 'serving'))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final hasActive = myTickets.isNotEmpty && !_receptionistMode;

    Widget buildActiveTicketsSection() {
      if (myTickets.isEmpty) return const SizedBox.shrink();
      return Column(
        children: myTickets.map((tk) {
          final isCalled = tk.status == 'called' || tk.status == 'serving';
          final ahead = _aheadCount(tk);
          final srv = widget.data.services.where((s) => s.id == tk.serviceId).firstOrNull;
          final estWait = ahead * (srv?.estimatedMinutes ?? 6);
          final cmp = widget.data.companies.where((c) => c.id == tk.companyId).firstOrNull;
          final br = widget.data.branches.where((b) => b.id == tk.branchId).firstOrNull;

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isCalled ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
              border: Border.all(color: isCalled ? AppColors.primary : AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${t.yourTicket} · ${t.ticketStatusLabel(tk.status)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isCalled ? AppColors.primarySoft : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tk.ticketNumber,
                            style: TextStyle(
                              fontSize: StudioLayoutConfig.ticketFontSize,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'monospace',
                              color: isCalled ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            tk.serviceName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isCalled ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          if (cmp != null || br != null)
                            Text(
                              '${cmp?.name ?? ''}${br != null ? ' · ${br.name}' : ''}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isCalled ? AppColors.primarySoft : AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (isCalled)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(t.assignedDesk, style: const TextStyle(fontSize: 11, color: AppColors.primarySoft)),
                          Text(
                            tk.deskName.isNotEmpty ? tk.deskName : 'Masa 01',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.amberAccent,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                if (!isCalled) ...[
                  const Divider(height: 24),
                  Row(
                    children: [
                      Text('${t.waitingAhead}: ', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      Text('$ahead', style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'monospace')),
                      const SizedBox(width: 20),
                      const Icon(Icons.schedule, size: 15, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text('~$estWait ${t.min}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showSwitchServiceSheet(tk, t),
                        icon: const Icon(Icons.swap_horiz, size: 16),
                        label: Text(t.switchService, style: const TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isCalled ? Colors.white : AppColors.textPrimary,
                          side: BorderSide(color: isCalled ? Colors.white38 : AppColors.border),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await widget.api.cancelTicket(tk.id);
                          await widget.onRefresh();
                        },
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: Text(t.cancelTicket, style: const TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isCalled ? AppColors.danger : AppColors.danger.withAlpha(24),
                          foregroundColor: isCalled ? Colors.white : AppColors.danger,
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    final List<Widget> stepWidgets = [];
    if (_step == 1) {
      final order = StudioLayoutConfig.orderFor('company', const ['core:company_code', 'core:company_list']);
      for (final id in order) {
        if (!StudioLayoutConfig.isVisible(id)) continue;
        if (id == 'core:company_code') {
          stepWidgets.add(Card(
            elevation: 0,
            color: AppColors.surface,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.companyCode, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _codeCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: t.enterCompanyCode,
                            isDense: true,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () => _findByCode(t),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                          child: Text(t.next),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ));
        } else if (id == 'core:company_list') {
          stepWidgets.add(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.selectFromList, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 8),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: t.search,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              ...filteredCompanies.map((cmp) => Card(
                    elevation: 0,
                    color: AppColors.surface,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primarySoft,
                        child: Icon(
                          cmp.sector == 'hospital'
                              ? Icons.local_hospital_outlined
                              : cmp.sector == 'post'
                                  ? Icons.local_post_office_outlined
                                  : Icons.account_balance_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(cmp.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${cmp.code} · ${t.sectorLabel(cmp.sector)} · ${cmp.city}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => setState(() {
                        _selectedCompanyId = cmp.id;
                        _selectedBranchId = '';
                        _step = 2;
                      }),
                    ),
                  )),
            ],
          ));
        } else {
          final custom = StudioBlocksRenderer.buildById(context, 'company', id, onNavigate: _handleStudioNavigate);
          if (custom != null) stepWidgets.add(custom);
        }
      }
    } else if (_step == 2 && selectedCompany != null) {
      final order = StudioLayoutConfig.orderFor(
        'branch',
        const ['core:branch_header', 'core:branch_list', 'core:branch_next'],
      );
      for (final id in order) {
        if (!StudioLayoutConfig.isVisible(id)) continue;
        if (id == 'core:branch_header') {
          stepWidgets.add(Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(selectedCompany.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(t.selectBranch, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ));
        } else if (id == 'core:branch_list') {
          stepWidgets.add(Column(
            children: companyBranches.map((br) {
              final selected = _selectedBranchId == br.id;
              return Card(
                elevation: 0,
                color: selected ? AppColors.primarySoft : AppColors.surface,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
                  side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
                ),
                child: ListTile(
                  title: Text(br.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${br.address} · ${br.workingHours}'),
                  trailing: selected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                  onTap: () => setState(() => _selectedBranchId = br.id),
                ),
              );
            }).toList(),
          ));
        } else if (id == 'core:branch_next') {
          stepWidgets.add(Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _selectedBranchId.isEmpty || _busy ? null : _confirmBranch,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                icon: const Icon(Icons.arrow_forward),
                label: Text(t.next),
              ),
            ),
          ));
        } else {
          final custom = StudioBlocksRenderer.buildById(context, 'branch', id, onNavigate: _handleStudioNavigate);
          if (custom != null) stepWidgets.add(custom);
        }
      }
    } else if (_step == 3 && selectedBranch != null) {
      final order = StudioLayoutConfig.orderFor('queue', const ['core:ticket_card', 'core:services_list']);
      for (final id in order) {
        if (!StudioLayoutConfig.isVisible(id)) continue;
        if (id == 'core:ticket_card') {
          stepWidgets.add(buildActiveTicketsSection());
        } else if (id == 'core:services_list') {
          stepWidgets.add(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${selectedCompany?.name ?? ''} · ${selectedBranch.name}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              Text(selectedBranch.address, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 10),
              if (widget.user.role != 'customer') ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.receptionistMode, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _receptionistMode,
                  onChanged: (v) => setState(() => _receptionistMode = v),
                ),
                if (_receptionistMode)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: _guestCtrl,
                      decoration: InputDecoration(
                        labelText: t.guestName,
                        filled: true,
                        fillColor: AppColors.surface,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
              ],
              if (hasActive)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withAlpha(24),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.warning.withAlpha(110)),
                  ),
                  child: Text(t.activeTicketWarning, style: const TextStyle(color: AppColors.warning, fontSize: 12)),
                ),
              ...branchServices.map((srv) {
                final waiting = widget.data.tickets
                    .where((tk) => tk.serviceId == srv.id && tk.status == 'waiting')
                    .length;
                return Card(
                  elevation: 0,
                  color: AppColors.surface,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    enabled: !_busy && !hasActive,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    title: Row(
                      children: [
                        Text(srv.prefix,
                            style: const TextStyle(
                                fontFamily: 'monospace', fontWeight: FontWeight.w800, color: AppColors.primary)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(srv.localizedName(widget.lang),
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    subtitle: Text('$waiting ${t.waitingCount} · ~${srv.estimatedMinutes} ${t.min}'),
                    trailing: const CircleAvatar(
                      backgroundColor: AppColors.primarySoft,
                      child: Icon(Icons.confirmation_number_outlined, color: AppColors.primary),
                    ),
                    onTap: _busy || hasActive ? null : () => _takeTicket(srv),
                  ),
                );
              }),
            ],
          ));
        } else {
          final custom = StudioBlocksRenderer.buildById(context, 'queue', id, onNavigate: _handleStudioNavigate);
          if (custom != null) stepWidgets.add(custom);
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_errorMsg != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.danger.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.danger.withAlpha(80)),
            ),
            child: Text(_errorMsg!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
          ),
        ],
        if (_step > 1)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _step = _step == 3 ? 2 : 1),
              icon: const Icon(Icons.chevron_left),
              label: Text(_step == 3 ? t.selectBranch : t.selectCompany),
            ),
          ),
        if (_step != 3) buildActiveTicketsSection(),
        ...stepWidgets,
      ],
    );
  }

  Widget _buildReserveTab(AppI18n t) {
    final branchServices = widget.data.services
        .where((s) => s.branchId == _selectedBranchId && s.isActive)
        .toList();
    final serviceOptions = branchServices.isNotEmpty ? branchServices : widget.data.services;
    if (_resServiceId.isEmpty && serviceOptions.isNotEmpty) {
      _resServiceId = serviceOptions.first.id;
    }
    final activeSrv = serviceOptions.where((s) => s.id == _resServiceId).firstOrNull;
    final myReservations = widget.data.reservations
        .where((r) => r.customerUid == widget.user.id)
        .toList();

    final order = StudioLayoutConfig.orderFor('reserve', const ['core:reserve_form', 'core:reserve_list']);
    final List<Widget> children = [];

    for (final id in order) {
      if (!StudioLayoutConfig.isVisible(id)) continue;
      if (id == 'core:reserve_form') {
        children.add(Card(
          elevation: 0,
          color: AppColors.surface,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.makeReservation, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: serviceOptions.any((s) => s.id == _resServiceId) ? _resServiceId : null,
                  isExpanded: true,
                  items: serviceOptions
                      .map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              '${s.prefix} · ${s.localizedName(widget.lang)} (${s.feeAzn > 0 ? '${s.feeAzn.toStringAsFixed(0)} AZN' : t.free})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _resServiceId = v ?? ''),
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.tryParse(_resDate) ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 60)),
                          );
                          if (picked != null) {
                            setState(() => _resDate = DateFormat('yyyy-MM-dd').format(picked));
                          }
                        },
                        icon: const Icon(Icons.date_range, size: 18),
                        label: Text(_resDate),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _resSlot,
                        items: _timeSlots
                            .map((sl) => DropdownMenuItem(value: sl, child: Text(sl)))
                            .toList(),
                        onChanged: (v) => setState(() => _resSlot = v ?? '10:30'),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                if ((activeSrv?.feeAzn ?? 0) > 0) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(t.inAppPayment, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            Text('${activeSrv!.feeAzn.toStringAsFixed(0)} AZN',
                                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _cardCtrl,
                          maxLength: 4,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: t.cardLast4Hint,
                            counterText: '',
                            filled: true,
                            fillColor: AppColors.surface,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_resSuccess != null) ...[
                  const SizedBox(height: 10),
                  Text(_resSuccess!, style: const TextStyle(color: AppColors.success, fontSize: 12)),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _busy || _resServiceId.isEmpty
                        ? null
                        : () async {
                            setState(() {
                              _busy = true;
                              _resSuccess = null;
                            });
                            try {
                              final r = await widget.api.createReservation(
                                serviceId: _resServiceId,
                                date: _resDate,
                                timeSlot: _resSlot,
                                customerDisplayName: widget.user.fullName,
                              );
                              setState(() {
                                _resSuccess =
                                    '${r.date} ${r.timeSlot}${r.paymentStatus == 'paid' ? ' (${r.paymentRef})' : ''} ✓';
                                _cardCtrl.clear();
                              });
                              await widget.onRefresh();
                            } catch (e) {
                              setState(() => _errorMsg = e.toString().replaceFirst('Exception: ', ''));
                            } finally {
                              if (mounted) setState(() => _busy = false);
                            }
                          },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    child: Text(t.payAndConfirm),
                  ),
                ),
              ],
            ),
          ),
        ));
      } else if (id == 'core:reserve_list') {
        children.add(Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${t.myReservations} (${myReservations.length})',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (myReservations.isEmpty)
              Card(
                elevation: 0,
                color: AppColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(t.noData, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                ),
              )
            else
              ...myReservations.map((r) => Card(
                    elevation: 0,
                    color: AppColors.surface,
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: ListTile(
                      title: Text(r.serviceName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '${r.date} ${r.timeSlot} · ${r.paymentStatus == 'paid' ? '${r.amountAzn.toStringAsFixed(0)} AZN' : t.free}',
                      ),
                      trailing: r.status == 'confirmed'
                          ? TextButton(
                              onPressed: () async {
                                await widget.api.cancelReservation(r.id);
                                await widget.onRefresh();
                              },
                              child: Text(t.cancel, style: const TextStyle(color: AppColors.danger)),
                            )
                          : Text(r.status, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ),
                  )),
          ],
        ));
      } else {
        final custom = StudioBlocksRenderer.buildById(context, 'reserve', id, onNavigate: _handleStudioNavigate);
        if (custom != null) children.add(custom);
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    );
  }

  Widget _buildNotificationsTab(AppI18n t, List<NotificationItem> list, int unreadCount) {
    final order = StudioLayoutConfig.orderFor(
      'notifications',
      const ['core:notifications_header', 'core:notifications_list'],
    );
    final List<Widget> children = [];

    for (final id in order) {
      if (!StudioLayoutConfig.isVisible(id)) continue;
      if (id == 'core:notifications_header') {
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(t.notifications, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              if (unreadCount > 0)
                TextButton(
                  onPressed: () async {
                    for (final n in list.where((x) => !x.read)) {
                      await widget.api.markNotificationRead(n.id);
                    }
                    await widget.onRefresh();
                  },
                  child: Text(t.markAllRead),
                ),
            ],
          ),
        ));
      } else if (id == 'core:notifications_list') {
        if (list.isEmpty) {
          children.add(Card(
            elevation: 0,
            color: AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(t.noData, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
            ),
          ));
        } else {
          children.addAll(list.map((n) => Card(
                elevation: 0,
                color: n.read ? AppColors.surface : AppColors.primarySoft,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: ListTile(
                  title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(n.message, style: const TextStyle(fontSize: 12)),
                  onTap: () async {
                    if (!n.read) {
                      await widget.api.markNotificationRead(n.id);
                      await widget.onRefresh();
                    }
                  },
                ),
              )));
        }
      } else {
        final custom = StudioBlocksRenderer.buildById(context, 'notifications', id, onNavigate: _handleStudioNavigate);
        if (custom != null) children.add(custom);
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    );
  }

  Widget _buildProfileTab(AppI18n t) {
    final order = StudioLayoutConfig.orderFor('profile', const ['core:profile_card']);
    final List<Widget> children = [];

    for (final id in order) {
      if (!StudioLayoutConfig.isVisible(id)) continue;
      if (id == 'core:profile_card') {
        children.add(Card(
          elevation: 0,
          color: AppColors.surface,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(StudioLayoutConfig.cardRadius),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.user.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  '${widget.user.phone ?? ''} · ${widget.user.email ?? ''}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 18),
                Row(
                  children: ['az', 'en', 'ru'].map((l) {
                    final active = widget.lang == l;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: OutlinedButton(
                          onPressed: () async {
                            widget.onChangeLang(l);
                            try {
                              await widget.api.updateProfile({'preferredLang': l});
                            } catch (_) {}
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: active ? AppColors.primary : AppColors.surface,
                            foregroundColor: active ? Colors.white : AppColors.textPrimary,
                          ),
                          child: Text(l.toUpperCase()),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.notifications_active_outlined,
                    color: widget.pushService.firebaseReady ? AppColors.success : AppColors.warning,
                  ),
                  title: Text(t.pushNotifications, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text(widget.pushService.statusMessage, style: const TextStyle(fontSize: 11)),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.dns_outlined, color: AppColors.primary),
                  title: Text(t.serverUrl, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text(widget.api.baseUrl, style: const TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.edit_outlined, size: 18),
                  onTap: () => _editServerUrl(t),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => setState(() {
                    _selectedCompanyId = '';
                    _selectedBranchId = '';
                    _step = 1;
                    _tabIndex = 0;
                  }),
                  child: Text(t.selectCompany),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout, size: 18),
                  label: Text(t.signOut),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger.withAlpha(20),
                    foregroundColor: AppColors.danger,
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
        ));
      } else {
        final custom = StudioBlocksRenderer.buildById(context, 'profile', id, onNavigate: _handleStudioNavigate);
        if (custom != null) children.add(custom);
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    );
  }
}
