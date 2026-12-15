// lib/main.dart

import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'providers/bookmark_provider.dart';
import 'providers/font_size_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/beranda_screen.dart';
import 'screens/bookmark_screen.dart';
import 'screens/cari_screen.dart';
import 'screens/kirim_tulisan_screen.dart';
import 'screens/offline_screen.dart';
import 'screens/popular_screen.dart';
import 'screens/rubrik_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';

void main() {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    // ignore: avoid_print
    print('${record.level.name}: ${record.time}: ${record.message}');
    if (record.error != null) {
      // ignore: avoid_print
      print('Error: ${record.error}');
    }
    if (record.stackTrace != null) {
      // ignore: avoid_print
      print('Stack trace: ${record.stackTrace}');
    }
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BookmarkProvider()),
        ChangeNotifierProvider(create: (_) => FontSizeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'BacaPetra',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeProvider.themeMode,
          debugShowCheckedModeBanner: false,
          home: const MainScreen(),
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    BerandaScreen(),
    RubrikScreen(),
    PopularScreen(),
    KirimTulisanScreen(),
  ];

  static const List<String> _titleOptions = <String>[
    'BacaPetra',
    'Rubrik',
    'Populer',
    'Kirim Tulisan',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isHome = _selectedIndex == 0;

    return Scaffold(
      appBar: AppBar(
        title: isHome
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/logo.jpg',
                      width: 28,
                      height: 28,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.menu_book_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'BacaPetra',
                        style: AppTheme.serif(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        'Menjadi Baik dengan Membaca',
                        style: AppTheme.sans(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.78),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : Text(_titleOptions[_selectedIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CariScreen()),
              );
            },
            tooltip: 'Cari Tulisan',
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return IconButton(
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                ),
                tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
                onPressed: themeProvider.toggleTheme,
              );
            },
          ),
        ],
        bottom: const PitaTenunBar(height: 3),
      ),
      drawer: _buildDrawer(context, colors),
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.border, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onItemTapped,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Rubrik',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_fire_department_outlined),
              selectedIcon: Icon(Icons.local_fire_department_rounded),
              label: 'Populer',
            ),
            NavigationDestination(
              icon: Icon(Icons.edit_note_outlined),
              selectedIcon: Icon(Icons.edit_note_rounded),
              label: 'Menulis',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AppColorTokens colors) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 24,
              20,
              20,
            ),
            color: colors.appBarBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.terraOnAccent,
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.menu_book_rounded,
                          color: colors.appBarBg,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'BacaPetra',
                  style: AppTheme.serif(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Menjadi Baik dengan Membaca',
                  style: AppTheme.sans(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const PitaTenunBar(height: 3),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'PERPUSTAKAAN ANDA',
              style: AppTheme.mono(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colors.inkMuted,
                letterSpacing: 0.8,
              ),
            ),
          ),
          _DrawerMenuItem(
            icon: Icons.offline_pin_outlined,
            title: 'Artikel Offline',
            subtitle: 'Baca tanpa koneksi internet',
            accentColor: colors.accent,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OfflineScreen()),
              );
            },
          ),
          _DrawerMenuItem(
            icon: Icons.bookmarks_outlined,
            title: 'Bookmark',
            subtitle: 'Tulisan favorit tersimpan',
            accentColor: colors.terra,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BookmarkScreen()),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              'KOMUNITAS & TAUTAN',
              style: AppTheme.mono(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colors.inkMuted,
                letterSpacing: 0.8,
              ),
            ),
          ),
          _DrawerMenuItem(
            icon: Icons.language_rounded,
            title: 'Website Bacapetra.co',
            accentColor: colors.inkMuted,
            onTap: () async {
              final uri = Uri.parse(AppConstants.webBaseUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          _DrawerMenuItem(
            icon: Icons.camera_alt_outlined,
            title: 'Instagram @klubbukupetra',
            accentColor: colors.inkMuted,
            onTap: () async {
              final uri = Uri.parse('https://www.instagram.com/klubbukupetra');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(),
          ),
          _DrawerMenuItem(
            icon: Icons.info_outline_rounded,
            title: 'Tentang Aplikasi',
            accentColor: colors.inkMuted,
            onTap: () {
              Navigator.pop(context);
              showAboutDialog(
                context: context,
                applicationName: 'BacaPetra',
                applicationVersion: '2.0.0',
                applicationLegalese: '© Yayasan Klub Buku Petra',
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'Platform literasi digital untuk komunitas sastra Indonesia. '
                    'BacaPetra hadir sebagai ruang bagi para penulis dan pembaca untuk saling berbagi gagasan, rasa, dan karya.\n\n'
                    'Yayasan Klub Buku Petra adalah organisasi nirlaba di Ruteng, Flores, NTT '
                    'yang berfokus pada pengembangan literasi, budaya, dan pendidikan di Indonesia Timur.\n\n'
                    'Developed by Chrisnov IT Solutions',
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  const _DrawerMenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: accentColor),
        title: Text(
          title,
          style: AppTheme.sans(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: colors.ink,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: AppTheme.sans(
                  fontSize: 12,
                  color: colors.inkMuted,
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
