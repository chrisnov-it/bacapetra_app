// lib/screens/rubrik_screen.dart
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/rubrik_colors.dart';
import 'daftar_artikel_rubrik_screen.dart';

class RubrikScreen extends StatefulWidget {
  const RubrikScreen({super.key});

  @override
  State<RubrikScreen> createState() => _RubrikScreenState();
}

class _RubrikScreenState extends State<RubrikScreen> {
  late Future<List<Category>> _futureCategories;

  @override
  void initState() {
    super.initState();
    _futureCategories = ApiService.fetchCategories();
  }

  Future<void> _refreshCategories() async {
    setState(() {
      _futureCategories = ApiService.fetchCategories();
    });
    try {
      await _futureCategories;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;

    return FutureBuilder<List<Category>>(
      future: _futureCategories,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: colors.accent),
          );
        } else if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off_rounded, size: 48, color: colors.inkMuted),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal memuat rubrik.',
                    style: AppTheme.serif(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshCategories,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final sortedCategories = List<Category>.from(snapshot.data!)
            ..sort((a, b) => b.count.compareTo(a.count));

          return RefreshIndicator(
            color: colors.terra,
            onRefresh: _refreshCategories,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jelajahi Rubrik',
                          style: AppTheme.serif(
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Arsip karya sastra, ulasan, terjemahan, dan bincang buku sejak 2018.',
                          style: AppTheme.sans(
                            fontSize: 14.5,
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.0,
                      mainAxisSpacing: 12.0,
                      childAspectRatio: 1.15,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final category = sortedCategories[index];
                        final palette = RubrikColors.forNameOrSlug(
                          category.slug,
                          category.name,
                          brightness,
                        );

                        return Card(
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DaftarArtikelRubrikScreen(
                                    categoryId: category.id,
                                    categoryName: category.name,
                                    categorySlug: category.slug,
                                  ),
                                ),
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Strip warna Tenun di bagian atas kartu
                                Container(
                                  height: 4,
                                  width: double.infinity,
                                  color: palette.border,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(14.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: palette.pillBg,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            palette.icon,
                                            size: 20,
                                            color: palette.text,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          category.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTheme.serif(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: colors.ink,
                                            height: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${category.count} tulisan',
                                          style: AppTheme.mono(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: palette.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: sortedCategories.length,
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          return Center(
            child: Text(
              'Tidak ada rubrik ditemukan.',
              style: AppTheme.sans(color: colors.inkMuted),
            ),
          );
        }
      },
    );
  }
}
