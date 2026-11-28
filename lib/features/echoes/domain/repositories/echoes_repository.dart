import '../entities/checkin.dart';
import '../entities/echo.dart';

abstract class EchoesRepository {
  List<Echo> getEchoes();
  void addEcho(Echo echo);
  void toggleReaction(String echoId);
  void toggleSave(String echoId);
  void blockEcho(String echoId);

  List<CheckIn> getCheckIns();
  void saveCheckIn(CheckIn checkIn);
  CheckIn? getTodayCheckIn();
  bool isCheckInSkipped();
  void setCheckInSkipped(bool skipped);
}
