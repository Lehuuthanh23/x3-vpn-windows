import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/pages/server_selection/server_selection_logic.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'package:x3vpn/widgets/base_page.dart';

class ServerSelectionScreen extends GetView<ServerSelectionLogic> {
  const ServerSelectionScreen({super.key});

  BuildContext get _themeContext => Get.context!;

  bool get _isConnecting => controller.isConnecting;
  bool get _isLoading => controller.isLoading;
  List<NodeVPN> get _servers => controller.servers;
  String? get _errorMessage => controller.errorMessage;

  Future<void> _loadServers() => controller.loadServers();

  Future<void> _handleServerSelect(NodeVPN server) =>
      controller.selectServer(Get.context!, server);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ServerSelectionLogic>(
      builder: (_) => BasePage(
        backgroundColor: _themeContext.appColors.pageBottom,
        showLeading: true,
        onLeadingTap: AppNavigator.back,
        titleWidget: _buildModernTitle(),
        body: DecoratedBox(
          decoration:
              BoxDecoration(gradient: _themeContext.appColors.pageGradient),
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildModernTitle() {
    return Row(
      children: [
        // Location flag
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _themeContext.appColors.cardLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _themeContext.appColors.textSecondary.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              controller.location.flag,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Location name and server count
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.location.name,
                style: TextStyle(
                  color: _themeContext.appColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${_servers.length} servers available',
                style: TextStyle(
                  color: _themeContext.appColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(Get.context!);
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(_themeContext.appColors.cyan),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.loadingApplications,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red[400],
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.connectionFailed,
                style: TextStyle(
                  color: _themeContext.appColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: _themeContext.appColors.textSecondary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: l10n.retry,
                fullWidth: false,
                onPressed: _loadServers,
                backgroundColor: _themeContext.appColors.primary,
                foregroundColor: Theme.of(_themeContext).colorScheme.onPrimary,
              ),
            ],
          ),
        ),
      );
    }

    if (_servers.isEmpty) {
      return Center(
        child: Text(
          l10n.noServersFound,
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return _buildServerList();
  }

  /// 📋 Clean Server List
  Widget _buildServerList() {
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: _servers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final server = _servers[index];
        return _buildServerCard(server, index);
      },
    );
  }

  /// 🃏 Individual Server Card (spacious and clean)
  Widget _buildServerCard(NodeVPN server, int index) {
    final isSelected = controller.currentSelectedLocation.serverId ==
        controller.location.serverId;

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? _themeContext.appColors.success.withOpacity(0.12)
            : _themeContext.appColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? _themeContext.appColors.success.withOpacity(0.45)
              : _themeContext.appColors.textSecondary.withOpacity(0.16),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isConnecting ? null : () => _handleServerSelect(server),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Server info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Server name
                      Text(
                        server.displayNameWithLocation(
                          controller.location.name,
                          index,
                        ),
                        style: TextStyle(
                          color: _themeContext.appColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Server stats row
                      Row(
                        children: [
                          // Ping
                          _buildStatChip(
                            text: 'Ping',
                            label: server.ping != null
                                ? '${server.ping}ms'
                                : 'N/A',
                            color: server.ping != null
                                ? _getPingColor(server.ping!)
                                : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ],
                  ),
                ),

                // Connect button
                if (_isConnecting) ...[
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
                    ),
                  ),
                ] else ...[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00D4FF), Color(0xFF5B73FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00D4FF).withOpacity(0.3),
                          blurRadius: 8,
                          spreadRadius: 0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🏷️ Status Chip Widget
  Widget _buildStatChip({
    required String text,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// 🎨 Ping color mapping
  Color _getPingColor(int ping) {
    if (ping < 200) return const Color(0xFF2ECC71);
    if (ping < 300) return const Color(0xFFF39C12);
    if (ping < 600) return const Color(0xFFE74C3C);
    return const Color(0xFFE74C3C);
  }

  /// 🔗 Handle server selection
}
