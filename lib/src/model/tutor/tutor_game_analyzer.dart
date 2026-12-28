import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';

/// Thresholds (in winning-chance drop `[0..1]`) for move classification.
const double kTutorGoodMoveMaxDrop = 0.02;
const double kTutorInaccuracyDrop = 0.05;
const double kTutorMistakeDrop = 0.10;
const double kTutorBlunderDrop = 0.20;

/// Maximum plies stored in each game's opening UCI prefix for the interactive move tree.
const int kTutorOpeningTreeMaxPlies = 16;

/// Maximum mistake positions retained per game for the Mistake Bank.
const int kTutorMaxMistakesPerGame = 5;

/// Lightweight eval entry used during analysis (from Lichess server or local Stockfish).
class const TutorPlyEval({
  final int? cp,
  final int? mate,
  final String? bestUci,
  final String? judgmentName,
}) {
  double winningChances(Side side) {
    final e = ExternalEval(cp: cp, mate: mate);
    // Eval.winningChances returns [-1, 1]; convert to [0, 1] for Lichess accuracy math.
    return (e.winningChances(side) + 1) / 2;
  }

  /// Clamped centipawn score from White's perspective (for ACPL math).
  int clampedCpWhite() {
    if (mate != null) {
      return mate! > 0 ? 1000 : -1000;
    }
    return (cp ?? 0).clamp(-1000, 1000);
  }
}

/// Computes Lichess-style per-move accuracy `[0..100]` from winning-chance percent loss `[0..100]`.
double tutorMoveAccuracy(double winPercentLoss) {
  final loss = winPercentLoss.clamp(0.0, 100.0);
  final raw = 103.1668 * math.exp(-0.04354 * loss) - 3.1669;
  return raw.clamp(0.0, 100.0);
}

/// Analyzes one raw JSON game object returned by `GET /api/games/user/{userId}` with
/// `moves=true&clocks=true&evals=true&accuracy=true&opening=true&division=true`.
///
/// Returns `null` if the game is aborted/corrupt or does not belong to [userId].
TutorGameDigest? analyzeRawGameJson({
  required Map<String, dynamic> json,
  required String userId,
  String? viewerUserId,
}) {
  final gameId = json['id'] as String?;
  if (gameId == null || gameId.isEmpty) return null;

  final status = (json['status'] as String?) ?? 'unknown';
  if (status == 'aborted' || status == 'noStart') return null;

  final players = json['players'] as Map<String, dynamic>?;
  if (players == null) return null;
  final whiteJson = players['white'] as Map<String, dynamic>?;
  final blackJson = players['black'] as Map<String, dynamic>?;
  if (whiteJson == null || blackJson == null) return null;

  final targetId = userId.toLowerCase();
  final whiteUser = whiteJson['user'] as Map<String, dynamic>?;
  final blackUser = blackJson['user'] as Map<String, dynamic>?;
  final whiteId = (whiteUser?['id'] as String?)?.toLowerCase();
  final blackId = (blackUser?['id'] as String?)?.toLowerCase();

  final Side pov;
  final Map<String, dynamic> meJson;
  final Map<String, dynamic> oppJson;
  final Map<String, dynamic>? oppUser;
  if (whiteId == targetId) {
    pov = Side.white;
    meJson = whiteJson;
    oppJson = blackJson;
    oppUser = blackUser;
  } else if (blackId == targetId) {
    pov = Side.black;
    meJson = blackJson;
    oppJson = whiteJson;
    oppUser = whiteUser;
  } else {
    return null;
  }

  final winnerStr = json['winner'] as String?;
  final TutorGameOutcome outcome = switch (winnerStr) {
    'white' => pov == Side.white ? .win : .loss,
    'black' => pov == Side.black ? .win : .loss,
    _ => .draw,
  };

  final createdAtMs = (json['createdAt'] as num?)?.toInt() ?? 0;
  final localTime = DateTime.fromMillisecondsSinceEpoch(createdAtMs);
  final rated = json['rated'] as bool? ?? false;
  final speed = (json['speed'] as String?) ?? 'blitz';
  final perfName = (json['perf'] as String?) ?? speed;
  final perf = Perf.values.where((p) => p.name == perfName).firstOrNull ?? Perf.blitz;
  final variantName = (json['variant'] as String?) ?? 'standard';
  final variant =
      Variant.values.where((v) => v.name == variantName).firstOrNull ?? Variant.standard;

  final openingJson = json['opening'] as Map<String, dynamic>?;
  final openingEco = openingJson?['eco'] as String?;
  final openingName = openingJson?['name'] as String?;

  final clockJson = json['clock'] as Map<String, dynamic>?;
  final initialClockMs = ((clockJson?['initial'] as num?)?.toInt() ?? 0) > 0
      ? ((clockJson!['initial'] as num).toInt() * 1000)
      : null;
  final clockIncrementMs = clockJson?['increment'] != null
      ? (clockJson!['increment'] as num).toInt() * 1000
      : null;

  final userRating = (meJson['rating'] as num?)?.toInt();
  final ratingDiff = (meJson['ratingDiff'] as num?)?.toInt();
  final opponentRating = (oppJson['rating'] as num?)?.toInt();
  final opponentName =
      (oppUser?['name'] as String?) ?? (oppJson['aiLevel'] != null ? 'Stockfish' : null);
  final opponentId = (oppUser?['id'] as String?)?.toLowerCase();
  final berserk = meJson['berserk'] as bool? ?? false;

  final meAnalysis = meJson['analysis'] as Map<String, dynamic>?;
  final oppAnalysis = oppJson['analysis'] as Map<String, dynamic>?;
  final serverAccuracy = (meAnalysis?['accuracy'] as num?)?.toDouble();
  final serverAcpl = (meAnalysis?['acpl'] as num?)?.toDouble();
  final serverOppAccuracy = (oppAnalysis?['accuracy'] as num?)?.toDouble();
  final serverOppAcpl = (oppAnalysis?['acpl'] as num?)?.toDouble();

  final rawMoves = ((json['moves'] as String?) ?? '').trim();
  final movesList = rawMoves.isEmpty ? const <String>[] : rawMoves.split(RegExp(r'\s+'));
  final initialFen = json['initialFen'] as String?;

  // Parse clocks (Lichess NDJSON exports centiseconds, i.e. 10ms units).
  final rawClocks = json['clocks'] as List<dynamic>?;
  final clocksMs = rawClocks?.map((e) => (e as num).toInt() * 10).toList(growable: false);

  // Parse server analysis array (aligned 1:1 with movesList).
  final rawAnalysis = json['analysis'] as List<dynamic>?;
  final evals = rawAnalysis
      ?.map((e) {
        if (e is! Map<String, dynamic>) return const TutorPlyEval();
        final j = e['judgment'] as Map<String, dynamic>?;
        return TutorPlyEval(
          cp: (e['eval'] as num?)?.toInt(),
          mate: (e['mate'] as num?)?.toInt(),
          bestUci: e['best'] as String?,
          judgmentName: j?['name'] as String?,
        );
      })
      .toList(growable: false);

  final hasAnyEval =
      (evals != null && evals.any((e) => e.cp != null || e.mate != null)) ||
      serverAccuracy != null ||
      serverAcpl != null;

  final divisionJson = json['division'] as Map<String, dynamic>?;
  final middlePly = (divisionJson?['middle'] as num?)?.toInt();
  final endPly = (divisionJson?['end'] as num?)?.toInt();

  final isFullAnalysis = variant == Variant.standard || variant == Variant.chess960;

  // Non-standard variants keep full game/variant/accuracy/clock/result stats.
  if (!isFullAnalysis || movesList.isEmpty) {
    final userMoves = _countUserPlies(movesList.length, pov);
    return TutorGameDigest(
      gameId: gameId,
      createdAtMs: createdAtMs,
      rated: rated,
      speed: speed,
      perf: perf,
      variant: variant,
      status: status,
      pov: pov,
      outcome: outcome,
      userRating: userRating,
      ratingDiff: ratingDiff,
      opponentRating: opponentRating,
      opponentName: opponentName,
      opponentId: opponentId,
      openingEco: openingEco,
      openingName: openingName,
      plyCount: movesList.length,
      userMoves: userMoves,
      initialFen: initialFen,
      movesSan: null,
      openingUciPrefix: const IListConst([]),
      accuracy: serverAccuracy,
      acpl: serverAcpl,
      oppAccuracy: serverOppAccuracy,
      oppAcpl: serverOppAcpl,
      evalSource: hasAnyEval ? .server : .none,
      goodMoves: 0,
      inaccuracies: (meAnalysis?['inaccuracy'] as num?)?.toInt() ?? 0,
      mistakes: (meAnalysis?['mistake'] as num?)?.toInt() ?? 0,
      blunders: (meAnalysis?['blunder'] as num?)?.toInt() ?? 0,
      castlingSide: .none,
      castlingMoveNumber: null,
      mateMotif: status == 'mate' ? 'Other mate' : null,
      hadAdvantage: false,
      convertedAdvantage: false,
      wasBehind: false,
      cameBack: false,
      berserk: berserk,
      initialClockMs: initialClockMs,
      clockIncrementMs: clockIncrementMs,
      timeTroubleMoves: 0,
      timeTroubleBlunders: 0,
      avgClockAdvantageSec: _computeAvgClockAdv(clocksMs, pov),
      phases: const IMapConst({}),
      pieces: const IMapConst({}),
      topMistakes: const IListConst([]),
      weekday: localTime.weekday,
      hour: localTime.hour,
    );
  }

  return _analyzeFullStandardGame(
    gameId: gameId,
    createdAtMs: createdAtMs,
    rated: rated,
    speed: speed,
    perf: perf,
    variant: variant,
    status: status,
    pov: pov,
    outcome: outcome,
    userRating: userRating,
    ratingDiff: ratingDiff,
    opponentRating: opponentRating,
    opponentName: opponentName,
    opponentId: opponentId,
    openingEco: openingEco,
    openingName: openingName,
    initialFen: initialFen,
    movesList: movesList,
    clocksMs: clocksMs,
    evals: evals,
    evalSource: hasAnyEval ? .server : .none,
    serverAccuracy: serverAccuracy,
    serverAcpl: serverAcpl,
    serverOppAccuracy: serverOppAccuracy,
    serverOppAcpl: serverOppAcpl,
    serverInaccuracies: (meAnalysis?['inaccuracy'] as num?)?.toInt(),
    serverMistakes: (meAnalysis?['mistake'] as num?)?.toInt(),
    serverBlunders: (meAnalysis?['blunder'] as num?)?.toInt(),
    middlePly: middlePly,
    endPly: endPly,
    berserk: berserk,
    initialClockMs: initialClockMs,
    clockIncrementMs: clockIncrementMs,
    weekday: localTime.weekday,
    hour: localTime.hour,
  );
}

/// Re-runs eval-dependent analysis on an existing cached digest using locally computed
/// Stockfish evaluations (`evalsByPly` aligned 1:1 with the game's SAN moves).
TutorGameDigest reanalyzeDigestWithLocalEvals({
  required TutorGameDigest digest,
  required List<TutorPlyEval> evalsByPly,
}) {
  final rawMoves = (digest.movesSan ?? '').trim();
  if (rawMoves.isEmpty || !digest.isVariantWithFullAnalysis) {
    return digest;
  }
  final movesList = rawMoves.split(RegExp(r'\s+'));
  return _analyzeFullStandardGame(
    gameId: digest.gameId,
    createdAtMs: digest.createdAtMs,
    rated: digest.rated,
    speed: digest.speed,
    perf: digest.perf,
    variant: digest.variant,
    status: digest.status,
    pov: digest.pov,
    outcome: digest.outcome,
    userRating: digest.userRating,
    ratingDiff: digest.ratingDiff,
    opponentRating: digest.opponentRating,
    opponentName: digest.opponentName,
    opponentId: digest.opponentId,
    openingEco: digest.openingEco,
    openingName: digest.openingName,
    initialFen: digest.initialFen,
    movesList: movesList,
    clocksMs: null,
    evals: evalsByPly,
    evalSource: .local,
    serverAccuracy: null,
    serverAcpl: null,
    serverOppAccuracy: null,
    serverOppAcpl: null,
    serverInaccuracies: null,
    serverMistakes: null,
    serverBlunders: null,
    middlePly: null,
    endPly: null,
    berserk: digest.berserk,
    initialClockMs: digest.initialClockMs,
    clockIncrementMs: digest.clockIncrementMs,
    weekday: digest.weekday,
    hour: digest.hour,
  );
}

TutorGameDigest _analyzeFullStandardGame({
  required String gameId,
  required int createdAtMs,
  required bool rated,
  required String speed,
  required Perf perf,
  required Variant variant,
  required String status,
  required Side pov,
  required TutorGameOutcome outcome,
  required int? userRating,
  required int? ratingDiff,
  required int? opponentRating,
  required String? opponentName,
  required String? opponentId,
  required String? openingEco,
  required String? openingName,
  required String? initialFen,
  required List<String> movesList,
  required List<int>? clocksMs,
  required List<TutorPlyEval>? evals,
  required TutorEvalSource evalSource,
  required double? serverAccuracy,
  required double? serverAcpl,
  required double? serverOppAccuracy,
  required double? serverOppAcpl,
  required int? serverInaccuracies,
  required int? serverMistakes,
  required int? serverBlunders,
  required int? middlePly,
  required int? endPly,
  required bool berserk,
  required int? initialClockMs,
  required int? clockIncrementMs,
  required int weekday,
  required int hour,
}) {
  Position pos;
  try {
    pos = initialFen != null && initialFen.isNotEmpty
        ? Chess.fromSetup(Setup.parseFen(initialFen))
        : Chess.initial;
  } catch (_) {
    pos = Chess.initial;
  }

  // Piece accumulators
  final pieceMoves = <TutorPieceType, int>{};
  final pieceCaptures = <TutorPieceType, int>{};
  final pieceLost = <TutorPieceType, int>{};
  final pieceGood = <TutorPieceType, int>{};
  final pieceInacc = <TutorPieceType, int>{};
  final pieceMistakes = <TutorPieceType, int>{};
  final pieceBlunders = <TutorPieceType, int>{};
  final pieceDest = <TutorPieceType, Map<int, int>>{};
  final pieceBlunderFrom = <TutorPieceType, Map<int, int>>{};
  final pieceBlunderTo = <TutorPieceType, Map<int, int>>{};

  // Phase accumulators
  final phaseMoves = <TutorGamePhase, int>{};
  final phaseEvalMoves = <TutorGamePhase, int>{};
  final phaseAcplSum = <TutorGamePhase, double>{};
  final phaseAccSum = <TutorGamePhase, double>{};
  final phaseAccCount = <TutorGamePhase, int>{};
  final phaseTimeSum = <TutorGamePhase, int>{};
  final phaseTimeMoves = <TutorGamePhase, int>{};
  final phaseGood = <TutorGamePhase, int>{};
  final phaseInacc = <TutorGamePhase, int>{};
  final phaseMistakes = <TutorGamePhase, int>{};
  final phaseBlunders = <TutorGamePhase, int>{};

  final openingUciPrefix = <String>[];
  final candidateMistakes = <TutorMistakeItem>[];

  TutorCastlingSide castlingSide = .none;
  int? castlingMoveNumber;
  int userMoves = 0;
  int goodMoves = 0;
  int inaccuracies = 0;
  int mistakes = 0;
  int blunders = 0;
  int timeTroubleMoves = 0;
  int timeTroubleBlunders = 0;
  int userEvalMoves = 0;
  int userCpLossSum = 0;
  double userAccSum = 0;
  int userAccCount = 0;
  int oppEvalMoves = 0;
  int oppCpLossSum = 0;
  double oppAccSum = 0;
  int oppAccCount = 0;
  bool hadAdvantage = false;
  bool wasBehind = false;
  String? lastSan;
  Role? lastMoverRole;
  Square? lastDestSquare;

  // Baseline evaluation at start position.
  TutorPlyEval prevEval = const TutorPlyEval(cp: 20);
  int? prevMyClockMs = initialClockMs;
  final timeTroubleThresholdMs = _timeTroubleThresholdMs(initialClockMs);

  // Detect fallback phase transitions if Lichess division is missing.
  int? computedMiddlePly = middlePly;
  int? computedEndPly = endPly;

  for (int i = 0; i < movesList.length; i++) {
    final san = movesList[i];
    final move = pos.parseSan(san);
    if (move == null) break;

    final moverSide = pos.turn;
    final isMine = moverSide == pov;
    final fenBefore = pos.fen;

    Role movedRole = Role.pawn;
    Square? fromSq;
    Square toSq = Square.a1;
    bool isCapture = false;
    Role? capturedRole;
    bool isCastlingKingside = false;
    bool isCastlingQueenside = false;

    if (move is NormalMove) {
      fromSq = move.from;
      toSq = move.to;
      final piece = pos.board.pieceAt(move.from);
      if (piece != null) movedRole = piece.role;
      final target = pos.board.pieceAt(move.to);
      if (target != null) {
        isCapture = true;
        capturedRole = target.role;
      } else if (movedRole == Role.pawn && move.from.file != move.to.file) {
        // En passant
        isCapture = true;
        capturedRole = Role.pawn;
      }
      if (movedRole == Role.king && (move.from.file - move.to.file).abs() >= 2) {
        if (move.to.file > move.from.file) {
          isCastlingKingside = true;
        } else {
          isCastlingQueenside = true;
        }
      }
      if (isMine && castlingSide == .none) {
        if (san.startsWith('O-O-O') || isCastlingQueenside) {
          castlingSide = .queenside;
          castlingMoveNumber = (i ~/ 2) + 1;
        } else if (san.startsWith('O-O') || isCastlingKingside) {
          castlingSide = .kingside;
          castlingMoveNumber = (i ~/ 2) + 1;
        }
      }
    }

    if (i < kTutorOpeningTreeMaxPlies) {
      openingUciPrefix.add(move.uci);
    }

    // Track heuristic phase boundaries if server division missing.
    if (computedMiddlePly == null && i >= 12) {
      if (isMiddlegameStart(pos, i)) computedMiddlePly = i;
    }
    if (computedEndPly == null && computedMiddlePly != null && i > computedMiddlePly) {
      if (isEndgameStart(pos)) computedEndPly = i;
    }
    final phase = phaseAtPly(i, computedMiddlePly, computedEndPly);

    // Track opponent captures of our pieces.
    if (!isMine && isCapture && capturedRole != null) {
      final capType = TutorPieceType.fromRole(capturedRole);
      pieceLost[capType] = (pieceLost[capType] ?? 0) + 1;
    }

    // Track clocks.
    final int? clockAfterMs = clocksMs != null && i < clocksMs.length ? clocksMs[i] : null;
    int? moveElapsedMs;
    bool inTimeTrouble = false;
    if (isMine && clockAfterMs != null) {
      if (prevMyClockMs != null) {
        final rawElapsed = prevMyClockMs - clockAfterMs + (clockIncrementMs ?? 0);
        if (rawElapsed >= 0 && rawElapsed < 600000) {
          moveElapsedMs = rawElapsed;
        }
      }
      inTimeTrouble = clockAfterMs <= timeTroubleThresholdMs;
      prevMyClockMs = clockAfterMs;
    }

    final evalAfter = (evals != null && i < evals.length) ? evals[i] : null;
    final hasEvalPair =
        evalAfter != null &&
        (evalAfter.cp != null || evalAfter.mate != null) &&
        (prevEval.cp != null || prevEval.mate != null);

    if (isMine) {
      userMoves++;
      final pType = TutorPieceType.fromRole(movedRole);
      pieceMoves[pType] = (pieceMoves[pType] ?? 0) + 1;
      if (isCapture) pieceCaptures[pType] = (pieceCaptures[pType] ?? 0) + 1;
      if (move is NormalMove) {
        final dMap = pieceDest.putIfAbsent(pType, () => {});
        dMap[move.to.value] = (dMap[move.to.value] ?? 0) + 1;
      }

      phaseMoves[phase] = (phaseMoves[phase] ?? 0) + 1;
      if (moveElapsedMs != null) {
        phaseTimeSum[phase] = (phaseTimeSum[phase] ?? 0) + moveElapsedMs;
        phaseTimeMoves[phase] = (phaseTimeMoves[phase] ?? 0) + 1;
      }
      if (inTimeTrouble) timeTroubleMoves++;

      if (hasEvalPair) {
        final beforeWc = prevEval.winningChances(pov);
        final afterWc = evalAfter.winningChances(pov);
        final drop = (beforeWc - afterWc).clamp(0.0, 1.0);
        final acc = tutorMoveAccuracy(drop * 100);

        final prevCpPov = pov == Side.white
            ? prevEval.clampedCpWhite()
            : -prevEval.clampedCpWhite();
        final afterCpPov = pov == Side.white
            ? evalAfter.clampedCpWhite()
            : -evalAfter.clampedCpWhite();
        final cpLoss = (prevCpPov - afterCpPov).clamp(0, 1000);

        if (prevCpPov >= 200 || beforeWc >= 0.72) hadAdvantage = true;
        if (prevCpPov <= -200 || beforeWc <= 0.28) wasBehind = true;

        userEvalMoves++;
        userCpLossSum += cpLoss;
        userAccSum += acc;
        userAccCount++;

        phaseEvalMoves[phase] = (phaseEvalMoves[phase] ?? 0) + 1;
        phaseAcplSum[phase] = (phaseAcplSum[phase] ?? 0) + cpLoss;
        phaseAccSum[phase] = (phaseAccSum[phase] ?? 0) + acc;
        phaseAccCount[phase] = (phaseAccCount[phase] ?? 0) + 1;

        final jName = evalAfter.judgmentName?.toLowerCase();
        final bool isBlunder = jName == 'blunder' || (jName == null && drop >= kTutorBlunderDrop);
        final bool isMistake =
            !isBlunder && (jName == 'mistake' || (jName == null && drop >= kTutorMistakeDrop));
        final bool isInacc =
            !isBlunder &&
            !isMistake &&
            (jName == 'inaccuracy' || (jName == null && drop >= kTutorInaccuracyDrop));
        final bool isGood = !isBlunder && !isMistake && !isInacc && drop <= kTutorGoodMoveMaxDrop;

        if (isBlunder) {
          blunders++;
          pieceBlunders[pType] = (pieceBlunders[pType] ?? 0) + 1;
          phaseBlunders[phase] = (phaseBlunders[phase] ?? 0) + 1;
          if (inTimeTrouble) timeTroubleBlunders++;
          if (fromSq != null) {
            final bf = pieceBlunderFrom.putIfAbsent(pType, () => {});
            bf[fromSq.value] = (bf[fromSq.value] ?? 0) + 1;
          }
          final bt = pieceBlunderTo.putIfAbsent(pType, () => {});
          bt[toSq.value] = (bt[toSq.value] ?? 0) + 1;
        } else if (isMistake) {
          mistakes++;
          pieceMistakes[pType] = (pieceMistakes[pType] ?? 0) + 1;
          phaseMistakes[phase] = (phaseMistakes[phase] ?? 0) + 1;
        } else if (isInacc) {
          inaccuracies++;
          pieceInacc[pType] = (pieceInacc[pType] ?? 0) + 1;
          phaseInacc[phase] = (phaseInacc[phase] ?? 0) + 1;
        } else if (isGood && i >= 6) {
          goodMoves++;
          pieceGood[pType] = (pieceGood[pType] ?? 0) + 1;
          phaseGood[phase] = (phaseGood[phase] ?? 0) + 1;
        }

        if ((isBlunder || isMistake) && drop >= kTutorMistakeDrop) {
          final bestUci = prevEval.bestUci ?? evalAfter.bestUci;
          String? bestSan;
          if (bestUci != null) {
            final bm = Move.parse(bestUci);
            if (bm != null && pos.isLegal(bm)) {
              bestSan = pos.makeSan(bm).$2;
            }
          }
          candidateMistakes.add(
            TutorMistakeItem(
              id: '${gameId}_$i',
              gameId: gameId,
              ply: i + 1,
              side: pov,
              fen: fenBefore,
              playedUci: move.uci,
              playedSan: san,
              bestUci: bestUci,
              bestSan: bestSan,
              winChanceDrop: drop,
              cpLoss: cpLoss,
              severity: isBlunder ? 'blunder' : 'mistake',
              pieceMoved: pType,
              phase: phase,
              openingName: openingName,
              openingEco: openingEco,
              isTimeTrouble: inTimeTrouble,
              opponentName: opponentName,
              gameCreatedAtMs: createdAtMs,
            ),
          );
        }
      }
    } else if (hasEvalPair) {
      final oppSide = pov.opposite;
      final beforeWc = prevEval.winningChances(oppSide);
      final afterWc = evalAfter.winningChances(oppSide);
      final drop = (beforeWc - afterWc).clamp(0.0, 1.0);
      final prevCpOpp = oppSide == Side.white
          ? prevEval.clampedCpWhite()
          : -prevEval.clampedCpWhite();
      final afterCpOpp = oppSide == Side.white
          ? evalAfter.clampedCpWhite()
          : -evalAfter.clampedCpWhite();
      oppEvalMoves++;
      oppCpLossSum += (prevCpOpp - afterCpOpp).clamp(0, 1000);
      oppAccSum += tutorMoveAccuracy(drop * 100);
      oppAccCount++;
    }

    if (evalAfter != null && (evalAfter.cp != null || evalAfter.mate != null)) {
      prevEval = evalAfter;
    }
    lastSan = san;
    lastMoverRole = movedRole;
    lastDestSquare = toSq;
    pos = pos.playUnchecked(move);
  }

  // Count surviving own pieces at the end of the game.
  final pieceSurvived = <TutorPieceType, int>{};
  for (final role in Role.values) {
    final sqSet = pos.board.byPiece(Piece(color: pov, role: role));
    final count = sqSet.size;
    if (count > 0) {
      pieceSurvived[TutorPieceType.fromRole(role)] = count;
    }
  }

  // Build final piece digests.
  final piecesMap = <TutorPieceType, TutorPieceDigest>{};
  for (final pType in TutorPieceType.values) {
    final movesCount = pieceMoves[pType] ?? 0;
    final lostCount = pieceLost[pType] ?? 0;
    final survivedCount = pieceSurvived[pType] ?? 0;
    if (movesCount == 0 && lostCount == 0 && survivedCount == 0) continue;
    piecesMap[pType] = TutorPieceDigest(
      moves: movesCount,
      captures: pieceCaptures[pType] ?? 0,
      lost: lostCount,
      survived: survivedCount,
      goodMoves: pieceGood[pType] ?? 0,
      inaccuracies: pieceInacc[pType] ?? 0,
      mistakes: pieceMistakes[pType] ?? 0,
      blunders: pieceBlunders[pType] ?? 0,
      destSquares: (pieceDest[pType] ?? const {}).lock,
      blunderFromSquares: (pieceBlunderFrom[pType] ?? const {}).lock,
      blunderToSquares: (pieceBlunderTo[pType] ?? const {}).lock,
    );
  }

  // Build final phase digests.
  final phasesMap = <TutorGamePhase, TutorPhaseDigest>{};
  for (final phase in TutorGamePhase.values) {
    final m = phaseMoves[phase] ?? 0;
    final em = phaseEvalMoves[phase] ?? 0;
    final tm = phaseTimeMoves[phase] ?? 0;
    if (m == 0 && em == 0 && tm == 0) continue;
    phasesMap[phase] = TutorPhaseDigest(
      moves: m,
      evalMoves: em,
      acplSum: phaseAcplSum[phase] ?? 0,
      accuracySum: phaseAccSum[phase] ?? 0,
      accuracyCount: phaseAccCount[phase] ?? 0,
      timeMsSum: phaseTimeSum[phase] ?? 0,
      timeMoves: tm,
      blunders: phaseBlunders[phase] ?? 0,
      mistakes: phaseMistakes[phase] ?? 0,
      inaccuracies: phaseInacc[phase] ?? 0,
      goodMoves: phaseGood[phase] ?? 0,
    );
  }

  // Sort candidate mistakes by severity (win-chance drop desc) and retain top N.
  candidateMistakes.sort((a, b) => b.winChanceDrop.compareTo(a.winChanceDrop));
  final topMistakes = candidateMistakes.take(kTutorMaxMistakesPerGame).toIList();

  final finalAccuracy = serverAccuracy ?? (userAccCount > 0 ? userAccSum / userAccCount : null);
  final finalAcpl = serverAcpl ?? (userEvalMoves > 0 ? userCpLossSum / userEvalMoves : null);
  final finalOppAccuracy = serverOppAccuracy ?? (oppAccCount > 0 ? oppAccSum / oppAccCount : null);
  final finalOppAcpl = serverOppAcpl ?? (oppEvalMoves > 0 ? oppCpLossSum / oppEvalMoves : null);

  final mateMotif = (status == 'mate' || pos.isCheckmate)
      ? _classifyMateMotif(pos, lastMoverRole, lastDestSquare, lastSan)
      : null;

  return TutorGameDigest(
    gameId: gameId,
    createdAtMs: createdAtMs,
    rated: rated,
    speed: speed,
    perf: perf,
    variant: variant,
    status: status,
    pov: pov,
    outcome: outcome,
    userRating: userRating,
    ratingDiff: ratingDiff,
    opponentRating: opponentRating,
    opponentName: opponentName,
    opponentId: opponentId,
    openingEco: openingEco,
    openingName: openingName,
    plyCount: movesList.length,
    userMoves: userMoves,
    initialFen: initialFen,
    movesSan: movesList.join(' '),
    openingUciPrefix: openingUciPrefix.lock,
    accuracy: finalAccuracy,
    acpl: finalAcpl,
    oppAccuracy: finalOppAccuracy,
    oppAcpl: finalOppAcpl,
    evalSource: evalSource,
    goodMoves: goodMoves,
    inaccuracies: serverInaccuracies ?? inaccuracies,
    mistakes: serverMistakes ?? mistakes,
    blunders: serverBlunders ?? blunders,
    castlingSide: castlingSide,
    castlingMoveNumber: castlingMoveNumber,
    mateMotif: mateMotif,
    hadAdvantage: hadAdvantage,
    convertedAdvantage: hadAdvantage && outcome == .win,
    wasBehind: wasBehind,
    cameBack: wasBehind && outcome == .win,
    berserk: berserk,
    initialClockMs: initialClockMs,
    clockIncrementMs: clockIncrementMs,
    timeTroubleMoves: timeTroubleMoves,
    timeTroubleBlunders: timeTroubleBlunders,
    avgClockAdvantageSec: _computeAvgClockAdv(clocksMs, pov),
    phases: phasesMap.lock,
    pieces: piecesMap.lock,
    topMistakes: topMistakes,
    weekday: weekday,
    hour: hour,
  );
}

int _countUserPlies(int totalPlies, Side pov) =>
    pov == Side.white ? (totalPlies + 1) ~/ 2 : totalPlies ~/ 2;

int _timeTroubleThresholdMs(int? initialClockMs) {
  if (initialClockMs == null) return 15000;
  final tenPercent = (initialClockMs * 0.1).round();
  return tenPercent.clamp(10000, 30000);
}

double? _computeAvgClockAdv(List<int>? clocksMs, Side pov) {
  if (clocksMs == null || clocksMs.length < 2) return null;
  double sumSec = 0;
  int count = 0;
  for (int i = 0; i + 1 < clocksMs.length; i += 2) {
    final whiteMs = clocksMs[i];
    final blackMs = clocksMs[i + 1];
    final advMs = pov == Side.white ? whiteMs - blackMs : blackMs - whiteMs;
    sumSec += advMs / 1000.0;
    count++;
  }
  return count == 0 ? null : sumSec / count;
}

/// Heuristic middlegame start check used when Lichess server division is unavailable.
bool isMiddlegameStart(Position pos, int ply) {
  if (ply >= 24) return true;
  final whiteMinors =
      pos.board.byPiece(Piece.whiteKnight).size + pos.board.byPiece(Piece.whiteBishop).size;
  final blackMinors =
      pos.board.byPiece(Piece.blackKnight).size + pos.board.byPiece(Piece.blackBishop).size;
  // Once back-rank minors are largely developed or queens traded, enter middlegame.
  final backRankOccupied =
      (pos.board.piecesOf(Side.white, Role.knight) & SquareSet.firstRank).size +
      (pos.board.piecesOf(Side.white, Role.bishop) & SquareSet.firstRank).size +
      (pos.board.piecesOf(Side.black, Role.knight) & SquareSet.eighthRank).size +
      (pos.board.piecesOf(Side.black, Role.bishop) & SquareSet.eighthRank).size;
  return backRankOccupied <= 2 || whiteMinors + blackMinors <= 6;
}

/// Heuristic endgame start check used when Lichess server division is unavailable.
bool isEndgameStart(Position pos) {
  final queens =
      pos.board.byPiece(Piece.whiteQueen).size + pos.board.byPiece(Piece.blackQueen).size;
  final nonPawnPieces =
      pos.board.occupied.size -
      pos.board.byPiece(Piece.whitePawn).size -
      pos.board.byPiece(Piece.blackPawn).size -
      2;
  return queens == 0 || nonPawnPieces <= 6;
}

/// Resolves the game phase at 0-based [ply] given optional [middlePly] and [endPly] boundaries.
TutorGamePhase phaseAtPly(int ply, int? middlePly, int? endPly) {
  if (endPly != null && ply >= endPly) return .endgame;
  if (middlePly != null && ply >= middlePly) return .middlegame;
  return ply < 16 ? .opening : .middlegame;
}

String _classifyMateMotif(Position finalPos, Role? lastRole, Square? dest, String? lastSan) {
  final matedSide = finalPos.turn;
  final kingSq = finalPos.board.kingOf(matedSide);
  if (kingSq == null) return 'Other mate';

  final onBackRank = matedSide == Side.white
      ? kingSq.rank == Rank.first
      : kingSq.rank == Rank.eighth;
  if (onBackRank && (lastRole == Role.rook || lastRole == Role.queen)) {
    final escapeRank = matedSide == Side.white ? Rank.second : Rank.seventh;
    final blockedOwn = finalPos.board.bySide(matedSide) & SquareSet.fromRank(escapeRank);
    if (blockedOwn.size >= 2) return 'Back-rank mate';
  }
  if (lastRole == Role.knight) {
    return onBackRank ? 'Smothered / Knight mate' : 'Knight mate';
  }
  if (lastRole == Role.queen) return 'Queen mate';
  if (lastRole == Role.rook) return 'Rook mate';
  if (lastRole == Role.bishop) return 'Bishop mate';
  if (lastRole == Role.pawn) return 'Pawn mate';
  if (lastSan != null && lastSan.startsWith('O-O')) return 'Castling mate';
  return 'Other mate';
}
