import 'football_match.dart';

abstract class MatchRepository {
  Future<List<FootballMatch>> getMatches(String competitionId);
}
