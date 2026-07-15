import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../core/translations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardView extends StatelessWidget {
  DashboardView({super.key});

  final SupabaseService _supabaseService = SupabaseService();
  final _supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trans = AppTranslations.of(context); // ✅ استدعاء المترجم

    return Scaffold(
      appBar: AppBar(
        title: Text(
          trans.translate('dashboard_title'), // ✅ تعريب العنوان
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
              await _supabase.auth.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/landing');
              }
            },
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: trans.translate('logout'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  trans.translate('monitored_list'), // ✅ تعريب "قائمة العناوين"
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _supabaseService.getMonitoredTargets(), // [cite: 110]
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    ); // [cite: 111]
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        '${trans.translate('invalid_ip_err', arg: snapshot.error.toString())}',
                        textAlign: TextAlign.center,
                      ),
                    ); // [cite: 113]
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Text(
                        trans.translate(
                          'no_targets',
                        ), // ✅ تعريب "لا توجد عناوين"
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                      ),
                    ); // [cite: 115]
                  }

                  final targets = snapshot.data!; // [cite: 116]
                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 350,
                          crossAxisSpacing: 16, // [cite: 118]
                          mainAxisSpacing: 16,
                          childAspectRatio: 2.2,
                        ),
                    itemCount: targets.length,
                    itemBuilder: (context, index) {
                      final target = targets[index];
                      final bool isBlocked = target['is_blocked'] ?? false;
                      final String address =
                          target['target_address']?.toString() ??
                          ''; // [cite: 120]
                      final String lastChecked =
                          target['last_checked_at']?.toString() ??
                          '-'; // [cite: 120]

                      return Card(
                        elevation: 2,
                        color: theme.cardColor, // [cite: 121]
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            12,
                          ), // [cite: 122]
                          side: BorderSide(
                            color: isBlocked
                                ? theme
                                      .colorScheme
                                      .error // [cite: 123]
                                : theme.colorScheme.secondary,
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16), // [cite: 124]
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start, // [cite: 125]
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment
                                    .spaceBetween, // [cite: 126]
                                children: [
                                  Expanded(
                                    child: Text(
                                      address, // [cite: 128]
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 18, // [cite: 129]
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8), // [cite: 131]
                                  // زر الحذف مع رسالة تأكيد مترجمة بالكامل 🗑️
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.redAccent,
                                      size: 20,
                                    ),
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: Text(
                                            trans.translate(
                                              'delete_confirm_title',
                                            ),
                                          ),
                                          content: Text(
                                            trans.translate(
                                              'delete_confirm_desc',
                                              arg: address,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: Text(
                                                trans.translate('cancel'),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: Text(
                                                trans.translate('delete'),
                                                style: const TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        try {
                                          await _supabaseService
                                              .deleteMonitoredTarget(
                                                target['id'],
                                              );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  trans.translate(
                                                    'deleted_success',
                                                  ),
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(e.toString()),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${trans.translate('last_checked')}: ${lastChecked.length >= 10 ? lastChecked.substring(0, 10) : lastChecked}', // [cite: 143]
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ), // [cite: 132, 133]
                                    decoration: BoxDecoration(
                                      color: isBlocked
                                          ? theme.colorScheme.error.withOpacity(
                                              0.1,
                                            ) // [cite: 135]
                                          : theme.colorScheme.secondary
                                                .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      isBlocked
                                          ? trans.translate('blocked')
                                          : trans.translate(
                                              'clean',
                                            ), // ✅ تعريب الحالة
                                      style: TextStyle(
                                        color: isBlocked
                                            ? theme
                                                  .colorScheme
                                                  .error // [cite: 139]
                                            : theme.colorScheme.secondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
