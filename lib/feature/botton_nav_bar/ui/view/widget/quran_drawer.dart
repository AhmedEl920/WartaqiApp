import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:islami_app/core/extension/theme_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:islami_app/core/services/setup_service_locator.dart';
import 'package:islami_app/feature/botton_nav_bar/ui/view_model/bookmarks/bookmark_cubit.dart';

class QuranDrawer extends StatefulWidget {
  final int currentSurahIndex;
  final ValueChanged<int> onPageSelected;

  const QuranDrawer({
    super.key,
    required this.currentSurahIndex,
    required this.onPageSelected,
  });

  @override
  State<QuranDrawer> createState() => _QuranDrawerState();
}

class _QuranDrawerState extends State<QuranDrawer>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            SwitchListTile(
              title: Text(
                'التجويد',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontSize: 20.sp,
                  fontFamily: 'Amiri',
                ),
              ),
              value: false,
              onChanged: (_) {},
            ),
            TabBar(
              controller: _tabController,
              labelColor: Theme.of(context).primaryColor,
              unselectedLabelColor: Theme.of(context).primaryColorDark,
              indicatorColor: Theme.of(context).primaryColor,
              labelStyle: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontFamily: 'Amiri',
                fontSize: 16.sp,
              ),
              tabs: const [
                Tab(text: 'السور'),
                Tab(text: 'الأرباع'),
                Tab(text: 'العلامات'),
              ],
            ),
            Divider(color: Theme.of(context).dividerColor, height: 1),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildSurahsTab(context),
                  _buildQuartersTab(context),
                  _buildBookmarksTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahsTab(BuildContext context) {
    return ListView.builder(
      itemCount: 114,
      itemBuilder: (context, index) {
        final surahIndex = index + 1;
        final surahName = getSurahNameArabic(surahIndex);
        final isSelected = surahIndex == widget.currentSurahIndex;
        return ListTile(
          selected: isSelected,
          selectedTileColor: Theme.of(
            context,
          ).primaryColor.withValues(alpha: 0.1),
          title: Text(
            surahName,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 18.sp,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color:
                  isSelected
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).primaryColorDark,
            ),
            textDirection: TextDirection.rtl,
          ),
          onTap: () {
            final pageNum = getPageNumber(surahIndex, 1);
            widget.onPageSelected(pageNum);
          },
        );
      },
    );
  }

  Widget _buildQuartersTab(BuildContext context) {
    return ListView.builder(
      itemCount: quarters.length,
      itemBuilder: (context, index) {
        final quarterMap = quarters[index];
        final surah = quarterMap['surah'] as int;
        final ayah = quarterMap['ayah'] as int;
        final verseText = getVerse(surah, ayah, verseEndSymbol: false);

        return ExpansionTile(
          iconColor: Theme.of(context).primaryColor,
          collapsedIconColor: Theme.of(context).primaryColorDark,
          title: Text(
            'الربع ${index + 1}',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColorDark,
            ),
            textDirection: TextDirection.rtl,
          ),
          children: [
            ListTile(
              title: Text(
                verseText,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 16.sp,
                  color: Theme.of(context).primaryColorDark,
                ),
                textDirection: TextDirection.rtl,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                'سورة ${getSurahNameArabic(surah)} - آية $ayah',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 14.sp,
                  color: Theme.of(
                    context,
                  ).primaryColorDark.withValues(alpha: 0.7),
                ),
                textDirection: TextDirection.rtl,
              ),
              onTap: () {
                final pageNum = getPageNumber(surah, ayah);
                widget.onPageSelected(pageNum);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildBookmarksTab(BuildContext context) {
    return BlocProvider<BookmarkCubit>.value(
      value: sl<BookmarkCubit>()..loadBookmarks(),
      child: BlocBuilder<BookmarkCubit, BookmarkState>(
        builder: (context, state) {
          if (state is BookmarksLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is BookmarksError) {
            return Center(
              child: Text(
                'حدث خطأ في تحميل البيانات',
                style: context.textTheme.bodyMedium,
                textDirection: TextDirection.rtl,
              ),
            );
          }

          if (state is BookmarksLoaded) {
            if (state.bookmarks.isEmpty) {
              return Center(
                child: Text(
                  'لا توجد مرجعيات',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).primaryColorDark,
                    fontFamily: 'Amiri',
                    fontSize: 18,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: state.bookmarks.length,
              separatorBuilder:
                  (context, index) => Divider(
                    height: 1,
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.3),
                  ),
              itemBuilder: (context, index) {
                final bookmark = state.bookmarks[index];
                final parts = bookmark.split(':');
                final surah = int.parse(parts[0]);
                final ayah = int.parse(parts[1]);
                final verseText = getVerse(surah, ayah, verseEndSymbol: false);
                final surahName = getSurahNameArabic(surah);
                final truncatedVerse =
                    verseText.length > 40
                        ? '${verseText.substring(0, 40)}...'
                        : verseText;

                return InkWell(
                  onTap: () {
                    final pageNumber = getPageNumber(surah, ayah);
                    widget.onPageSelected(pageNumber);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'سورة $surahName',
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color:
                                              Theme.of(
                                                context,
                                              ).primaryColorDark,
                                          fontFamily: 'Amiri',
                                          fontSize: 16,
                                        ),
                                    textDirection: TextDirection.rtl,
                                  ),
                                  SizedBox(width: 10.w),
                                  Text(
                                    'آية $ayah',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).primaryColorDark,
                                      fontFamily: 'Amiri',
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                truncatedVerse,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).primaryColorDark,
                                  fontFamily: 'Amiri',
                                  fontSize: 14,
                                  height: 1.3,
                                ),
                                textDirection: TextDirection.rtl,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            sl<BookmarkCubit>().removeBookmark(surah, ayah);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'تم إزالة المرجعية',
                                  style: TextStyle(fontFamily: 'Amiri'),
                                  textDirection: TextDirection.rtl,
                                ),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Icon(
                            Icons.close_rounded,
                            size: 18.sp,
                            color: Colors.red.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
