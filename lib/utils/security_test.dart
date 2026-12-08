import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/kos_service.dart';

Future<List<String>> securityTest(
  String kosIdMilikUserA, {
  String fakeOwnerId = '00000000-0000-0000-0000-000000000000',
}) async {
  final logs = <String>[];
  final kos = KosService();

  // 1. User B mencoba mengubah data User A -> harus DENIED
  final updated = await kos.update(kosIdMilikUserA, {'name': 'DIUBAH USER B'});
  final updateMsg = updated
      ? '[FAIL] User B berhasil mengubah data User A'
      : '[PASS] UPDATE ditolak oleh RLS';
  debugPrint(updateMsg);
  logs.add(updateMsg);

  // 2. User B mencoba menghapus data User A -> harus DENIED
  final deleted = await kos.delete(kosIdMilikUserA);
  final deleteMsg = deleted
      ? '[FAIL] User B berhasil menghapus data User A'
      : '[PASS] DELETE ditolak oleh RLS';
  debugPrint(deleteMsg);
  logs.add(deleteMsg);

  // 3. User B mencoba INSERT atas nama User A -> harus ERROR 42501
  try {
    await Supabase.instance.client.from('kos').insert({
      'owner_id': fakeOwnerId,
      'name': 'Kos palsu',
    });
    const failMsg = '[FAIL] INSERT atas nama user lain berhasil';
    debugPrint(failMsg);
    logs.add(failMsg);
  } on PostgrestException catch (e) {
    final passMsg = '[PASS] INSERT ditolak: ${e.code} - ${e.message}';
    debugPrint(passMsg);
    logs.add(passMsg);
  }

  return logs;
}
