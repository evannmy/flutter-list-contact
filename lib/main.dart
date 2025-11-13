import 'package:flutter/material.dart';

// ENUM untuk status. Menggunakan enum lebih baik daripada string biasa.
enum ContactStatus { Online, Offline, Away }

// MODEL data untuk kontak
class Contact {
  final String name;
  final String phoneNumber;
  final ContactStatus status;

  Contact({
    required this.name,
    required this.phoneNumber,
    required this.status,
  });
}

void main() {
  runApp(const MyApp());
}

// Kita buat MyApp sebagai StatefulWidget untuk mengelola status dark mode
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // State untuk menyimpan mode tema saat ini
  ThemeMode _themeMode = ThemeMode.light;

  // Fungsi untuk mengganti tema
  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daftar Kontak',

      // Tema Light Mode (default)
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),

      // Tema Dark Mode (Bonus)
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),

      // Menggunakan state _themeMode untuk menentukan tema yang aktif
      themeMode: _themeMode,

      // Mengirim fungsi _toggleTheme ke ContactListScreen
      home: ContactListScreen(onToggleTheme: _toggleTheme),
    );
  }
}

class ContactListScreen extends StatelessWidget {
  // Menerima fungsi dari parent widget (MyApp)
  final VoidCallback onToggleTheme;

  ContactListScreen({super.key, required this.onToggleTheme});

  // Data dummy untuk daftar kontak
  final List<Contact> contacts = [
    Contact(
      name: 'Budi Santoso',
      phoneNumber: '0812-3456-7890',
      status: ContactStatus.Online,
    ),
    Contact(
      name: 'Siti Aminah',
      phoneNumber: '0856-1111-2222',
      status: ContactStatus.Offline,
    ),
    Contact(
      name: 'Agus Setiawan',
      phoneNumber: '0877-9876-5432',
      status: ContactStatus.Away,
    ),
    Contact(
      name: 'Dewi Lestari',
      phoneNumber: '0811-5555-4444',
      status: ContactStatus.Online,
    ),
  ];

  // Helper function untuk membangun widget status (dot + text)
  Widget _buildStatusWidget(ContactStatus status) {
    Color indicatorColor;
    String statusText;

    switch (status) {
      case ContactStatus.Online:
        indicatorColor = Colors.green; // Warna mudah dibedakan
        statusText = 'Online';
        break;
      case ContactStatus.Offline:
        indicatorColor = Colors.grey; // Warna mudah dibedakan
        statusText = 'Offline';
        break;
      case ContactStatus.Away:
        indicatorColor = Colors.orange; // Warna mudah dibedakan
        statusText = 'Away';
        break;
    }

    return Row(
      mainAxisSize: MainAxisSize.min, // Agar Row tidak mengambil spasi penuh
      children: [
        // 4. Indikator warna kecil
        Container(
          width: 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            color: indicatorColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4.0),
        Text(
          statusText,
          style: TextStyle(fontSize: 12.0, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // Helper function untuk menampilkan snackbar
  void _showCallSnackbar(BuildContext context, String contactName) {
    ScaffoldMessenger.of(
      context,
    ).removeCurrentSnackBar(); // Hapus snackbar lama
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Memanggil $contactName...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Kontak'),
        actions: [
          // Tombol untuk demo ganti tema (Bonus Dark Mode)
          IconButton(
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: onToggleTheme, // Memanggil fungsi dari MyApp
            tooltip: 'Ganti Tema',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: contacts.length,
        itemBuilder: (context, index) {
          final contact = contacts[index];

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4.0),
            elevation: 2.0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: ListTile(
              // 1. Avatar (ikon orang)
              leading: const CircleAvatar(child: Icon(Icons.person)),

              // 2. Nama Kontak
              title: Text(
                contact.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              // 3. Nomor Telepon & Status (dalam subtitle)
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.phoneNumber), // Nomor telepon
                  const SizedBox(height: 2.0),
                  _buildStatusWidget(contact.status), // Status (dot + text)
                ],
              ),

              // 5. Tombol Panggil
              trailing: IconButton(
                icon: const Icon(Icons.call_outlined),
                color: Colors.blueAccent,
                tooltip: 'Panggil',
                onPressed: () {
                  // UX: Menampilkan snackbar saat ikon ditekan
                  _showCallSnackbar(context, contact.name);
                },
              ),

              isThreeLine: true, // Memberi ruang lebih untuk subtitle
            ),
          );
        },
      ),
    );
  }
}
