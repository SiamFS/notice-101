import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/notice_category.dart';

/// The chip and meta-line name of a category, in the current language.
String categoryLabel(BuildContext context, NoticeCategory category) =>
    switch (category) {
      NoticeCategory.exams => context.tr('categories.exams'),
      NoticeCategory.classes => context.tr('categories.classes'),
      NoticeCategory.general => context.tr('categories.general'),
    };

IconData categoryIcon(NoticeCategory category) => switch (category) {
  NoticeCategory.exams => Icons.campaign_outlined,
  NoticeCategory.classes => Icons.videocam_outlined,
  NoticeCategory.general => Icons.description_outlined,
};
