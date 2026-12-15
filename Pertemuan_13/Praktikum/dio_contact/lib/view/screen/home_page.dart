import 'package:flutter/material.dart';
import 'package:dio_contact/model/contact_model.dart';
import 'package:dio_contact/services/api_services.dart';
import 'package:dio_contact/view/widget/contact_card.dart';
import 'package:dio_contact/services/auth_manager.dart';
import 'package:dio_contact/view/screen/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _numberCtl = TextEditingController();

  final ApiServices _dataService = ApiServices();

  final List<ContactsModel> _contactMdl = [];

  String _result = '-';

  ContactResponse? ctRes;

  bool isEdit = false;
  String idContact = '';

  late SharedPreferences logindata;
  String username = '';
  String token = '';

  @override
  void initState() {
    super.initState();
    _initial();
    refreshContactList();
  }

  Future<void> _initial() async {
    logindata = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      username = logindata.getString('username') ?? '';
      token = logindata.getString('token') ?? '';
    });
  }

  void _showLogoutConfirmationDialog(BuildContext dialogContext) {
    showDialog(
      context: dialogContext,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Anda yakin ingin logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Tidak')),
          TextButton(
            onPressed: () async {
              await AuthManager.logout();
              if (!dialogContext.mounted) return;
              Navigator.pushAndRemoveUntil(
                dialogContext,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Ya'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _numberCtl.dispose();
    super.dispose();
  }

  // Mengambil data kontak dari API
  Future<void> refreshContactList() async {
    final users = await _dataService.getAllContact();

    if (!mounted) return;

    setState(() {
      _contactMdl.clear();

      if (users != null) {
        _contactMdl.addAll(users.toList().reversed);
      }
    });
  }

  // Validasi nama
  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama harus diisi';
    }

    if (value.length < 4) {
      return 'Masukkan minimal 4 karakter';
    }

    return null;
  }

  // Validasi nomor HP
  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nomor HP harus diisi';
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Nomor HP harus berisi angka';
    }

    return null;
  }

  // Mengambil data kontak untuk diedit
  Future<void> _editContact(ContactsModel ctList) async {
    final contacts = await _dataService.getSingleContact(ctList.id);

    if (!mounted) return;

    if (contacts != null) {
      setState(() {
        _nameCtl.text = contacts.namaKontak;
        _numberCtl.text = contacts.nomorHp;
        isEdit = true;
        idContact = contacts.id;
      });
    } else {
      displaySnackbar('Gagal mengambil data kontak.');
    }
  }

  // Konfirmasi penghapusan kontak
  void _showDeleteConfirmationDialog(String id, String nama) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Apakah Anda yakin ingin menghapus data $nama ?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();

                final res = await _dataService.deleteContact(id);

                if (!mounted) return;

                setState(() {
                  ctRes = res;
                });

                if (res == null) {
                  displaySnackbar('Gagal menghapus kontak.');
                  return;
                }

                await refreshContactList();
              },
              child: const Text('DELETE'),
            ),
          ],
        );
      },
    );
  }

  // Menampilkan daftar kontak
  Widget _buildListContact() {
    return ListView.separated(
      itemBuilder: (context, index) {
        final ctList = _contactMdl[index];

        return Card(
          child: ListTile(
            title: Text(ctList.namaKontak),
            subtitle: Text(ctList.nomorHp),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () async {
                    await _editContact(ctList);
                  },
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () {
                    _showDeleteConfirmationDialog(ctList.id, ctList.namaKontak);
                  },
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10.0),
      itemCount: _contactMdl.length,
    );
  }

  // Menampilkan response API
  Widget hasilCard(BuildContext context) {
    return Column(
      children: [
        if (ctRes != null)
          ContactCard(
            ctRes: ctRes!,
            onDismissed: () {
              setState(() {
                ctRes = null;
              });
            },
          )
        else
          const Text(''),
      ],
    );
  }

  // Mengirim data POST atau UPDATE
  Future<void> _submitContact() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final postModel = ContactInput(
      namaKontak: _nameCtl.text,
      nomorHp: _numberCtl.text,
    );

    ContactResponse? res;

    if (isEdit) {
      res = await _dataService.putContact(idContact, postModel);
    } else {
      res = await _dataService.postContact(postModel);
    }

    if (!mounted) return;

    if (res == null) {
      displaySnackbar(
        'Gagal menyimpan data. Jika UPDATE, pastikan ada data yang diubah.',
      );
      return;
    }

    setState(() {
      ctRes = res;
      isEdit = false;
      idContact = '';
    });

    _nameCtl.clear();
    _numberCtl.clear();

    await refreshContactList();
  }

  // Tombol Cancel Update
  void _cancelUpdate() {
    _nameCtl.clear();
    _numberCtl.clear();

    setState(() {
      isEdit = false;
      idContact = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts API'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _showLogoutConfirmationDialog(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 4,
                color: Colors.tealAccent,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [const Icon(Icons.account_circle_rounded), const SizedBox(width: 8), Text('Login sebagai : $username', style: const TextStyle(fontWeight: FontWeight.bold))]),
                      const SizedBox(height: 6),
                      SelectableText('Token : $token', style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtl,
                validator: _validateName,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Nama',
                  suffixIcon: IconButton(
                    onPressed: _nameCtl.clear,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),

              TextFormField(
                controller: _numberCtl,
                validator: _validatePhoneNumber,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Nomor HP',
                  suffixIcon: IconButton(
                    onPressed: _numberCtl.clear,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _submitContact,
                    child: Text(isEdit ? 'UPDATE' : 'POST'),
                  ),
                  if (isEdit) ...[
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: _cancelUpdate,
                      child: const Text('Cancel Update'),
                    ),
                  ],
                ],
              ),

              hasilCard(context),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await refreshContactList();
                      },
                      child: const Text('Refresh Data'),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _result = '-';
                        _contactMdl.clear();
                        ctRes = null;
                        isEdit = false;
                        idContact = '';
                      });

                      _nameCtl.clear();
                      _numberCtl.clear();
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),

              const SizedBox(height: 8.0),

              const Text(
                'List Contact',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
              ),
              const SizedBox(height: 8.0),

              Expanded(
                child: _contactMdl.isEmpty
                    ? Text(_result)
                    : _buildListContact(),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Menampilkan notifikasi
  void displaySnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
