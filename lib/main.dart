import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'models/admin_model.dart'; // Sesuaikan path folder Anda
import 'services/api_service.dart';
import 'services/admin_service.dart';

void main() {
  runApp(const MyApp());
}

// ==========================================
// MAIN APP
// ==========================================

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale locale = const Locale('id');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'API Method Tester',
      locale: locale,
      supportedLocales: const [
        Locale('id'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: HomeScreen(
        onLanguageChanged: (value) {
          setState(() {
            locale = Locale(value);
          });
        },
      ),
    );
  }
}

// ==========================================
// PAGE 1 - USER & ADMIN LIST (TABBED)
// ==========================================

class HomeScreen extends StatefulWidget {
  final Function(String) onLanguageChanged;

  const HomeScreen({
    super.key,
    required this.onLanguageChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<dynamic>> futureUsers;
  late Future<List<Admin>> futureAdmins;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    futureUsers = ApiService.getUsers();
    futureAdmins = AdminService.getAdmins();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void refreshData() {
    setState(() {
      futureUsers = ApiService.getUsers();
      futureAdmins = AdminService.getAdmins();
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Method Tester (NIM: 523)'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.person), text: 'Users (1523)'),
            Tab(icon: Icon(Icons.admin_panel_settings), text: 'Admins (2523)'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Lokasi File JSON',
            onPressed: () async {
              final userPath = await ApiService.getJsonFilePath();
              final adminPath = await AdminService.getJsonFilePath();
              if (context.mounted) {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Penyimpanan File JSON'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'File JSON User:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SelectableText(
                          userPath,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: Colors.blueGrey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'File JSON Admin:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SelectableText(
                          adminPath,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Tutup'),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Reset Data JSON ke Awal',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset Semua Data JSON?'),
                  content: const Text(
                    'Apakah Anda yakin ingin mengembalikan data User & Admin ke daftar awal?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                await ApiService.resetToDefault();
                await AdminService.resetToDefault();
                refreshData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data User & Admin berhasil di-reset'),
                    ),
                  );
                }
              }
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: widget.onLanguageChanged,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'id',
                child: Text('Bahasa Indonesia'),
              ),
              const PopupMenuItem(
                value: 'en',
                child: Text('English'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final currentEntity = _tabController.index == 0 ? 'User' : 'Admin';
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ApiTesterScreen(
                initialEntity: currentEntity,
              ),
            ),
          ).then((_) => refreshData());
        },
        icon: const Icon(Icons.api),
        label: const Text('Test API'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: DAFTAR USER
          _buildUserList(language),

          // TAB 2: DAFTAR ADMIN
          _buildAdminList(language),
        ],
      ),
    );
  }

  Widget _buildUserList(AppLocalizations language) {
    return FutureBuilder<List<dynamic>>(
      future: futureUsers,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 50),
                const SizedBox(height: 12),
                Text(language.errorMessage),
                ElevatedButton(
                  onPressed: refreshData,
                  child: Text(language.retry),
                ),
              ],
            ),
          );
        }

        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return Center(child: Text(language.noData));
        }

        return RefreshIndicator(
          onRefresh: () async => refreshData(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final name = user['name']?.toString() ?? '-';
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('ID: ${user['id']} • ${user['email']}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ApiTesterScreen(
                          initialEntity: 'User',
                          initialId: user['id'],
                        ),
                      ),
                    ).then((_) => refreshData());
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAdminList(AppLocalizations language) {
    return FutureBuilder<List<Admin>>(
      future: futureAdmins,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 50),
                const SizedBox(height: 12),
                Text(language.errorMessage),
                ElevatedButton(
                  onPressed: refreshData,
                  child: Text(language.retry),
                ),
              ],
            ),
          );
        }

        final admins = snapshot.data ?? [];
        if (admins.isEmpty) {
          return Center(child: Text(language.noData));
        }

        return RefreshIndicator(
          onRefresh: () async => refreshData(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: admins.length,
            itemBuilder: (context, index) {
              final admin = admins[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade100,
                    child: Text(
                      admin.name.isNotEmpty ? admin.name[0].toUpperCase() : 'A',
                      style: const TextStyle(
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    admin.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'ID: ${admin.id} • ${admin.department}\n${admin.email}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Hapus Admin',
                    onPressed: () async {
                      final deleted = await AdminService.deleteAdmin(admin.id);
                      if (deleted) {
                        refreshData();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Admin ID ${admin.id} berhasil dihapus',
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ApiTesterScreen(
                          initialEntity: 'Admin',
                          initialId: admin.id,
                        ),
                      ),
                    ).then((_) => refreshData());
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ==========================================
// PAGE 2 - API METHOD TESTER (USER & ADMIN)
// ==========================================

class ApiTesterScreen extends StatefulWidget {
  final String initialEntity;
  final int? initialId;

  const ApiTesterScreen({
    super.key,
    this.initialEntity = 'User',
    this.initialId,
  });

  @override
  State<ApiTesterScreen> createState() => _ApiTesterScreenState();
}

class _ApiTesterScreenState extends State<ApiTesterScreen> {
  late String selectedEntity;
  String selectedMethod = 'GET';

  final idController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  bool isLoading = false;
  dynamic result;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    selectedEntity = widget.initialEntity;
    if (widget.initialId != null) {
      idController.text = widget.initialId.toString();
    } else {
      // Default ID berdasarkan rumus NIM (523)
      idController.text = selectedEntity == 'User' ? '1523' : '2523';
    }
  }

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  List<String> get _availableMethods {
    if (selectedEntity == 'Admin') {
      // Sesuai ketentuan praktikum untuk Admin: getAdmin(id) dan deleteAdmin(id)
      return ['GET', 'DELETE'];
    }
    return ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'];
  }

  // ==========================================
  // SEND REQUEST
  // ==========================================

  Future<void> sendRequest() async {
    final id = int.tryParse(idController.text);

    if (selectedMethod != 'POST' && id == null) {
      showMessage('Masukkan ID $selectedEntity yang valid');
      return;
    }

    if (selectedEntity == 'User') {
      if (selectedMethod != 'GET' &&
          selectedMethod != 'DELETE' &&
          nameController.text.trim().isEmpty) {
        showMessage('Nama tidak boleh kosong');
        return;
      }

      if ((selectedMethod == 'POST' || selectedMethod == 'PUT') &&
          emailController.text.trim().isEmpty) {
        showMessage('Email tidak boleh kosong');
        return;
      }
    }

    setState(() {
      isLoading = true;
      result = null;
      errorMessage = null;
    });

    try {
      dynamic response;

      if (selectedEntity == 'User') {
        switch (selectedMethod) {
          case 'GET':
            response = await ApiService.getUser(id!);
            break;
          case 'POST':
            response = await ApiService.createUser(
              nameController.text.trim(),
              emailController.text.trim(),
            );
            break;
          case 'PUT':
            response = await ApiService.updateUser(
              id!,
              nameController.text.trim(),
              emailController.text.trim(),
            );
            break;
          case 'PATCH':
            response = await ApiService.patchUser(
              id!,
              nameController.text.trim(),
            );
            break;
          case 'DELETE':
            final success = await ApiService.deleteUser(id!);
            response = {
              'success': success,
              'message': success
                  ? 'User ID $id berhasil dihapus'
                  : 'Gagal menghapus User ID $id',
            };
            break;
        }
      } else {
        // ENTITAS ADMIN
        switch (selectedMethod) {
          case 'GET':
            final admin = await AdminService.getAdmin(id!);
            response = admin.toJson();
            break;
          case 'DELETE':
            final success = await AdminService.deleteAdmin(id!);
            response = {
              'success': success,
              'message': success
                  ? 'Admin ID $id berhasil dihapus'
                  : 'Admin ID $id tidak ditemukan',
            };
            break;
        }
      }

      setState(() {
        result = response;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGet = selectedMethod == 'GET';
    final isPost = selectedMethod == 'POST';
    final isPut = selectedMethod == 'PUT';
    final isPatch = selectedMethod == 'PATCH';
    final isDelete = selectedMethod == 'DELETE';

    return Scaffold(
      appBar: AppBar(
        title: Text('API Tester - $selectedEntity'),
        backgroundColor: selectedEntity == 'User' ? Colors.blue : Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Request Configuration',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih target model, HTTP method, dan masukkan ID.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // TARGET MODEL DROPDOWN (USER / ADMIN)
            const Text(
              'Target Model',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedEntity,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'User',
                  child: Text('User (ID Rumus: 1000 + 523 = 1523)'),
                ),
                DropdownMenuItem(
                  value: 'Admin',
                  child: Text('Admin (ID Rumus: 2000 + 523 = 2523)'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedEntity = value!;
                  selectedMethod = 'GET';
                  idController.text =
                      selectedEntity == 'User' ? '1523' : '2523';
                  result = null;
                  errorMessage = null;
                });
              },
            ),
            const SizedBox(height: 20),

            // METHOD DROPDOWN
            const Text(
              'HTTP Method',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedMethod,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.api),
              ),
              items: _availableMethods.map((method) {
                final labels = {
                  'GET': 'GET - Retrieve Detail by ID',
                  'POST': 'POST - Create User (ID 1523)',
                  'PUT': 'PUT - Replace Name & Email',
                  'PATCH': 'PATCH - Append "- Flutter Developer"',
                  'DELETE': 'DELETE - Remove by ID',
                };
                return DropdownMenuItem(
                  value: method,
                  child: Text(labels[method] ?? method),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedMethod = value!;
                  result = null;
                  errorMessage = null;
                });
              },
            ),
            const SizedBox(height: 20),

            // ID INPUT
            if (!isPost) ...[
              Text(
                '$selectedEntity ID',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: idController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: selectedEntity == 'User'
                      ? 'Contoh: 1523'
                      : 'Contoh: 2523',
                  prefixIcon: const Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // NAME INPUT (KHUSUS USER)
            if (selectedEntity == 'User' && !isGet && !isDelete) ...[
              const Text(
                'Name',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan nama pengguna',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // EMAIL INPUT (KHUSUS USER)
            if (selectedEntity == 'User' && (isPost || isPut)) ...[
              const Text(
                'Email',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan email pengguna',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // INFORMATION BOX
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isGet
                    ? 'GET: Mengambil detail $selectedEntity berdasarkan ID.'
                    : isPost
                        ? 'POST: Menambahkan User baru dengan ID 1523.'
                        : isPut
                            ? 'PUT: Mengganti nama dan email User.'
                            : isPatch
                                ? 'PATCH: Memperbarui nama User dengan menambahkan "- Flutter Developer".'
                                : 'DELETE: Menghapus data $selectedEntity berdasarkan ID.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),

            // SEND BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : sendRequest,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  isLoading ? 'Sending Request...' : 'Send Request',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      selectedEntity == 'User' ? Colors.blue : Colors.indigo,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // RESPONSE RESULT
            if (result != null || errorMessage != null) ...[
              const Text(
                'Response Result',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: errorMessage != null
                      ? Colors.red.withOpacity(0.08)
                      : Colors.green.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: errorMessage != null ? Colors.red : Colors.green,
                  ),
                ),
                child: SelectableText(
                  errorMessage != null
                      ? errorMessage!
                      : const JsonEncoder.withIndent('  ').convert(result),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}