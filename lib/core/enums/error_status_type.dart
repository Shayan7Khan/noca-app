enum ActivityType {
  serverError(500, 'Server Error'),
  unAuthorized(401, 'UnAuthorized'),
  badRequest(400, 'Bad Request'),
  forbidden(403, 'Forbidden'),
  notFound(404, 'Not Found'),
  badGateWay(502, "Bad Gateway."),
  serverUnAvailable(503, "Service Unavailable."),
  gatewaytimeout(504, "Gateway Timeout");

  const ActivityType(this.code, this.type);

  final int code;
  final String type;
}

extension ActivityTypeNumber on ActivityType {
  int get number {
    switch (this) {
      case ActivityType.serverError:
        return 500;
      case ActivityType.unAuthorized:
        return 401;
      case ActivityType.badRequest:
        return 400;
      case ActivityType.forbidden:
        return 403;
      case ActivityType.notFound:
        return 404;
      case ActivityType.gatewaytimeout:
        return 504;
      case ActivityType.badGateWay:
        return 502;
      case ActivityType.serverUnAvailable:
        return 503;
    }
  }
}

extension ActivityTypeValue on ActivityType {
  String get value {
    switch (this) {
      case ActivityType.serverError:
        return 'Server Error';
      case ActivityType.unAuthorized:
        return 'UnAuthorized';
      case ActivityType.badRequest:
        return 'Bad Request';
      case ActivityType.forbidden:
        return 'Forbidden';
      case ActivityType.notFound:
        return 'Not Found';
      case ActivityType.gatewaytimeout:
        return 'Gateway Timeout.';
      case ActivityType.badGateWay:
        return 'Bad Gateway';
      case ActivityType.serverUnAvailable:
        return 'Gateway Timeout';
    }
  }
}
