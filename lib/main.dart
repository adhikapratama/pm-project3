import 'package:flutter/material.dart';

void main() => runApp(const ContactListApp());

class Contact {
  final String name;
  final String phone;
  final ContactStatus status;

  Contact({required this.name, required this.phone, required this.status});
}

enum ContactStatus { online, offline, away }

class ContactListApp extends StatefulWidget {
  const ContactListApp({Key? key}) : super(key: key);

  @override
  State<ContactListApp> createState() => _ContactListAppState();
}

class _ContactListAppState extends State<ContactListApp> {
  bool _useDarkMode = false;

  final List<Contact> _contacts = [
    Contact(name: 'Raka Wiranata', phone: '+62 812-3456-7890', status: ContactStatus.online),
    Contact(name: 'Nina Sari', phone: '+62 813-2345-6781', status: ContactStatus.away),
    Contact(name: 'Budi Santoso', phone: '+62 815-9876-5432', status: ContactStatus.offline),
    Contact(name: 'Dewi Anggraini', phone: '+62 821-1111-2222', status: ContactStatus.online),
    Contact(name: 'Yoga Pratama', phone: '+62 822-3333-4444', status: ContactStatus.away),
  ];

  Color _statusColor(ContactStatus status, Brightness brightness) {
    switch (status) {
      case ContactStatus.online:
        return brightness == Brightness.light ? Colors.green.shade700 : Colors.greenAccent.shade200;
      case ContactStatus.away:
        return brightness == Brightness.light ? Colors.amber.shade700 : Colors.amberAccent.shade200;
      case ContactStatus.offline:
      default:
        return brightness == Brightness.light ? Colors.grey.shade600 : Colors.grey.shade400;
    }
  }

  Future<void> _onCallPressed(BuildContext context, Contact contact) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Panggil ${contact.name}?'),
        content: Text('Nomor: ${contact.phone}'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Panggil')),
        ],
      ),
    );

    if (confirmed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Memanggil ${contact.name} — ${contact.phone}'),
          duration: const Duration(seconds: 2),
        ),
      );
    } else if (confirmed == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dibatalkan'), duration: Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData light = ThemeData(
      brightness: Brightness.light,
      primarySwatch: Colors.indigo,
      listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
    );

    final ThemeData dark = ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.indigo,
      listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daftar Kontak',
      theme: _useDarkMode ? dark : light,
      home: Builder(
        builder: (ctx) {
          final brightness = _useDarkMode ? Brightness.dark : Brightness.light;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Daftar Kontak'),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.light_mode, size: 20),
                      Switch(
                        value: _useDarkMode,
                        onChanged: (v) => setState(() => _useDarkMode = v),
                      ),
                      const Icon(Icons.dark_mode, size: 20),
                    ],
                  ),
                ),
              ],
            ),
            body: ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              itemCount: _contacts.length,
              itemBuilder: (context, index) {
                final c = _contacts[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  elevation: 2,
                  child: ListTile(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${c.name} — ${c.phone}'), duration: const Duration(seconds: 1)),
                      );
                    },
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                      child: Icon(
                        Icons.person,
                        size: 26,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      c.name,
                      style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      c.phone,
                      style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8)),
                    ),
                    trailing: SizedBox(
                      width: 140,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: _statusColor(c.status, brightness),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                c.status.name[0].toUpperCase() + c.status.name.substring(1),
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Panggil ${c.name}',
                            icon: const Icon(Icons.call),
                            onPressed: () => _onCallPressed(context, c),
                          ),
                        ],
                      ),
                    ),
                    dense: false,
                    minVerticalPadding: 8,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
