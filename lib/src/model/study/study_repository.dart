import 'dart:convert';

import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_summary.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/study/study_filter.dart';
import 'package:lichess_mobile/src/model/study/study_list_paginator.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';

/// A provider for [StudyRepository].
final studyRepositoryProvider = Provider<StudyRepository>((Ref ref) {
  return StudyRepository(ref, ref.watch(lichessClientProvider));
}, name: 'StudyRepositoryProvider');

class StudyRepository(final Ref ref, final Client client) {
  Future<StudyList> getStudies({
    required StudyCategory category,
    required StudyListOrder order,
    int page = 1,
  }) {
    return _requestStudies(
      path: '${category.name}/${order.name}',
      queryParameters: {'page': page.toString()},
    );
  }

  Future<StudyList> searchStudies({
    required String query,
    required StudyListOrder order,
    int page = 1,
  }) {
    return _requestStudies(
      path: 'search',
      queryParameters: {'page': page.toString(), 'q': query, 'order': order.name},
    );
  }

  /// Lists all studies owned by [owner] (including private/unlisted when authenticated as that
  /// user with `study:read`) via the public NDJSON API `/api/study/by/{username}`.
  Future<StudyList> getUserStudies({
    required LightUser owner,
    StudyListOrder order = StudyListOrder.updated,
    String? search,
  }) async {
    final bytes = await client.readBytes(
      Uri(path: '/api/study/by/${owner.id.value}'),
      headers: {'Accept': 'application/x-ndjson'},
    );
    final raw = utf8.decode(bytes);
    final query = search?.trim().toLowerCase();
    final items = <StudyPageItem>[];
    for (final line in raw.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final map = jsonDecode(trimmed) as Map<String, dynamic>;
      final name = map['name'] as String? ?? '';
      if (query != null && query.isNotEmpty && !name.toLowerCase().contains(query)) {
        continue;
      }
      final updatedAtMs = (map['updatedAt'] as num?)?.toInt() ?? 0;
      items.add(
        StudyPageItem(
          id: StudyId(map['id'] as String),
          name: name,
          liked: false,
          likes: 0,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs),
          owner: owner,
          topics: const IListConst([]),
          members: const IListConst([]),
          chapters: const IListConst([]),
          flair: null,
          visibility: StudyVisibility.private,
        ),
      );
    }
    items.sort(
      (a, b) => switch (order) {
        StudyListOrder.oldest => a.updatedAt.compareTo(b.updatedAt),
        _ => b.updatedAt.compareTo(a.updatedAt),
      },
    );
    return (studies: items.lock, nextPage: null);
  }

  Future<StudyList> _requestStudies({
    required String path,
    required Map<String, String> queryParameters,
  }) {
    return client.readJson(
      Uri(path: '/study/$path', queryParameters: queryParameters),
      headers: {'Accept': 'application/json'},
      mapper: (Map<String, dynamic> json) {
        final paginator = pick(json, 'paginator').asMapOrThrow<String, dynamic>();

        return (
          studies: pick(
            paginator,
            'currentPageResults',
          ).asListOrThrow((pick) => StudyPageItem.fromJson(pick.asMapOrThrow())).toIList(),
          nextPage: pick(paginator, 'nextPage').asIntOrNull(),
        );
      },
    );
  }

  Future<(Study study, AnalysisSummary? analysisSummary, String pgn)> getStudy({
    required StudyId id,
    StudyChapterId? chapterId,
  }) async {
    final study = await client.readJson(
      Uri(
        path: (chapterId != null) ? '/study/$id/$chapterId' : '/study/$id',
        queryParameters: {'chapters': '1'},
      ),
      headers: {'Accept': 'application/json'},
      mapper: Study.fromServerJson,
    );

    final response = await client.readResponse(
      Uri(
        path: '/api/study/$id/${chapterId ?? study.chapter.id}.pgn',
        queryParameters: {'analysisHeader': '1'},
      ),
      headers: {'Accept': 'application/x-chess-pgn'},
    );

    return (study, readAnalysisSummaryFromHeader(response), utf8.decode(response.bodyBytes));
  }

  Future<String> getStudyPgn(StudyId id) async {
    final pgnBytes = await client.readBytes(
      Uri(path: '/api/study/$id.pgn'),
      headers: {'Accept': 'application/x-chess-pgn'},
    );

    return utf8.decode(pgnBytes);
  }

  /// Creates one or more (if the PGN contains multiple games) chapters in the study with the given [studyId].
  Future<IList<StudyChapterId>> createChapter(
    StudyId studyId,
    CreateStudyChapterPayload chapter, {
    bool initialChapter = false,
  }) async {
    return await client.postReadJson<IList<StudyChapterId>>(
      Uri(path: '/api/study/$studyId/import-pgn'),
      body: {
        'pgn': chapter.pgn,
        'name': chapter.name,
        'orientation': chapter.orientation.name,
        if (chapter.variant != null) 'variant': chapter.variant!.name,
        'initial': initialChapter.toString(),
      },
      mapper: (json) => pick(
        json,
        'chapters',
      ).asListOrThrow((pick) => StudyChapterId(pick.required()('id').asStringOrThrow())).lock,
    );
  }

  Future<void> deleteChapter(StudyId studyId, StudyChapterId chapterId) async {
    await client.deleteRead(Uri(path: '/api/study/$studyId/$chapterId'));
  }

  Future<(StudyId, IList<StudyChapterId>)> createStudy(
    CreateStudyPayload study,
    CreateStudyChapterPayload chapter,
  ) async {
    final studyId = await client.postReadJson<StudyId>(
      Uri(path: '/api/study'),
      body: study.toJson().map((key, value) => MapEntry(key, value.toString())),
      mapper: (json) => StudyId(pick(json, 'id').asStringOrThrow()),
    );

    final createdChapters = await createChapter(studyId, chapter, initialChapter: true);

    return (studyId, createdChapters);
  }

  /// Creates a new study by copying all existing chapters from [sourceStudyId] via PGN export,
  /// then appends [newChapter] as an additional chapter with its exact name and orientation.
  ///
  /// Throws before creating the new study if fetching [sourceStudyId]'s PGN fails or is empty so
  /// callers never end up with a half-copied study.
  Future<(StudyId, IList<StudyChapterId>)> createStudyCopyingExisting({
    required StudyId sourceStudyId,
    required CreateStudyPayload study,
    required CreateStudyChapterPayload newChapter,
  }) async {
    final sourcePgn = (await getStudyPgn(sourceStudyId)).trim();
    if (sourcePgn.isEmpty) {
      throw StateError('Could not copy existing chapters: the selected study PGN was empty.');
    }

    final studyId = await client.postReadJson<StudyId>(
      Uri(path: '/api/study'),
      body: study.toJson().map((key, value) => MapEntry(key, value.toString())),
      mapper: (json) => StudyId(pick(json, 'id').asStringOrThrow()),
    );

    await createChapter(
      studyId,
      CreateStudyChapterPayload(
        pgn: sourcePgn,
        name: 'Chapter 1',
        orientation: newChapter.orientation,
      ),
      initialChapter: true,
    );

    final appendedChapters = await createChapter(studyId, newChapter, initialChapter: false);
    return (studyId, appendedChapters);
  }
}
