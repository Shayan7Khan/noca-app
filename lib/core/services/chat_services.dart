import 'package:noca/core/config/config.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:socket_io_client/socket_io_client.dart';

class ChatService {
  final _log = CustomLogger(className: "ChatService");

  late Socket socket;
  static final _config = locator<Config>();
  final AuthService _authService = locator<AuthService>();

  ///constructor
  ChatService() {
    init();
  }

  ///
  void init() {
    ///initialize socket object

    socket = io(_config.baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false
    });
  }

  ///connect socket
  void _connectSocket() {
    try {
      ///this function will connect socket
      socket.connect();
      _log.w("Connected");
    } catch (e) {
      _log.e(e.toString());
    }
  }

  void emitUserOnline() {
    if (!socket.connected) {
      _connectSocket();
    }
    socket.emit("user", _authService.userProfile?.id);
  }

  ///listen to socket
  void _connectAndListen() async {
    ///on socket is connected
    socket.onConnect((data) async {
      ///log
      _logSocketData();

      ///emit user id, the user id will be save in the active users list
      socket.emit("user", _authService.userProfile?.id);

      ///listen to database message, and emit that the message is delivered
      socket.on("database_messages", (data) {
        ///emit delivered, message is delivered
        socket.emit("delivered", data);
        _log.d("deliver to ${data["fk_user_id"]}");
      });

      ///on disconnect, this function will trigger
      socket.onDisconnect((data) {
        _log.d("disconnect");
        // _connectSocket();
        _log.d(data);
      });
    });
  }

  ///socket data log
  void _logSocketData() {
    _log.d("@connectAndListen : socket data => ${socket.id}");
    _log.d("connect");
  }

  ///offline user
  void offline() {
    ///emit offline, sending user id this user is offline now
    _log.w("offline emit here");
    socket.emit("offline", _authService.userProfile?.id);
    _log.w("this user is offline");

    ///disconnect and clear listeners
    // socket.clearListeners();
    // socket.disconnect();
    // socket.dispose();
    // socket.destroy();
  }

  clearListeners() {
    socket.clearListeners();
    socket.disconnect();
    socket.dispose();
  }

  ///online user
  void online() {
    ///connect socket
    init();
    _connectSocket();

    ///listen to socket
    _connectAndListen();
  }
}
