import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/kos_service.dart';
import '../services/notification_service.dart';
import '../services/profile_service.dart';
import '../utils/security_test.dart';
import '../widgets/role_guard.dart';
import 'kos_detail_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<UserProfile?> _profileFuture;
  late Future<List<Map<String, dynamic>>> _kosFuture;
  final _kosService = KosService();

  @override
  void initState() {
    super.initState();
    _profileFuture = ProfileService().getMyProfile();
    _kosFuture = _kosService.fetchAll();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationService.instance.init();
      await NotificationService.instance.setupInteractedMessage();
    });
  }

  void _reloadKos() {
    setState(() {
      _kosFuture = _kosService.fetchAll();
    });
  }

  Future<void> _logout() async {
    await AuthService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _showKosForm({Map<String, dynamic>? existing}) async {
    final nameC = TextEditingController(text: existing?['name']?.toString() ?? '');
    final addrC =
        TextEditingController(text: existing?['address']?.toString() ?? '');
    final priceC =
        TextEditingController(text: existing?['price']?.toString() ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Tambah Kos' : 'Edit Kos'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameC,
                decoration: const InputDecoration(labelText: 'Nama Kos'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: addrC,
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
              TextFormField(
                controller: priceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga / bulan'),
                validator: (v) => int.tryParse(v ?? '') == null
                    ? 'Masukkan angka valid'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final name = nameC.text.trim();
              final address = addrC.text.trim();
              final price = int.parse(priceC.text.trim());
              if (existing == null) {
                await _kosService.add(
                  name: name,
                  address: address,
                  price: price,
                );
              } else {
                await _kosService.update(existing['id'].toString(), {
                  'name': name,
                  'address': address,
                  'price': price,
                });
              }
              if (ctx.mounted) Navigator.of(ctx).pop(true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    nameC.dispose();
    addrC.dispose();
    priceC.dispose();

    if (saved == true) _reloadKos();
  }

  Future<void> _deleteKos(String id) async {
    final ok = await _kosService.delete(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Data kos berhasil dihapus'
              : 'Ditolak oleh RLS atau data tidak ditemukan',
        ),
      ),
    );
    if (ok) _reloadKos();
  }

  Future<void> _runSecurityTestDialog() async {
    final idC = TextEditingController();
    final targetId = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('RLS Security Test'),
        content: TextField(
          controller: idC,
          decoration: const InputDecoration(
            labelText: 'UUID Kos milik User lain',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(idC.text.trim()),
            child: const Text('Jalankan'),
          ),
        ],
      ),
    );
    idC.dispose();

    if (targetId == null || targetId.isEmpty) return;
    final logs = await securityTest(targetId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(logs.join('\n'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _profileFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final p = snap.data;
        if (snap.hasError || p == null) {
          return const Scaffold(
            body: Center(child: Text('Gagal memuat profil')),
          );
        }
        final myId = AuthService.instance.currentUser?.id;

        return Scaffold(
          appBar: AppBar(
            title: Text('KosFinder (${p.role})'),
            actions: [
              IconButton(
                tooltip: 'Security Test (RLS)',
                icon: const Icon(Icons.security),
                onPressed: _runSecurityTestDialog,
              ),
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
                onPressed: _logout,
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async => _reloadKos(),
            child: ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(p.name.isEmpty ? p.email : p.name),
                  subtitle: Text('${p.email} • ${p.role}'),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.list),
                  title: Text('Daftar Kos'),
                ),
                if (p.isOwner || p.isAdmin)
                  const ListTile(
                    leading: Icon(Icons.home_work),
                    title: Text('My Kos'),
                  ),
                if (p.isAdmin)
                  const ListTile(
                    leading: Icon(Icons.admin_panel_settings),
                    title: Text('Kelola Data (Admin)'),
                  ),
                const Divider(),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _kosFuture,
                  builder: (context, kosSnap) {
                    if (kosSnap.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (kosSnap.hasError) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Gagal memuat daftar kos'),
                      );
                    }
                    final items = kosSnap.data ?? [];
                    if (items.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Belum ada data kos.'),
                      );
                    }
                    return Column(
                      children: items.map((kos) {
                        final isMine = kos['owner_id'] == myId || p.isAdmin;
                        return ListTile(
                          title: Text((kos['name'] ?? '-').toString()),
                          subtitle: Text(
                            '${kos['address'] ?? '-'} • Rp ${kos['price'] ?? 0}',
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => KosDetailPage(
                                kosId: kos['id'].toString(),
                                name: kos['name']?.toString(),
                                address: kos['address']?.toString(),
                                price: kos['price'] as int?,
                              ),
                            ),
                          ),
                          trailing: isMine
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () =>
                                          _showKosForm(existing: kos),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () =>
                                          _deleteKos(kos['id'].toString()),
                                    ),
                                  ],
                                )
                              : null,
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          floatingActionButton: RoleGuard(
            role: p.role,
            allowed: const ['owner', 'admin'],
            child: FloatingActionButton.extended(
              onPressed: () => _showKosForm(),
              icon: const Icon(Icons.add_home),
              label: const Text('Tambah Kos'),
            ),
          ),
        );
      },
    );
  }
}
