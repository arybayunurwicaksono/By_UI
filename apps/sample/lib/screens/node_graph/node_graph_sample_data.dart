import 'package:by_ui/by_ui.dart';
import 'package:flutter/material.dart';

/// Sample payload model for [ByNodeGraph] showcase nodes.
class NodeGraphSampleData {
  final String title;
  final String subtitle;
  final String metric;
  final IconData icon;
  final bool isRoot;

  const NodeGraphSampleData({
    required this.title,
    required this.subtitle,
    required this.metric,
    required this.icon,
    this.isRoot = false,
  });
}

/// Companion dataset factory for [NodeGraphShowcaseScreen].
class NodeGraphSampleFactory {
  const NodeGraphSampleFactory._();

  static ({ByNode<NodeGraphSampleData> root, List<ByEdge> edges})
  buildCallTracePreset() {
    final n1a1 = ByNode<NodeGraphSampleData>(
      id: 'n1a_1',
      data: const NodeGraphSampleData(
        title: 'SIP Trunk Alpha',
        subtitle: 'Telkom Metro-E',
        metric: '9 calls',
        icon: Icons.settings_input_antenna_rounded,
      ),
    );
    final n1a2 = ByNode<NodeGraphSampleData>(
      id: 'n1a_2',
      data: const NodeGraphSampleData(
        title: 'SIP Trunk Beta',
        subtitle: 'Redundant Fiber',
        metric: '6 calls',
        icon: Icons.cable_rounded,
      ),
    );

    final n1a = ByNode<NodeGraphSampleData>(
      id: 'n1a',
      data: const NodeGraphSampleData(
        title: '+62 812-9910-4411',
        subtitle: 'Primary Relay',
        metric: '15 calls',
        icon: Icons.call_made_rounded,
      ),
      children: [n1a1, n1a2],
    );

    final n1b1 = ByNode<NodeGraphSampleData>(
      id: 'n1b_1',
      data: const NodeGraphSampleData(
        title: 'Edge Proxy SG',
        subtitle: 'Cross-Border',
        metric: '5 calls',
        icon: Icons.public_rounded,
      ),
    );
    final n1b2 = ByNode<NodeGraphSampleData>(
      id: 'n1b_2',
      data: const NodeGraphSampleData(
        title: 'Backup Line ID',
        subtitle: 'Failover Pool',
        metric: '4 calls',
        icon: Icons.settings_backup_restore_rounded,
      ),
    );

    final n1b = ByNode<NodeGraphSampleData>(
      id: 'n1b',
      data: const NodeGraphSampleData(
        title: '+62 811-2040-8812',
        subtitle: 'Fallback Gateway',
        metric: '9 calls',
        icon: Icons.alt_route_rounded,
      ),
      children: [n1b1, n1b2],
    );

    final n1c = ByNode<NodeGraphSampleData>(
      id: 'n1c',
      data: const NodeGraphSampleData(
        title: 'Voice Analytics',
        subtitle: 'Sentiment Stream',
        metric: '24 streams',
        icon: Icons.graphic_eq_rounded,
      ),
    );

    final c1 = ByNode<NodeGraphSampleData>(
      id: 'c1',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: '+62 813-4421-0098',
        subtitle: 'Jakarta Hub',
        metric: '24 calls',
        icon: Icons.hub_rounded,
      ),
      children: [n1a, n1b, n1c],
    );

    final c2a1 = ByNode<NodeGraphSampleData>(
      id: 'c2a_1',
      data: const NodeGraphSampleData(
        title: 'East Java POP',
        subtitle: 'Cluster SBY-01',
        metric: '8 calls',
        icon: Icons.dns_rounded,
      ),
    );
    final c2a2 = ByNode<NodeGraphSampleData>(
      id: 'c2a_2',
      data: const NodeGraphSampleData(
        title: 'Bali Relay',
        subtitle: 'Denpasar Edge',
        metric: '5 calls',
        icon: Icons.cell_tower_rounded,
      ),
    );

    final c2a = ByNode<NodeGraphSampleData>(
      id: 'c2a',
      data: const NodeGraphSampleData(
        title: '+62 818-7731-5502',
        subtitle: 'Surabaya Node',
        metric: '13 calls',
        icon: Icons.router_rounded,
      ),
      children: [c2a1, c2a2],
    );
    final c2b = ByNode<NodeGraphSampleData>(
      id: 'c2b',
      data: const NodeGraphSampleData(
        title: '+62 819-3310-7744',
        subtitle: 'Semarang Node',
        metric: '6 calls',
        icon: Icons.router_rounded,
      ),
    );
    final c2c = ByNode<NodeGraphSampleData>(
      id: 'c2c',
      data: const NodeGraphSampleData(
        title: '+62 815-9902-1180',
        subtitle: 'Yogyakarta Node',
        metric: '4 calls',
        icon: Icons.lan_rounded,
      ),
    );

    final c2 = ByNode<NodeGraphSampleData>(
      id: 'c2',
      data: const NodeGraphSampleData(
        title: '+62 817-5501-1200',
        subtitle: 'Bandung Hub',
        metric: '23 calls',
        icon: Icons.hub_rounded,
      ),
      children: [c2a, c2b, c2c],
    );

    final c3a = ByNode<NodeGraphSampleData>(
      id: 'c3a',
      data: const NodeGraphSampleData(
        title: '+62 821-6004-2211',
        subtitle: 'Batam Gateway',
        metric: '7 calls',
        icon: Icons.router_rounded,
      ),
    );
    final c3b = ByNode<NodeGraphSampleData>(
      id: 'c3b',
      data: const NodeGraphSampleData(
        title: '+62 822-7100-9930',
        subtitle: 'Palembang Relay',
        metric: '5 calls',
        icon: Icons.cell_tower_rounded,
      ),
    );

    final c3 = ByNode<NodeGraphSampleData>(
      id: 'c3',
      data: const NodeGraphSampleData(
        title: '+62 852-9001-3341',
        subtitle: 'Medan Hub',
        metric: '12 calls',
        icon: Icons.hub_rounded,
      ),
      children: [c3a, c3b],
    );

    final c4 = ByNode<NodeGraphSampleData>(
      id: 'c4',
      data: const NodeGraphSampleData(
        title: '+62 853-1120-8800',
        subtitle: 'Audit Endpoint',
        metric: '4 calls',
        icon: Icons.verified_user_rounded,
      ),
    );

    final root = ByNode<NodeGraphSampleData>(
      id: 'root',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: '+62 811-0001-9900',
        subtitle: 'Origin Caller',
        metric: '63 total',
        icon: Icons.phone_in_talk_rounded,
        isRoot: true,
      ),
      children: [c1, c2, c3, c4],
    );

    const edges = [
      ByEdge(sourceId: 'root', targetId: 'c1', label: '24 calls'),
      ByEdge(sourceId: 'root', targetId: 'c2', label: '23 calls'),
      ByEdge(sourceId: 'root', targetId: 'c3', label: '12 calls'),
      ByEdge(sourceId: 'root', targetId: 'c4', label: '4 calls'),
      ByEdge(sourceId: 'c1', targetId: 'n1a', label: '15 calls'),
      ByEdge(sourceId: 'c1', targetId: 'n1b', label: '9 calls'),
      ByEdge(sourceId: 'c1', targetId: 'n1c', label: 'tap'),
      ByEdge(sourceId: 'n1a', targetId: 'n1a_1', label: '9 calls'),
      ByEdge(sourceId: 'n1a', targetId: 'n1a_2', label: '6 calls'),
      ByEdge(sourceId: 'n1b', targetId: 'n1b_1', label: '5 calls'),
      ByEdge(sourceId: 'n1b', targetId: 'n1b_2', label: '4 calls'),
      ByEdge(sourceId: 'c2', targetId: 'c2a', label: '13 calls'),
      ByEdge(sourceId: 'c2', targetId: 'c2b', label: '6 calls'),
      ByEdge(sourceId: 'c2', targetId: 'c2c', label: '4 calls'),
      ByEdge(sourceId: 'c2a', targetId: 'c2a_1', label: '8 calls'),
      ByEdge(sourceId: 'c2a', targetId: 'c2a_2', label: '5 calls'),
      ByEdge(sourceId: 'c3', targetId: 'c3a', label: '7 calls'),
      ByEdge(sourceId: 'c3', targetId: 'c3b', label: '5 calls'),
      ByEdge(
        sourceId: 'c1',
        targetId: 'c2',
        label: 'sync',
        type: ByEdgeType.lateral,
      ),
      ByEdge(
        sourceId: 'c2',
        targetId: 'c3',
        label: 'failover',
        type: ByEdgeType.lateral,
      ),
    ];

    return (root: root, edges: edges);
  }

  static ({ByNode<NodeGraphSampleData> root, List<ByEdge> edges})
  buildOrgHierarchyPreset() {
    final feUi = ByNode<NodeGraphSampleData>(
      id: 'fe_ui',
      data: const NodeGraphSampleData(
        title: 'By_UI Kit',
        subtitle: 'Component Lib',
        metric: '3 Devs',
        icon: Icons.layers_rounded,
      ),
    );
    final fePerf = ByNode<NodeGraphSampleData>(
      id: 'fe_perf',
      data: const NodeGraphSampleData(
        title: 'Rendering Engine',
        subtitle: 'Canvas & Shaders',
        metric: '3 Devs',
        icon: Icons.speed_rounded,
      ),
    );
    final fe = ByNode<NodeGraphSampleData>(
      id: 'fe',
      data: const NodeGraphSampleData(
        title: 'Flutter Core',
        subtitle: '6 Engineers',
        metric: 'UI Kit',
        icon: Icons.widgets_rounded,
      ),
      children: [feUi, fePerf],
    );

    final beApi = ByNode<NodeGraphSampleData>(
      id: 'be_api',
      data: const NodeGraphSampleData(
        title: 'Core Gateway',
        subtitle: 'gRPC & REST',
        metric: '4 Devs',
        icon: Icons.api_rounded,
      ),
    );
    final beDb = ByNode<NodeGraphSampleData>(
      id: 'be_db',
      data: const NodeGraphSampleData(
        title: 'Data Platform',
        subtitle: 'Streaming ETL',
        metric: '3 Devs',
        icon: Icons.storage_rounded,
      ),
    );
    final be = ByNode<NodeGraphSampleData>(
      id: 'be',
      data: const NodeGraphSampleData(
        title: 'Backend Infra',
        subtitle: '7 Engineers',
        metric: 'Services',
        icon: Icons.dns_rounded,
      ),
      children: [beApi, beDb],
    );

    final ds = ByNode<NodeGraphSampleData>(
      id: 'ds',
      data: const NodeGraphSampleData(
        title: 'Design Systems',
        subtitle: '3 Designers',
        metric: 'Tokens',
        icon: Icons.palette_rounded,
      ),
    );
    final eng = ByNode<NodeGraphSampleData>(
      id: 'eng',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: 'VP Engineering',
        subtitle: 'Platform Team',
        metric: '16 Members',
        icon: Icons.engineering_rounded,
      ),
      children: [fe, be, ds],
    );

    final pm = ByNode<NodeGraphSampleData>(
      id: 'pm',
      data: const NodeGraphSampleData(
        title: 'Product Managers',
        subtitle: 'Discovery & Specs',
        metric: '2 Leads',
        icon: Icons.assignment_rounded,
      ),
    );
    final qaE2e = ByNode<NodeGraphSampleData>(
      id: 'qa_e2e',
      data: const NodeGraphSampleData(
        title: 'E2E Automation',
        subtitle: 'Integration Tests',
        metric: '98% Pass',
        icon: Icons.verified_rounded,
      ),
    );
    final qaPerf = ByNode<NodeGraphSampleData>(
      id: 'qa_perf',
      data: const NodeGraphSampleData(
        title: 'Load Testing',
        subtitle: 'Benchmark Suite',
        metric: '10k RPS',
        icon: Icons.analytics_rounded,
      ),
    );
    final qa = ByNode<NodeGraphSampleData>(
      id: 'qa',
      data: const NodeGraphSampleData(
        title: 'QA & Release',
        subtitle: 'Quality Gate',
        metric: '4 Engineers',
        icon: Icons.bug_report_rounded,
      ),
      children: [qaE2e, qaPerf],
    );
    final prod = ByNode<NodeGraphSampleData>(
      id: 'prod',
      data: const NodeGraphSampleData(
        title: 'Product Lead',
        subtitle: 'Roadmap & QA',
        metric: '6 Members',
        icon: Icons.track_changes_rounded,
      ),
      children: [pm, qa],
    );

    final secApp = ByNode<NodeGraphSampleData>(
      id: 'sec_app',
      data: const NodeGraphSampleData(
        title: 'AppSec Audit',
        subtitle: 'Zero-Trust Review',
        metric: 'SOC2',
        icon: Icons.shield_rounded,
      ),
    );
    final secOps = ByNode<NodeGraphSampleData>(
      id: 'sec_ops',
      data: const NodeGraphSampleData(
        title: 'Cloud SRE',
        subtitle: '24/7 On-Call',
        metric: '99.99%',
        icon: Icons.cloud_sync_rounded,
      ),
    );
    final sec = ByNode<NodeGraphSampleData>(
      id: 'sec',
      data: const NodeGraphSampleData(
        title: 'Security & SRE',
        subtitle: 'Reliability',
        metric: '4 Members',
        icon: Icons.security_rounded,
      ),
      children: [secApp, secOps],
    );

    final root = ByNode<NodeGraphSampleData>(
      id: 'ceo',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: 'Chief Technology',
        subtitle: 'Executive',
        metric: '27 Total',
        icon: Icons.apartment_rounded,
        isRoot: true,
      ),
      children: [eng, prod, sec],
    );

    const edges = [
      ByEdge(sourceId: 'ceo', targetId: 'eng', label: 'direct'),
      ByEdge(sourceId: 'ceo', targetId: 'prod', label: 'direct'),
      ByEdge(sourceId: 'ceo', targetId: 'sec', label: 'direct'),
      ByEdge(sourceId: 'eng', targetId: 'fe', label: '6 devs'),
      ByEdge(sourceId: 'eng', targetId: 'be', label: '7 devs'),
      ByEdge(sourceId: 'eng', targetId: 'ds', label: '3 leads'),
      ByEdge(sourceId: 'fe', targetId: 'fe_ui', label: '3 devs'),
      ByEdge(sourceId: 'fe', targetId: 'fe_perf', label: '3 devs'),
      ByEdge(sourceId: 'be', targetId: 'be_api', label: '4 devs'),
      ByEdge(sourceId: 'be', targetId: 'be_db', label: '3 devs'),
      ByEdge(sourceId: 'prod', targetId: 'pm', label: '2 leads'),
      ByEdge(sourceId: 'prod', targetId: 'qa', label: '4 QA'),
      ByEdge(sourceId: 'qa', targetId: 'qa_e2e', label: 'suite'),
      ByEdge(sourceId: 'qa', targetId: 'qa_perf', label: 'bench'),
      ByEdge(sourceId: 'sec', targetId: 'sec_app', label: 'audit'),
      ByEdge(sourceId: 'sec', targetId: 'sec_ops', label: 'sre'),
      ByEdge(
        sourceId: 'eng',
        targetId: 'prod',
        label: 'sprint',
        type: ByEdgeType.lateral,
      ),
      ByEdge(
        sourceId: 'be',
        targetId: 'sec_ops',
        label: 'on-call',
        type: ByEdgeType.lateral,
      ),
    ];

    return (root: root, edges: edges);
  }

  static ({ByNode<NodeGraphSampleData> root, List<ByEdge> edges})
  buildServiceFlowPreset() {
    final dbRead = ByNode<NodeGraphSampleData>(
      id: 'db_read',
      data: const NodeGraphSampleData(
        title: 'Read Replica',
        subtitle: 'Multi-AZ Pool',
        metric: '2ms p95',
        icon: Icons.copy_all_rounded,
      ),
    );
    final dbWal = ByNode<NodeGraphSampleData>(
      id: 'db_wal',
      data: const NodeGraphSampleData(
        title: 'WAL Archive',
        subtitle: 'Point-in-Time',
        metric: 'S3 Sync',
        icon: Icons.backup_rounded,
      ),
    );
    final db = ByNode<NodeGraphSampleData>(
      id: 'db',
      data: const NodeGraphSampleData(
        title: 'PostgreSQL',
        subtitle: 'Primary Cluster',
        metric: '4ms p95',
        icon: Icons.storage_rounded,
      ),
      children: [dbRead, dbWal],
    );
    final cache = ByNode<NodeGraphSampleData>(
      id: 'cache',
      data: const NodeGraphSampleData(
        title: 'Redis Cache',
        subtitle: 'Edge TTL 60s',
        metric: '0.8ms',
        icon: Icons.bolt_rounded,
      ),
    );
    final idp = ByNode<NodeGraphSampleData>(
      id: 'idp',
      data: const NodeGraphSampleData(
        title: 'OAuth2 IdP',
        subtitle: 'OIDC Provider',
        metric: '12ms',
        icon: Icons.key_rounded,
      ),
    );
    final auth = ByNode<NodeGraphSampleData>(
      id: 'auth',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: 'Auth Service',
        subtitle: 'JWT + OAuth2',
        metric: '99.98%',
        icon: Icons.lock_rounded,
      ),
      children: [db, cache, idp],
    );

    final stripe = ByNode<NodeGraphSampleData>(
      id: 'stripe',
      data: const NodeGraphSampleData(
        title: 'Payment PSP',
        subtitle: 'Card & QRIS',
        metric: '320ms',
        icon: Icons.credit_card_rounded,
      ),
    );
    final ledger = ByNode<NodeGraphSampleData>(
      id: 'ledger',
      data: const NodeGraphSampleData(
        title: 'Ledger DB',
        subtitle: 'Double-Entry',
        metric: 'ACID',
        icon: Icons.account_balance_rounded,
      ),
    );
    final invoice = ByNode<NodeGraphSampleData>(
      id: 'invoice',
      data: const NodeGraphSampleData(
        title: 'Invoice PDF',
        subtitle: 'Async Renderer',
        metric: '85/min',
        icon: Icons.picture_as_pdf_rounded,
      ),
    );
    final billing = ByNode<NodeGraphSampleData>(
      id: 'billing',
      data: const NodeGraphSampleData(
        title: 'Billing Worker',
        subtitle: 'Async Queue',
        metric: '120/min',
        icon: Icons.receipt_long_rounded,
      ),
      children: [stripe, ledger, invoice],
    );

    final push = ByNode<NodeGraphSampleData>(
      id: 'push',
      data: const NodeGraphSampleData(
        title: 'FCM / APNs',
        subtitle: 'Mobile Push',
        metric: '450/sec',
        icon: Icons.notifications_active_rounded,
      ),
    );
    final email = ByNode<NodeGraphSampleData>(
      id: 'email',
      data: const NodeGraphSampleData(
        title: 'SMTP Relay',
        subtitle: 'Transactional',
        metric: '99.4%',
        icon: Icons.mark_email_read_rounded,
      ),
    );
    final notify = ByNode<NodeGraphSampleData>(
      id: 'notify',
      data: const NodeGraphSampleData(
        title: 'Notification Hub',
        subtitle: 'Fan-out Bus',
        metric: '600/sec',
        icon: Icons.campaign_rounded,
      ),
      children: [push, email],
    );

    final root = ByNode<NodeGraphSampleData>(
      id: 'gateway',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: 'API Gateway',
        subtitle: 'Edge Ingress',
        metric: '1.4k rps',
        icon: Icons.cloud_done_rounded,
        isRoot: true,
      ),
      children: [auth, billing, notify],
    );

    const edges = [
      ByEdge(sourceId: 'gateway', targetId: 'auth', label: 'verify'),
      ByEdge(sourceId: 'gateway', targetId: 'billing', label: 'events'),
      ByEdge(sourceId: 'gateway', targetId: 'notify', label: 'dispatch'),
      ByEdge(sourceId: 'auth', targetId: 'db', label: 'query'),
      ByEdge(sourceId: 'auth', targetId: 'cache', label: 'lookup'),
      ByEdge(sourceId: 'auth', targetId: 'idp', label: 'token'),
      ByEdge(sourceId: 'db', targetId: 'db_read', label: 'read'),
      ByEdge(sourceId: 'db', targetId: 'db_wal', label: 'archive'),
      ByEdge(sourceId: 'billing', targetId: 'stripe', label: 'charge'),
      ByEdge(sourceId: 'billing', targetId: 'ledger', label: 'post'),
      ByEdge(sourceId: 'billing', targetId: 'invoice', label: 'render'),
      ByEdge(sourceId: 'notify', targetId: 'push', label: 'push'),
      ByEdge(sourceId: 'notify', targetId: 'email', label: 'mail'),
      ByEdge(
        sourceId: 'auth',
        targetId: 'billing',
        label: 'session',
        type: ByEdgeType.lateral,
      ),
      ByEdge(
        sourceId: 'billing',
        targetId: 'notify',
        label: 'receipt',
        type: ByEdgeType.lateral,
      ),
    ];

    return (root: root, edges: edges);
  }

  static ({ByNode<NodeGraphSampleData> root, List<ByEdge> edges})
  buildFamilyTreePreset() {
    final cucu1 = ByNode<NodeGraphSampleData>(
      id: 'fam_cucu_1',
      data: const NodeGraphSampleData(
        title: 'Raka Pratama',
        subtitle: 'Gen 3 • Anak ke-1',
        metric: '2016',
        icon: Icons.child_care_rounded,
      ),
    );
    final cucu2 = ByNode<NodeGraphSampleData>(
      id: 'fam_cucu_2',
      data: const NodeGraphSampleData(
        title: 'Nadia Pratama',
        subtitle: 'Gen 3 • Anak ke-2',
        metric: '2019',
        icon: Icons.child_care_rounded,
      ),
    );
    final cucu3 = ByNode<NodeGraphSampleData>(
      id: 'fam_cucu_3',
      data: const NodeGraphSampleData(
        title: 'Fajar Pratama',
        subtitle: 'Gen 3 • Anak ke-3',
        metric: '2022',
        icon: Icons.child_care_rounded,
      ),
    );
    final cucu4 = ByNode<NodeGraphSampleData>(
      id: 'fam_cucu_4',
      data: const NodeGraphSampleData(
        title: 'Bima Kusuma',
        subtitle: 'Gen 3 • Putra',
        metric: '2018',
        icon: Icons.child_care_rounded,
      ),
    );
    final cucu5 = ByNode<NodeGraphSampleData>(
      id: 'fam_cucu_5',
      data: const NodeGraphSampleData(
        title: 'Tari Wijaya',
        subtitle: 'Gen 3 • Putri',
        metric: '2021',
        icon: Icons.child_care_rounded,
      ),
    );

    final istriAnak1 = ByNode<NodeGraphSampleData>(
      id: 'fam_istri_1',
      data: const NodeGraphSampleData(
        title: 'Rina Sari',
        subtitle: 'Gen 2 • Istri Budi',
        metric: '1990',
        icon: Icons.person_outline_rounded,
      ),
    );
    final anak1 = ByNode<NodeGraphSampleData>(
      id: 'fam_anak_1',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: 'Budi Pratama',
        subtitle: 'Gen 2 • Anak ke-1',
        metric: '1988',
        icon: Icons.person_rounded,
      ),
      partners: [istriAnak1],
      children: [cucu1, cucu2, cucu3],
    );
    final suamiAnak2 = ByNode<NodeGraphSampleData>(
      id: 'fam_suami_2',
      data: const NodeGraphSampleData(
        title: 'Andi Kusuma',
        subtitle: 'Gen 2 • Suami Sari',
        metric: '1989',
        icon: Icons.person_outline_rounded,
      ),
    );
    final anak2 = ByNode<NodeGraphSampleData>(
      id: 'fam_anak_2',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: 'Sari Kusuma',
        subtitle: 'Gen 2 • Anak ke-2',
        metric: '1991',
        icon: Icons.person_rounded,
      ),
      partners: [suamiAnak2],
      children: [cucu4],
    );
    final anak3 = ByNode<NodeGraphSampleData>(
      id: 'fam_anak_3',
      data: const NodeGraphSampleData(
        title: 'Dimas Wijaya',
        subtitle: 'Gen 2 • Anak ke-3',
        metric: '1995',
        icon: Icons.person_rounded,
      ),
      children: [cucu5],
    );

    final istriRoot = ByNode<NodeGraphSampleData>(
      id: 'fam_root_wife',
      data: const NodeGraphSampleData(
        title: 'Dewi Lestari',
        subtitle: 'Gen 1 • Ibu',
        metric: '1965',
        icon: Icons.person_outline_rounded,
      ),
    );
    final root = ByNode<NodeGraphSampleData>(
      id: 'fam_root',
      isExpanded: true,
      data: const NodeGraphSampleData(
        title: 'Hendra Pratama',
        subtitle: 'Gen 1 • Ayah',
        metric: '1962',
        icon: Icons.family_restroom_rounded,
        isRoot: true,
      ),
      partners: [istriRoot],
      children: [anak1, anak2, anak3],
    );

    const edges = [
      ByEdge(
        sourceId: 'fam_root',
        targetId: 'fam_root_wife',
        label: 'Spouse',
        type: ByEdgeType.lateral,
      ),
      ByEdge(
        sourceId: 'fam_anak_1',
        targetId: 'fam_istri_1',
        label: 'Spouse',
        type: ByEdgeType.lateral,
      ),
      ByEdge(
        sourceId: 'fam_anak_2',
        targetId: 'fam_suami_2',
        label: 'Spouse',
        type: ByEdgeType.lateral,
      ),
      ByEdge(sourceId: 'fam_root', targetId: 'fam_anak_1'),
      ByEdge(sourceId: 'fam_root', targetId: 'fam_anak_2'),
      ByEdge(sourceId: 'fam_root', targetId: 'fam_anak_3'),
      ByEdge(sourceId: 'fam_anak_1', targetId: 'fam_cucu_1'),
      ByEdge(sourceId: 'fam_anak_1', targetId: 'fam_cucu_2'),
      ByEdge(sourceId: 'fam_anak_1', targetId: 'fam_cucu_3'),
      ByEdge(sourceId: 'fam_anak_2', targetId: 'fam_cucu_4'),
      ByEdge(sourceId: 'fam_anak_3', targetId: 'fam_cucu_5'),
    ];

    return (root: root, edges: edges);
  }
}
