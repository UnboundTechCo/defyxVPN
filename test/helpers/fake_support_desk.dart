import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/data/support_desk_api.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';

// Shared by the support form tests.

Map<String, String> _label(String en, String fa) => {
  'en': en,
  'fa': fa,
  'ru': '$en (ru)',
  'ch': '$en (ch)',
};

Map<String, dynamic> _option(String value, String en, String fa) => {
  'value': value,
  'label': _label(en, fa),
};

/// GET /support/desk as the market backend answers it.
Map<String, dynamic> deskJson({
  bool enabled = true,
  Map<String, dynamic>? ticket,
  List<Map<String, dynamic>> payments = const [],
}) => {
  'enabled': enabled,
  'support': true,
  'topics': [
    {
      'value': 'connection',
      'label': _label('Connection', 'اتصال'),
      'fields': [
        {
          'key': 'device',
          'label': _label('Your device?', 'دستگاهت؟'),
          'options': [
            _option('android', 'Android', 'اندروید'),
            _option('ios', 'iPhone / iPad', 'آیفون / آیپد'),
          ],
        },
        {
          'key': 'network',
          'label': _label('Internet provider?', 'اینترنتت؟'),
          'options': [
            _option('mci', 'MCI', 'همراه اول'),
            _option('irancell', 'Irancell', 'ایرانسل'),
          ],
        },
        {
          'key': 'problem',
          'label': _label('What happens?', 'چی می‌شه؟'),
          'options': [
            _option('no_connect', "Doesn't connect", 'وصل نمی‌شه'),
            _option('slow', 'Slow', 'کنده'),
          ],
        },
      ],
    },
    {
      'value': 'payment',
      'label': _label('Payment', 'پرداخت'),
      'fields': [
        {'key': 'paymentId', 'label': _label('Which one?', 'کدوم؟')},
      ],
    },
    {'value': 'other', 'label': _label('Else', 'چیز دیگه'), 'fields': []},
  ],
  'recent': {'payments': payments, 'orders': []},
  'ticket': ticket,
};

/// A ticket sent from the website, as the desk has it.
Map<String, dynamic> webTicket({bool answered = false}) => {
  'id': 71,
  'title': 'No receipt',
  'topic': 'payment',
  'source': 'web',
  'status': answered ? 'answered' : 'in_progress',
  'createdAt': '2026-12-17T12:00:00.000Z',
  'waiting': !answered,
  'canAddDetails': !answered,
  'canReply': answered,
  'messages': [
    {
      'id': 1,
      'author': 'customer',
      'text': 'I paid but got no receipt',
      'at': '2026-12-17T12:00:00.000Z',
    },
    if (answered)
      {
        'id': 2,
        'author': 'support',
        'text': 'Here it is.',
        'at': '2026-12-17T13:00:00.000Z',
      },
  ],
};

/// A backend that answers from [desk] and records what it was asked.
class FakeSupportDeskApi implements SupportDeskApi {
  FakeSupportDeskApi([Map<String, dynamic>? json])
    : desk = SupportDesk.fromJson(json ?? deskJson());

  SupportDesk desk;
  final written = <(int, String)>[];
  final closed = <int>[];
  int loads = 0;

  /// Set: every call fails with it.
  ApiException? error;

  /// What the desk becomes once written to or closed.
  Map<String, dynamic>? after;

  @override
  Future<SupportDesk> load() async {
    loads += 1;
    return _answer();
  }

  @override
  Future<SupportDesk> write(int ticketId, String message) async {
    _answer();
    written.add((ticketId, message));
    return _changed();
  }

  @override
  Future<SupportDesk> solved(int ticketId) async {
    _answer();
    closed.add(ticketId);
    return _changed();
  }

  SupportDesk _answer() => error == null ? desk : throw error!;

  SupportDesk _changed() =>
      desk = after == null ? desk : SupportDesk.fromJson(after!);
}
