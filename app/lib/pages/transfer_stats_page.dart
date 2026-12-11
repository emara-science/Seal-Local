import 'package:flutter/material.dart';
import 'package:localsend_app/provider/receive_history_provider.dart';
import 'package:localsend_app/provider/send_history_provider.dart';
import 'package:localsend_isolates/util/file_size_helper.dart';
import 'package:refena_flutter/refena_flutter.dart';

class TransferStatsPage extends StatelessWidget {
  const TransferStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sends = context.watch(sendHistoryProvider);
    final receives = context.watch(receiveHistoryProvider);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final sentBytes = sends.fold<int>(0, (sum, item) => sum + ((item['totalBytes'] as num?)?.toInt() ?? 0));
    final receivedBytes = receives.fold<int>(0, (sum, item) => sum + item.fileSize);
    final sentFiles = sends.fold<int>(0, (sum, item) => sum + ((item['successfulFiles'] as num?)?.toInt() ?? 0));
    final failedFiles = sends.fold<int>(0, (sum, item) => sum + ((item['failedFiles'] as num?)?.toInt() ?? 0));
    final completedSessions = sends.where((item) => item['status'] == 'completed').length;
    final failedSessions = sends.where((item) => item['status'] == 'failed').length;
    final canceledSessions = sends.where((item) => item['status'] == 'canceled').length;

    String tr(String ar, String en) => isArabic ? ar : en;
    Widget metric(String label, String value, IconData icon) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Icon(icon, size: 22), const SizedBox(height: 8), Text(value, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 4), Text(label, style: Theme.of(context).textTheme.bodySmall)],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(tr('إحصائيات النقل', 'Transfer statistics'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(tr('ملخص النقل المحفوظ على هذا الجهاز', 'Transfer summary saved on this device'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(children: [metric(tr('جلسات إرسال', 'Send sessions'), '${sends.length}', Icons.send), metric(tr('عناصر مستلمة', 'Received items'), '${receives.length}', Icons.download)]),
          Row(children: [metric(tr('حجم الإرسال', 'Data sent'), sentBytes.asReadableFileSize, Icons.upload), metric(tr('حجم الاستلام', 'Data received'), receivedBytes.asReadableFileSize, Icons.download_done)]),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('نتائج الإرسال', 'Sending outcomes'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _StatLine(label: tr('جلسات مكتملة', 'Completed sessions'), value: '$completedSessions', icon: Icons.check_circle_outline),
            _StatLine(label: tr('جلسات بها أخطاء', 'Sessions with errors'), value: '$failedSessions', icon: Icons.error_outline),
            _StatLine(label: tr('جلسات ملغاة', 'Canceled sessions'), value: '$canceledSessions', icon: Icons.cancel_outlined),
            _StatLine(label: tr('ملفات أُرسلت بنجاح', 'Files sent successfully'), value: '$sentFiles', icon: Icons.file_upload_outlined),
            _StatLine(label: tr('ملفات فشل إرسالها', 'Files that failed'), value: '$failedFiles', icon: Icons.warning_amber_outlined),
          ]))),
          const SizedBox(height: 12),
          Text(tr('آخر عمليات الإرسال', 'Recent outgoing transfers'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (sends.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(tr('لا توجد عمليات إرسال محفوظة بعد.', 'No outgoing transfers saved yet.'))))
          else
            ...sends.take(50).map((item) {
              final timestamp = DateTime.tryParse(item['timestamp'] as String? ?? '')?.toLocal();
              final status = item['status'];
              final statusLabel = status == 'completed' ? tr('مكتمل', 'Completed') : status == 'failed' ? tr('به أخطاء', 'With errors') : tr('ملغي', 'Canceled');
              final bytes = ((item['totalBytes'] as num?)?.toInt() ?? 0).asReadableFileSize;
              final files = (item['files'] as List<dynamic>? ?? const []);
              return Card(
                child: ExpansionTile(
                  leading: Icon(status == 'completed' ? Icons.check_circle : status == 'failed' ? Icons.error : Icons.cancel),
                  title: Text('${item['target'] ?? tr('جهاز غير معروف', 'Unknown device')}'),
                  subtitle: Text('${item['fileCount'] ?? 0} ${tr('ملف', 'files')} • $bytes • ${timestamp?.toString().split('.').first ?? ''}'),
                  trailing: Text(statusLabel),
                  children: files.map((rawFile) {
                    final file = (rawFile as Map).cast<String, dynamic>();
                    final fileStatus = file['status'];
                    final fileStatusLabel = fileStatus == 'finished'
                        ? tr('تم', 'Sent')
                        : fileStatus == 'failed'
                            ? tr('فشل', 'Failed')
                            : fileStatus == 'sending'
                                ? tr('جارٍ الإرسال', 'Sending')
                                : tr('لم يكتمل', 'Not completed');
                    final size = ((file['size'] as num?)?.toInt() ?? 0).asReadableFileSize;
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.insert_drive_file_outlined, size: 18),
                      title: Text('${file['name'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(size),
                      trailing: Text(fileStatusLabel),
                    );
                  }).toList(),
                ),
              );
            }),
          const SizedBox(height: 12),
          Text(tr('ملاحظة: الإحصائيات تعتمد على السجلات المحفوظة. سجل الاستلام الحالي يحتفظ بآخر 30 عنصرًا، وسجل الإرسال يحتفظ بآخر 500 جلسة.', 'Note: statistics are based on retained history. Receive history currently keeps the latest 30 entries; outgoing history keeps the latest 500 sessions.'), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatLine({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [Icon(icon, size: 18), const SizedBox(width: 10), Expanded(child: Text(label)), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))]),
  );
}
