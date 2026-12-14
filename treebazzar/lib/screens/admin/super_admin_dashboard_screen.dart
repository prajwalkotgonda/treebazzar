import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/nursery_model.dart';
import '../../models/report_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/distance_badge.dart';
import '../../widgets/language_switch_button.dart';
import '../role_selection_screen.dart';
import 'admin_ads_view.dart';
import 'admin_subscriptions_view.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  State<SuperAdminDashboardScreen> createState() => _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TreeBazzarProvider>(context, listen: false).refreshReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final allNurseries = provider.nurseries;
    final reports = provider.reports;

    final pendingNurseries = allNurseries.where((n) => n.status == NurseryStatus.pending).toList();
    final approvedNurseries = allNurseries.where((n) => n.status == NurseryStatus.approved).toList();
    final suspendedNurseries = allNurseries.where((n) => n.status == NurseryStatus.suspended).toList();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
            tooltip: s.t("मागे जा", "Back"),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
              );
            },
          ),
          title: Text(
            s.t("ट्री बाजार™ मुख्य ॲडमिन पॅनल", "Tree Bazaar™ Super Admin"),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          actions: [
            const LanguageSwitchButton(isCompact: true),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.redAccent, size: 20),
              tooltip: s.logout,
              onPressed: () {
                provider.logout();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                );
              },
            ),
          ],
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMedium,
            indicatorColor: AppColors.primary,
            isScrollable: true,
            tabs: [
              Tab(
                text: "${s.t('रोपवाटिका पडताळणी', 'Nurseries')} (${pendingNurseries.length})",
                icon: const Icon(Icons.verified_user_outlined, size: 18),
              ),
              Tab(
                text: "${s.t('ग्राहक तक्रारी', 'Reports')} (${reports.length})",
                icon: const Icon(Icons.report_problem_outlined, size: 18),
              ),
              Tab(
                text: s.t('सबस्क्रिप्शन व पेमेंट्स', 'Subscriptions'),
                icon: const Icon(Icons.workspace_premium_outlined, size: 18),
              ),
              Tab(
                text: s.t('जाहिराती व बॅनर', 'Ads & Banners'),
                icon: const Icon(Icons.campaign_outlined, size: 18),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Nurseries Verification & Suspension
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (pendingNurseries.isNotEmpty) ...[
                  Text(
                    "${s.t('मंजुरीसाठी प्रलंबित रोपवाटिका', 'Pending Approval')} (${pendingNurseries.length})",
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.orange),
                  ),
                  const SizedBox(height: 8),
                  ...pendingNurseries.map((n) => _buildNurseryAdminCard(context, provider, n)),
                  const SizedBox(height: 20),
                ],

                Text(
                  "${s.t('प्रमाणित व मंजूर रोपवाटिका', 'Approved Nurseries')} (${approvedNurseries.length})",
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                ...approvedNurseries.map((n) => _buildNurseryAdminCard(context, provider, n)),

                if (suspendedNurseries.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    "${s.t('निलंबित रोपवाटिका', 'Suspended Nurseries')} (${suspendedNurseries.length})",
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                  ...suspendedNurseries.map((n) => _buildNurseryAdminCard(context, provider, n)),
                ],
              ],
            ),

            // Tab 2: Customer Reports Review
            reports.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 50, color: AppColors.success),
                          const SizedBox(height: 12),
                          Text(
                            s.t("कोणतीही तक्रार प्रलंबित नाही", "No pending reports"),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: reports.length,
                    itemBuilder: (ctx, idx) {
                      final rep = reports[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: rep.status == ReportStatus.pending ? Colors.orange.shade50 : Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: rep.status == ReportStatus.pending ? Colors.orange : Colors.green,
                                      ),
                                    ),
                                    child: Text(
                                      rep.status.name.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: rep.status == ReportStatus.pending ? Colors.orange.shade900 : Colors.green.shade900,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "${rep.createdAt.day}/${rep.createdAt.month} ${rep.createdAt.hour}:${rep.createdAt.minute.toString().padLeft(2, '0')}",
                                    style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                rep.getReasonLabel(s.lang),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.redAccent),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${s.t('लक्ष्य', 'Target')}: ${rep.targetTitle} (${rep.nurseryName})",
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                              ),
                              if (rep.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  rep.description,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                "${s.t('तक्रारदार', 'Reporter')}: ${rep.reporterName} (${rep.reporterPhone})",
                                style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (rep.status == ReportStatus.pending) ...[
                                    TextButton(
                                      onPressed: () {
                                        provider.updateReportStatus(rep.id, ReportStatus.dismissed);
                                      },
                                      child: Text(s.t("फेटाळा (Dismiss)", "Dismiss"), style: const TextStyle(color: Colors.grey)),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () {
                                        provider.updateReportStatus(rep.id, ReportStatus.resolved);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: Text(s.t("निवारण करा (Resolve)", "Resolve")),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // Tab 3: Nursery Subscriptions & Payments
            const AdminSubscriptionsView(),

            // Tab 4: Advertisements & Sponsored Banners
            const AdminAdsView(),
          ],
        ),
      ),
    );
  }

  Widget _buildNurseryAdminCard(BuildContext context, TreeBazzarProvider provider, Nursery n) {
    final s = provider.s;
    final isMr = s.isMr;
    final dist = provider.getDistanceToNursery(n);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    n.getName(isMr),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                ),
                DistanceBadge(distanceKm: dist, isCompact: true),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "${provider.s.ownerLabel}: ${n.getOwnerName(isMr)} • 📞 ${n.phone}",
              style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
            ),
            Text(
              "${n.getAddress(isMr)}, ${n.getCity(isMr)}",
              style: const TextStyle(fontSize: 12, color: AppColors.textLight),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    "ID: ${n.id}",
                    style: const TextStyle(fontSize: 10, color: Color(0xFF1E5631), fontWeight: FontWeight.bold),
                  ),
                ),
                if (n.ownerUid.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "UID: ${n.ownerUid}",
                      style: const TextStyle(fontSize: 10, color: Color(0xFF1565C0), fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (n.status != NurseryStatus.approved)
                  ElevatedButton.icon(
                    onPressed: () {
                      provider.adminApproveNursery(n.id);
                    },
                    icon: const Icon(Icons.check, size: 16),
                    label: Text(s.t("मंजूर करा (Approve)", "Approve")),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                if (n.status == NurseryStatus.approved) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      provider.adminSuspendNursery(n.id);
                    },
                    icon: const Icon(Icons.block, size: 16, color: Colors.redAccent),
                    label: Text(s.t("निलंबित करा (Suspend)", "Suspend"), style: const TextStyle(color: Colors.redAccent)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.redAccent)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
