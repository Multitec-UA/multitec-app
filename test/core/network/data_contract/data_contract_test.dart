import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

import 'contract_dump.dart';
import 'contract_factory.dart';

// UTC, so the clock-derived values (idempotency keys, demo ids) and the
// golden are the same in every timezone (UTC in CI, UTC+1 on a laptop).
final _now = DateTime.utc(2026, 12, 2, 10, 30);
DateTime _clock() => _now;

const _meMember = {
  'number': 1042,
  'first_name': 'Ana',
  'member_until': '2027-05-10',
  'account_active': false,
  'role': 'junta',
  'email': 'ana@multitecua.com',
  'name': 'Ana P',
  'photo': {'url': '/api/v1/me/photo?v=1', 'has_photo': true},
  'change_photo_url': 'http://insecure.example',
  'features': {'cancel': true},
};

const _membership = {
  'next_charge': '2027-05-10T00:00:00Z',
  'cancel_at_period_end': false,
  'started_at': '2025-05-10',
  'amount_cents': 1500.7,
  'currency': 'USD',
  'last_payment': 'nope',
  'invoices': [
    {
      'id': 'in_1',
      'issued_at': 'bad',
      'amount_cents': 1200,
      'paid': false,
      'pdf_url': 'https://x/1.pdf',
    },
    'junk',
    {'id': 'in_2', 'pdf_url': 42},
  ],
  'application': 'approved',
  'state': 'past_due',
  'grace_until': '2027-01-01',
  'hours_left': 3.9,
  'payments_unavailable': true,
};

const _seats = {
  'seats': [
    {
      'id': 'sub_A1',
      'tier': 'premium',
      'state': 'past_due',
      'workspace': {'key': 'main', 'name': 'MultitecUA', 'charge_day': 28},
      'price_cents': 9000,
      'currency': 'usd',
      'next_charge': {'date': '2027-01-28T10:00:00Z', 'amount_cents': 9000},
      'access_until': '2027-01-27T23:00:00',
      'payment_failed_at': '2026-11-28',
      'amount_due_cents': 9000.0,
      'card': {'brand': 'visa', 'last4': '4242'},
      'can_cancel': true,
      'can_resume': 'yes',
    },
    {'id': 'sub_bad', 'tier': 'gold', 'state': 'active'},
    {
      'id': 'sub_B2',
      'tier': 'standard',
      'state': 'requested',
      'workspace': {'key': 'second', 'name': 'T'},
    },
    {
      'id': 'sub_C3',
      'tier': 'standard',
      'state': 'active',
      'workspace': {'key': 1, 'name': 'T'},
    },
  ],
  'month_total_cents': 4500,
  'upcoming': [
    {'seat_id': 'sub_A1', 'date': '2027-01-28', 'amount_cents': 9000, 'due': 1},
    {'seat_id': 'sub_B2', 'date': 'bad', 'amount_cents': 1},
  ],
  'tiers': {
    'standard': {'price_cents': 4500, 'usage': 1.25, 'available': true},
    'premium': 'x',
    'gold': {'price_cents': 1},
  },
  'can_add': 'true',
  'add_blocked': 17,
  'add_frees_on': '2027-02-01T12:00:00',
  'next_workspace': {'key': 'second', 'name': 'T', 'charge_day': 26},
  'first_charge': {
    'standard': {
      'amount_cents': 1234,
      'days': 20,
      'anchor': '2026-12-26',
      'free_start': true,
    },
    'premium': {'amount_cents': 1},
  },
  'capacity': {'free': 3, 'total': 150.0},
};

const _notMember = Answer({'code': 'not_member'}, status: 403);

// Each test writes its own section; the golden joins them in declaration
// order, so it does not depend on the order the runner picks (CI shuffles it).
final _order = <String>[];
final _sections = <String, StringBuffer>{};
String? _current;
void w(String s) => _sections[_current]!.writeln(s);
String get _out => _order.map((name) => '${_sections[name]}').join();

void contract(String name, Future<void> Function() body) {
  _order.add(name);
  _sections[name] = StringBuffer();
  test(name, () async {
    _current = name;
    await body();
  });
}

/// Every repository's answer to the same fixtures, as text: the HTTP
/// contract, the parsing and the demo behaviour the data layer rewrite kept.
/// A change shows up as a diff against `data_contract.golden.txt`; to accept
/// an intended one, run with `UPDATE_CONTRACT=1`.
void main() {
  tearDownAll(() {
    final golden = File(
      'test/core/network/data_contract/data_contract.golden.txt',
    );
    if (Platform.environment['UPDATE_CONTRACT'] == '1') {
      golden.writeAsStringSync(_out);
      return;
    }
    expect(_out, golden.readAsStringSync());
  });

  contract('live subscriptions', () async {
    for (final (name, routes) in <(String, Map<String, Answer>)>[
      (
        'member',
        {
          '/v1/me': const Answer(_meMember),
          '/v1/membership': const Answer(_membership),
          '/v1/membership/cancel-info': const Answer({
            'access_until': 7,
            'kept': ['events', 3, 'nope'],
            'unaffected': ['claudeSeat'],
          }),
          '/v1/claude/seats': const Answer(_seats),
        },
      ),
      (
        'visitor',
        {
          '/v1/me': const Answer({'state': 'visitor', 'role': 'socio'}),
          '/v1/membership/application': const Answer({'state': 'refunded'}),
          '/v1/membership/cancel-info': const Answer({'kept': 'x'}),
        },
      ),
      (
        'visitor-nonstring-state',
        {
          '/v1/me': const Answer({'role': 'visitor'}),
          '/v1/membership/application': const Answer({'state': 3}),
        },
      ),
      (
        'not_member',
        {
          '/v1/me': _notMember,
          '/v1/membership/application': _notMember,
          '/v1/claude/seats': _notMember,
          '/v1/membership/cancel-info': _notMember,
        },
      ),
      (
        'errors',
        {
          '/v1/me': const Answer({'code': 'boom'}, status: 500),
          '/v1/claude/seats': const Answer('text', status: 403),
          '/v1/membership/cancel-info': const Answer([1, 2]),
        },
      ),
      (
        'me-list',
        {
          '/v1/me': const Answer([1]),
          '/v1/claude/seats': const Answer({'seats': 'x', 'tiers': 3}),
        },
      ),
    ]) {
      final api = FakeApi(routes);
      final r = liveSubs(api, _clock, devicePhoto: () => 'https://dev/p.png');
      w('== subs $name');
      w('profile ${d(await r.getProfile())}');
      w('membership ${d(await r.getMembership())}');
      w('quote ${d(await r.quoteRenewal())}');
      w('preview ${d(await r.previewCancellation())}');
      w('claude ${d(await r.getClaudeAccounts())}');
      w('log ${api.log}');
      final r2 = liveSubs(api, _clock, devicePhoto: () => 'http://dev/p.png');
      w('profile-http-photo ${d(await r2.getProfile())}');
    }

    for (final (name, answer) in <(String, Answer)>[
      ('done', const Answer({'ok': true})),
      ('nobody', const Answer(null)),
      ('string', const Answer('ok')),
      ('redirect', const Answer({'action': 'redirect', 'url': 'https://s/x'})),
      (
        'redirect-http',
        const Answer({'action': 'redirect', 'url': 'http://s'}),
      ),
      ('redirect-nourl', const Answer({'action': 'redirect'})),
      ('redirect-num', const Answer({'action': 'redirect', 'url': 5})),
      ('url', const Answer({'url': 'https://pay/x'})),
      ('url-empty', const Answer({'url': ''})),
      ('url-num', const Answer({'url': 1})),
      ('url-list', const Answer([1])),
      ('409', const Answer({'code': 'resume_instead'}, status: 409)),
      ('403nm', _notMember),
      (
        'checkout',
        const Answer({
          'checkout_url': 'https://claude.multitecua.com/x?lang=es',
        }),
      ),
      (
        'checkout-tier',
        const Answer({
          'checkout_url': 'https://claude.multitecua.com/x?tier=premium',
        }),
      ),
      (
        'checkout-other',
        const Answer({'checkout_url': 'https://stripe.com/c'}),
      ),
      (
        'checkout-http',
        const Answer({'checkout_url': 'http://claude.multitecua.com/'}),
      ),
    ]) {
      final paths = [
        '/v1/membership/renew',
        '/v1/membership/portal',
        '/v1/membership/join',
        '/v1/membership/cancel',
        '/v1/membership/resume',
        '/v1/claude/waitlist',
        '/v1/claude/seats',
        '/v1/claude/seats/sub_A1/cancel',
        '/v1/claude/seats/sub_A1/resume',
        '/v1/claude/seats/sub_A1/portal',
      ];
      final api = FakeApi({for (final p in paths) p: answer});
      final r = liveSubs(api, _clock);
      w('== writes $name');
      w('renew ${d(await r.startRenewal())}');
      w('portal ${d(await r.openBillingPortal())}');
      w('join ${d(await r.joinUrl())}');
      w('cancel ${d(await r.cancel(reason: CancelReason.finishedStudies))}');
      w('cancel0 ${d(await r.cancel())}');
      w('resume ${d(await r.resumeMembership())}');
      w('wait ${d(await r.joinClaudeWaitlist())}');
      w('add ${d(await r.addClaudeAccount(ClaudeTier.standard))}');
      w('cA ${d(await r.cancelClaudeAccount('sub_A1'))}');
      w('rA ${d(await r.resumeClaudeAccount('sub_A1'))}');
      w('pA ${d(await r.claudeAccountPortal('sub_A1'))}');
      w('bad ${d(await r.cancelClaudeAccount('../x'))}');
      w('bad2 ${d(await r.claudeAccountPortal('sub_'))}');
      w('log ${api.log}');
    }
  });

  contract('live others', () async {
    final api = FakeApi({
      '/v1/events?include=tentative': const Answer({
        'events': [
          {
            'id': 'e1',
            'title': 'T',
            'starts_at': '2027-01',
            'tentative': true,
            'image_url': '/img/1.png',
            'category': 'social',
          },
          {
            'id': 'e2',
            'title': 'T2',
            'starts_at': '2027-01-05',
            'ends_at': 5,
            'all_day': 'yes',
            'date_precision': 3,
            'signup_url': '',
            'image_url': 'https://i/x.png',
            'attendees_count': 4.6,
            'location': 'L',
            'summary': 'S',
            'free': true,
            'attending': true,
          },
          {
            'id': 'e3',
            'title': 'T3',
            'starts_at': '2027-01-05T00:00:00',
            'ends_at': '2027-01-05T23:59:00',
            'category': 7,
          },
          {
            'id': 'e4',
            'title': 'T4',
            'starts_at': '2027-01-05T18:00:00Z',
            'all_day': true,
            'date_precision': 'month',
          },
          'junk',
        ],
      }),
      '/v1/announcements': const Answer({
        'announcements': [
          {'id': 'a', 'title': 'A', 'published_at': '2026-11-01T10:00:00Z'},
          {
            'id': 'b',
            'title': 'B',
            'published_at': '2026-11-02',
            'summary': 'S',
            'url': 'https://x',
            'board_only': true,
          },
        ],
      }),
      '/v1/notifications': const Answer({
        'notifications': [
          {'id': 'n1', 'kind': 'payment', 'at': '2026-11-01', 'unread': true},
          {
            'id': 'n2',
            'kind': 9,
            'title': 'X',
            'detail': 'Y',
            'at': '2026-11-03T10:00:00',
          },
          {'id': 'n3', 'kind': 'board', 'at': '2026-11-02', 'unread': true},
        ],
      }),
      '/v1/junta/summary': const Answer({
        'members_count': '5',
        'pending_approvals': 2.9,
        'seats_total': null,
      }),
      '/v1/junta/approvals': const Answer({
        'approvals': [
          {
            'id': 'p',
            'first_name': 'F',
            'paid_hours_ago': 'x',
            'hours_left': 4,
          },
          <String, Object?>{},
        ],
      }),
      '/v1/junta/services': const Answer({
        'services': [
          {'name': 'M', 'ok': true},
          {'ok': false},
        ],
      }),
      '/v1/links': const Answer({
        'links': [
          {'id': 'l1', 'title': 'L1', 'url': 'https://a', 'category': 'board'},
          {'id': 'l2', 'title': 'L2', 'url': 'x y', 'description': 'D'},
        ],
      }),
      '/v1/minecraft': const Answer({
        'online': true,
        'players_online': 3.0,
        'players_max': '20',
        'version': '1',
        'access_until': '2027-06-01',
        'max_ips': 'x',
        'addresses': [
          {'id': 'i', 'label': 'L', 'masked_ip': 'M', 'added_at': 'bad'},
          5,
        ],
      }),
      '/v1/services/apps': const Answer({
        'apps': [
          {
            'name': 'a',
            'url': 'https://a',
            'status': 'running',
            'quota_used': 1,
          },
          {'status': 'weird'},
        ],
      }),
      '/v1/services/highlights': const Answer({'library_books': 3}),
    });
    final ev = liveEvents(api);
    w('== live events ${d(await ev.getEvents())}');
    w('attend ${d(await ev.setAttending('e1', attending: true))}');
    w('ann ${d(await liveAnn(api).getAnnouncements())}');
    final n = liveNotifs(api);
    w('notifs ${d(await n.getNotifications())}');
    w('read ${d(await n.markAllRead())}');
    w('notifs2 ${d(await n.getNotifications())}');
    final j = liveJunta(api);
    w(
      'junta ${d(await j.getSummary())} ${d(await j.getPendingApprovals())} '
      '${d(await j.getServiceHealth())} ${d(await j.decide('p', approve: true))}',
    );
    final l = liveLinks(api);
    w('links ${d(await l.getLinks())}');
    final s = liveServices(api);
    w('mc ${d(await s.getMinecraftStatus())}');
    w('apps ${d(await s.getCloudApps())}');
    w('hl ${d(await s.getHighlights())}');
    w(
      'allow ${d(await s.allowMyIp(label: 'x'))} ${d(await s.removeAllowedIp('i'))}',
    );
    w('log ${api.log}');

    // Error bodies and malformed payloads.
    final bad = FakeApi({
      '/v1/events?include=tentative': const Answer({
        'events': [
          {'id': 'e', 'title': 'T', 'starts_at': 'not a date'},
        ],
      }),
      '/v1/announcements': const Answer({'code': 'x'}, status: 503),
      '/v1/notifications': const Answer([]),
      '/v1/junta/summary': const Answer({'code': 'not_board'}, status: 403),
      '/v1/links': const Answer({
        'links': [
          {'id': 'l', 'title': 'T'},
        ],
      }),
      '/v1/minecraft': const Answer({'addresses': 'x'}),
      '/v1/services/apps': const Answer({'apps': 'x'}),
      '/v1/services/highlights': const Answer('x'),
    });
    w('== bad events ${d(await liveEvents(bad).getEvents())}');
    w('ann ${d(await liveAnn(bad).getAnnouncements())}');
    w('notifs ${d(await liveNotifs(bad).getNotifications())}');
    w('junta ${d(await liveJunta(bad).getSummary())}');
    w('links ${d(await liveLinks(bad).getLinks())}');
    final sb = liveServices(bad);
    w(
      'mc ${d(await sb.getMinecraftStatus())} ${d(await sb.getCloudApps())} '
      '${d(await sb.getHighlights())}',
    );
  });

  contract('demo subscriptions', () async {
    for (final sc in DemoScenario.values) {
      final store = DemoScenarioStore(initial: sc);
      final r = demoSubs(store, _clock);
      w('== demo $sc');
      w('profile ${d(await r.getProfile())}');
      w('membership ${d(await r.getMembership())}');
      w('quote ${d(await r.quoteRenewal())}');
      w('preview ${d(await r.previewCancellation())}');
      w('claude ${d(await r.getClaudeAccounts())}');
      w('cancel ${d(await r.cancel(reason: CancelReason.other))}');
      w('membership ${d(await r.getMembership())}');
      w('resume ${d(await r.resumeMembership())}');
      w('membership ${d(await r.getMembership())}');
      w('cA ${d(await r.cancelClaudeAccount('sub_demoE2'))}');
      w('claude ${d(await r.getClaudeAccounts())}');
      w('add ${d(await r.addClaudeAccount(ClaudeTier.premium))}');
      w(
        'wait ${d(await r.joinClaudeWaitlist())} '
        '${d(await r.startRenewal())} ${d(await r.openBillingPortal())} '
        '${d(await r.joinUrl())} ${d(await r.claudeAccountPortal('x'))}',
      );
      // Switch scenario: session actions reset.
      await r.cancel();
      await store.select(DemoScenario.active);
      w(
        'after-switch ${d(await r.getMembership())} '
        '${d(await r.getClaudeAccounts())}',
      );
      store.simulateOffline();
      w('offline profile ${d(await r.getProfile())}');
      w('offline membership ${d(await r.getMembership())}');
      w('offline claude ${d(await r.getClaudeAccounts())}');
      w('offline quote ${d(await r.quoteRenewal())}');
      w('offline preview ${d(await r.previewCancellation())}');
    }
    // Offline before the first load does not fail.
    final store = DemoScenarioStore()..simulateOffline();
    final r = demoSubs(store, _clock);
    w(
      '== offline-first ${d(await r.getProfile())} '
      '${d(await r.getClaudeAccounts())} ${d(await r.getMembership())} '
      '${d(await r.getProfile())}',
    );
  });

  contract('demo others', () async {
    final a = demoAgenda(_clock);
    w('== demo events ${d(await a.events.getEvents())}');
    w('attend ${d(await a.events.setAttending('ev-ia', attending: true))}');
    w(
      'attend-again ${d(await a.events.setAttending('ev-ia', attending: true))}',
    );
    w(
      'attend-missing ${d(await a.events.setAttending('nope', attending: true))}',
    );
    w('ann ${d(await a.ann.getAnnouncements())}');
    w('notifs ${d(await a.notifs.getNotifications())}');
    w('read ${d(await a.notifs.markAllRead())}');
    w('notifs2 ${d(await a.notifs.getNotifications())}');
    final a2 = demoAgenda(_clock);
    w(
      'read-first ${d(await a2.notifs.markAllRead())} '
      '${d(await a2.notifs.getNotifications())}',
    );
    final j = demoJunta();
    w(
      'junta ${d(await j.getSummary())} ${d(await j.getPendingApprovals())} '
      '${d(await j.getServiceHealth())}',
    );
    w(
      'decide ${d(await j.decide('ap-2', approve: false))} '
      '${d(await j.getSummary())} ${d(await j.getPendingApprovals())}',
    );
    final l = demoLinks();
    w('links ${d(await l.getLinks())}');
    final s = demoServices(_clock);
    w('mc ${d(await s.getMinecraftStatus())}');
    w('apps ${d(await s.getCloudApps())} hl ${d(await s.getHighlights())}');
    w('allow ${d(await s.allowMyIp())}');
    w('allow2 ${d(await s.allowMyIp(label: 'y'))}');
    w('remove ${d(await s.removeAllowedIp('ip-1'))}');
  });
}
