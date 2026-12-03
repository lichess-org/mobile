import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/coach/coach.dart';
import 'package:lichess_mobile/src/model/user/user_repository_providers.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/lichess_assets.dart';
import 'package:lichess_mobile/src/view/coach/coach_picture.dart';
import 'package:lichess_mobile/src/view/coach/coach_profile_screen.dart';
import 'package:lichess_mobile/src/view/user/countries.dart';
import 'package:lichess_mobile/src/widgets/network_image.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

class const CoachListTile({
  required final CoachPreview coach,
  final bool detailed = false,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void openProfile() => Navigator.of(
      context,
      rootNavigator: true,
    ).push(CoachProfileScreen.buildRoute(coach.user.name));

    if (!detailed) {
      final headline = coach.headline?.trim();
      final hourlyRate = coach.hourlyRate?.trim();
      final details = [
        if (headline != null && headline.isNotEmpty) headline,
        if (coach.languages.isNotEmpty) coach.languages.map(languageName).join(', '),
      ].join(' • ');

      return ListTile(
        isThreeLine: true,
        leading: CoachPicture(url: coach.picture, size: 56.0),
        title: UserFullNameWidget(user: coach.user, rating: coach.rating, showFlair: false),
        subtitle: Column(
          crossAxisAlignment: .start,
          children: [
            if (details.isNotEmpty)
              Text(
                details,
                maxLines: hourlyRate != null && hourlyRate.isNotEmpty ? 1 : 2,
                overflow: .ellipsis,
              ),
            if (hourlyRate != null && hourlyRate.isNotEmpty)
              Text(hourlyRate, maxLines: 1, overflow: .ellipsis),
          ],
        ),
        trailing: Theme.of(context).platform == TargetPlatform.iOS
            ? const CupertinoListTileChevron()
            : null,
        onTap: openProfile,
      );
    }

    final userInfo = ref.watch(userProvider(coach.user.id)).value?.profile;
    final hourlyRate = coach.hourlyRate?.trim();
    final countryName = userInfo?.country != null ? countries[userInfo!.country] : null;
    final detailLabels = [
      if (userInfo case final info? when info.location != null || info.country != null)
        context.l10n.coachLocation,
      if (coach.languages.isNotEmpty) context.l10n.coachLanguages,
      if (hourlyRate != null && hourlyRate.isNotEmpty) context.l10n.coachHourlyRate,
    ];
    final labelStyle = DefaultTextStyle.of(context).style
        .merge(const TextStyle(fontWeight: FontWeight.w500));
    final labelWidth = detailLabels.fold(0.0, (maxWidth, label) {
      final painter = TextPainter(
        text: TextSpan(text: '$label: ', style: labelStyle),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width > maxWidth ? width : maxWidth;
    });

    return SizedBox(
      height: 121.0,
      child: ClipRect(
        child: InkWell(
          onTap: openProfile,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              crossAxisAlignment: .center,
              children: [
                CoachPicture(url: coach.picture, size: 105.0),
                const SizedBox(width: 16.0),
                Expanded(
                  child: SizedBox(
                    height: 105.0,
                    child: Column(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        UserFullNameWidget(
                          user: coach.user,
                          rating: coach.rating,
                          showFlair: false,
                          style: Styles.sectionTitle,
                        ),
                        if (userInfo case final info?
                            when info.location != null || info.country != null)
                          _DetailRow(
                            label: context.l10n.coachLocation,
                            labelWidth: labelWidth,
                            child: Row(
                              children: [
                                if (info.location?.trim() case final location?
                                    when location.isNotEmpty)
                                  Flexible(child: Text(location, maxLines: 1, overflow: .ellipsis)),
                                if (info.country case final country?)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                    child: HttpNetworkImageWidget(
                                      lichessFlagSrc(country),
                                      width: 18.0,
                                      height: 12.0,
                                      fit: .cover,
                                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                    ),
                                  ),
                                if (countryName case final name?)
                                  Flexible(child: Text(name, maxLines: 1, overflow: .ellipsis)),
                              ],
                            ),
                          ),
                        if (coach.languages.isNotEmpty)
                          _DetailRow(
                            label: context.l10n.coachLanguages,
                            labelWidth: labelWidth,
                            child: Text(
                              coach.languages.map(languageName).join(', '),
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                          ),
                        if (hourlyRate != null && hourlyRate.isNotEmpty)
                          _DetailRow(
                            label: context.l10n.coachHourlyRate,
                            labelWidth: labelWidth,
                            child: Text(hourlyRate, maxLines: 1, overflow: .ellipsis),
                          ),
                      ],
                    ),
                  ),
                ),
                if (Theme.of(context).platform == TargetPlatform.iOS)
                  const CupertinoListTileChevron(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class const _DetailRow({
  required final String label,
  required final double labelWidth,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .center,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: DefaultTextStyle.merge(
            style: TextStyle(color: textShade(context, Styles.subtitleOpacity)),
            child: child,
          ),
        ),
      ],
    );
  }
}
