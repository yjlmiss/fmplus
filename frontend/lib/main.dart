import 'package:flutter/material.dart';

void main() {
  runApp(const FMPlusApp());
}

class FMPlusApp extends StatelessWidget {
  const FMPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FMPlus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageStorageBucket _bucket = PageStorageBucket();
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      TorrentsPage(
        key: const PageStorageKey('torrents'),
        onSnackRequested: _showSnack,
      ),
      FilesPage(
        key: const PageStorageKey('files'),
        onSnackRequested: _showSnack,
      ),
      SettingsPage(
        key: const PageStorageKey('settings'),
        onSnackRequested: _showSnack,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FMPlus 控制台'),
        actions: [
          IconButton(
            tooltip: '刷新数据',
            icon: const Icon(Icons.refresh),
            onPressed: () => _showSnack('暂未接入后端，使用示例数据'),
          ),
        ],
      ),
      body: SafeArea(
        child: PageStorage(
          bucket: _bucket,
          child: IndexedStack(
            index: _index,
            children: pages,
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.download),
            label: 'Transmission',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder),
            label: '文件管理',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: '基础设置',
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

enum TorrentStatus { downloading, seeding, paused, queued }

extension TorrentStatusExt on TorrentStatus {
  String get label {
    switch (this) {
      case TorrentStatus.downloading:
        return '下载中';
      case TorrentStatus.seeding:
        return '做种';
      case TorrentStatus.paused:
        return '暂停';
      case TorrentStatus.queued:
        return '排队';
    }
  }

  Color statusColor(ColorScheme colors) {
    switch (this) {
      case TorrentStatus.downloading:
        return colors.primary;
      case TorrentStatus.seeding:
        return colors.secondary;
      case TorrentStatus.paused:
        return colors.outline;
      case TorrentStatus.queued:
        return colors.tertiary;
    }
  }

  IconData get icon {
    switch (this) {
      case TorrentStatus.downloading:
        return Icons.download;
      case TorrentStatus.seeding:
        return Icons.upload;
      case TorrentStatus.paused:
        return Icons.pause;
      case TorrentStatus.queued:
        return Icons.schedule;
    }
  }
}

class TorrentItem {
  const TorrentItem({
    required this.name,
    required this.status,
    required this.progress,
    required this.sizeGiB,
    required this.completedGiB,
    required this.downloadRate,
    required this.uploadRate,
    required this.eta,
    required this.ratio,
    required this.peers,
    this.tags = const [],
  });

  final String name;
  final TorrentStatus status;
  final double progress; // 0-1
  final double sizeGiB;
  final double completedGiB;
  final double downloadRate; // MiB/s
  final double uploadRate; // MiB/s
  final Duration eta;
  final double ratio;
  final int peers;
  final List<String> tags;
}

const List<TorrentItem> _mockTorrents = [
  TorrentItem(
    name: 'The.Expanse.S06.2160p.BluRay.x265',
    status: TorrentStatus.downloading,
    progress: 0.62,
    sizeGiB: 42.8,
    completedGiB: 26.5,
    downloadRate: 8.4,
    uploadRate: 1.2,
    eta: Duration(hours: 1, minutes: 12),
    ratio: 0.45,
    peers: 54,
    tags: ['剧集', '4K'],
  ),
  TorrentItem(
    name: 'OpenSource.Conference.2023.1080p',
    status: TorrentStatus.seeding,
    progress: 1,
    sizeGiB: 12.3,
    completedGiB: 12.3,
    downloadRate: 0,
    uploadRate: 3.1,
    eta: Duration.zero,
    ratio: 2.83,
    peers: 12,
    tags: ['活动录制'],
  ),
  TorrentItem(
    name: 'Ubuntu-24.04-LTS.iso',
    status: TorrentStatus.paused,
    progress: 0.18,
    sizeGiB: 4.8,
    completedGiB: 0.9,
    downloadRate: 0,
    uploadRate: 0,
    eta: Duration(days: 99),
    ratio: 0.02,
    peers: 0,
    tags: ['系统镜像'],
  ),
  TorrentItem(
    name: 'Family.Album.4K.Remaster',
    status: TorrentStatus.queued,
    progress: 0,
    sizeGiB: 65.0,
    completedGiB: 0,
    downloadRate: 0,
    uploadRate: 0,
    eta: Duration.zero,
    ratio: 0,
    peers: 3,
    tags: ['家庭', '待整理'],
  ),
];

class TorrentsPage extends StatefulWidget {
  const TorrentsPage({super.key, required this.onSnackRequested});

  final ValueChanged<String> onSnackRequested;

  @override
  State<TorrentsPage> createState() => _TorrentsPageState();
}

class _TorrentsPageState extends State<TorrentsPage> {
  TorrentStatus? _filter;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final filtered = _mockTorrents.where((torrent) {
      final matchesFilter = _filter == null || torrent.status == _filter;
      final matchesSearch = torrent.name.toLowerCase().contains(_search);
      return matchesFilter && matchesSearch;
    }).toList();

    return Column(
      children: [
        _Toolbar(
          onRefresh: () => widget.onSnackRequested('示例数据无法刷新'),
          onSearchChanged: (value) => setState(() => _search = value.toLowerCase()),
          child: Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('全部'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final status in TorrentStatus.values)
                FilterChip(
                  label: Text(status.label),
                  selected: _filter == status,
                  onSelected: (_) => setState(() => _filter = status),
                ),
            ],
          ),
        ),
        if (filtered.isEmpty)
          const Expanded(
            child: Center(
              child: Text('暂无符合条件的种子'),
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final item = filtered[index];
                return Card.outlined(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(item.status.icon, color: item.status.statusColor(colors)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _StatusChip(status: item.status, colors: colors),
                                      ...item.tags.map(
                                        (tag) => Chip(
                                          label: Text(tag),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) => widget.onSnackRequested('[$value] ${item.name}'),
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: '置顶',
                                  child: Text('置顶下载'),
                                ),
                                const PopupMenuItem(
                                  value: '限制速率',
                                  child: Text('设置限速'),
                                ),
                                const PopupMenuItem(
                                  value: '打开目录',
                                  child: Text('打开下载目录'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(value: item.progress),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            _InfoLine(
                              icon: Icons.storage,
                              label: '大小',
                              value:
                                  '${item.completedGiB.toStringAsFixed(1)} / ${item.sizeGiB.toStringAsFixed(1)} GiB',
                            ),
                            _InfoLine(
                              icon: Icons.timer,
                              label: '剩余时间',
                              value:
                                  item.status == TorrentStatus.downloading ? _formatEta(item.eta) : '-',
                            ),
                            _InfoLine(
                              icon: Icons.swap_vert_circle,
                              label: '上下行',
                              value:
                                  '${item.downloadRate.toStringAsFixed(1)}↓ / ${item.uploadRate.toStringAsFixed(1)}↑ MiB/s',
                            ),
                            _InfoLine(
                              icon: Icons.group,
                              label: '连接',
                              value: '${item.peers} 节点',
                            ),
                            _InfoLine(
                              icon: Icons.leaderboard,
                              label: '分享率',
                              value: item.ratio.toStringAsFixed(2),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            FilledButton.icon(
                              onPressed: () => widget.onSnackRequested('已执行操作：开始 ${item.name}'),
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('开始/继续'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () => widget.onSnackRequested('已执行操作：暂停 ${item.name}'),
                              icon: const Icon(Icons.pause),
                              label: const Text('暂停'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () => widget.onSnackRequested('已执行操作：删除 ${item.name}'),
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('删除'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: filtered.length,
            ),
          ),
      ],
    );
  }

  String _formatEta(Duration eta) {
    if (eta == Duration.zero || eta.inSeconds <= 0) {
      return '—';
    }
    if (eta.inHours >= 24) {
      final days = eta.inDays;
      final hours = eta.inHours % 24;
      return '${days}天${hours}小时';
    }
    if (eta.inHours > 0) {
      final hours = eta.inHours;
      final minutes = eta.inMinutes % 60;
      return '${hours}小时${minutes}分钟';
    }
    return '${eta.inMinutes}分钟';
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.colors});

  final TorrentStatus status;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: status.statusColor(colors).withOpacity(0.15),
        child: Icon(
          status.icon,
          size: 16,
          color: status.statusColor(colors),
        ),
      ),
      label: Text(status.label),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 6),
        Text('$label: $value'),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.child,
    required this.onRefresh,
    required this.onSearchChanged,
  });

  final Widget child;
  final VoidCallback onRefresh;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 1,
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: onSearchChanged,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: '搜索种子或标签…',
                      isDense: true,
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.sync),
                  label: const Text('刷新'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class FileNode {
  const FileNode({
    required this.name,
    required this.isDirectory,
    this.sizeMiB,
    this.hardLinkCount = 1,
    this.children = const [],
  });

  final String name;
  final bool isDirectory;
  final int? sizeMiB;
  final int hardLinkCount;
  final List<FileNode> children;
}

const String _downloadRoot = '/downloads';
const String _hardlinkRoot = '/hardlinks';

const List<FileNode> _downloadTree = [
  FileNode(
    name: 'Movies',
    isDirectory: true,
    hardLinkCount: 4,
    children: [
      FileNode(
        name: 'Interstellar (2014).mkv',
        isDirectory: false,
        sizeMiB: 21200,
        hardLinkCount: 2,
      ),
      FileNode(
        name: 'Dune Part Two (2024).mkv',
        isDirectory: false,
        sizeMiB: 18650,
        hardLinkCount: 1,
      ),
      FileNode(
        name: 'Collections',
        isDirectory: true,
        hardLinkCount: 3,
        children: [
          FileNode(
            name: 'The Lord of the Rings - Extended',
            isDirectory: true,
            hardLinkCount: 3,
            children: [
              FileNode(
                name: 'Fellowship.mkv',
                isDirectory: false,
                sizeMiB: 14800,
                hardLinkCount: 2,
              ),
              FileNode(
                name: 'Two Towers.mkv',
                isDirectory: false,
                sizeMiB: 15200,
                hardLinkCount: 2,
              ),
              FileNode(
                name: 'Return of the King.mkv',
                isDirectory: false,
                sizeMiB: 16000,
                hardLinkCount: 2,
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  FileNode(
    name: 'TV Shows',
    isDirectory: true,
    hardLinkCount: 6,
    children: [
      FileNode(
        name: 'The.Expanse.S06E01.mkv',
        isDirectory: false,
        sizeMiB: 1200,
        hardLinkCount: 3,
      ),
      FileNode(
        name: 'The.Expanse.S06E02.mkv',
        isDirectory: false,
        sizeMiB: 1190,
        hardLinkCount: 3,
      ),
      FileNode(
        name: 'Andor.S01E01.mkv',
        isDirectory: false,
        sizeMiB: 980,
        hardLinkCount: 1,
      ),
    ],
  ),
  FileNode(
    name: 'Music',
    isDirectory: true,
    hardLinkCount: 2,
    children: [
      FileNode(
        name: 'Lo-fi Chill Mix.flac',
        isDirectory: false,
        sizeMiB: 540,
        hardLinkCount: 1,
      ),
      FileNode(
        name: 'Concert 2023.flac',
        isDirectory: false,
        sizeMiB: 980,
        hardLinkCount: 2,
      ),
    ],
  ),
];

const List<FileNode> _hardlinkTree = [
  FileNode(
    name: 'Movies',
    isDirectory: true,
    hardLinkCount: 4,
    children: [
      FileNode(
        name: 'Interstellar (2014).mkv',
        isDirectory: false,
        sizeMiB: 21200,
        hardLinkCount: 2,
      ),
      FileNode(
        name: 'Collections',
        isDirectory: true,
        hardLinkCount: 3,
        children: [
          FileNode(
            name: 'The Lord of the Rings - Extended',
            isDirectory: true,
            hardLinkCount: 3,
            children: [
              FileNode(
                name: 'Fellowship.mkv',
                isDirectory: false,
                sizeMiB: 14800,
                hardLinkCount: 2,
              ),
              FileNode(
                name: 'Return of the King.mkv',
                isDirectory: false,
                sizeMiB: 16000,
                hardLinkCount: 2,
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  FileNode(
    name: 'TV Shows',
    isDirectory: true,
    hardLinkCount: 4,
    children: [
      FileNode(
        name: 'The.Expanse.S06E01.mkv',
        isDirectory: false,
        sizeMiB: 1200,
        hardLinkCount: 3,
      ),
      FileNode(
        name: 'The.Expanse.S06E02.mkv',
        isDirectory: false,
        sizeMiB: 1190,
        hardLinkCount: 3,
      ),
      FileNode(
        name: 'Breaking Bad',
        isDirectory: true,
        hardLinkCount: 3,
        children: [
          FileNode(
            name: 'Season 01',
            isDirectory: true,
            hardLinkCount: 2,
            children: [
              FileNode(
                name: 'S01E01.mkv',
                isDirectory: false,
                sizeMiB: 850,
                hardLinkCount: 2,
              ),
              FileNode(
                name: 'S01E02.mkv',
                isDirectory: false,
                sizeMiB: 820,
                hardLinkCount: 2,
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  FileNode(
    name: 'Music',
    isDirectory: true,
    hardLinkCount: 2,
    children: [
      FileNode(
        name: 'Lo-fi Chill Mix.flac',
        isDirectory: false,
        sizeMiB: 540,
        hardLinkCount: 1,
      ),
    ],
  ),
];

const Map<String, String> _downloadToHardlinkRaw = {
  '$_downloadRoot/Movies/Interstellar (2014).mkv':
      '$_hardlinkRoot/Movies/Interstellar (2014).mkv',
  '$_downloadRoot/Movies/Dune Part Two (2024).mkv':
      '$_hardlinkRoot/Movies/Dune Part Two (2024).mkv',
  '$_downloadRoot/Movies/Collections/The Lord of the Rings - Extended/Fellowship.mkv':
      '$_hardlinkRoot/Movies/Collections/The Lord of the Rings - Extended/Fellowship.mkv',
  '$_downloadRoot/Movies/Collections/The Lord of the Rings - Extended/Two Towers.mkv':
      '$_hardlinkRoot/Movies/Collections/The Lord of the Rings - Extended/Two Towers.mkv',
  '$_downloadRoot/Movies/Collections/The Lord of the Rings - Extended/Return of the King.mkv':
      '$_hardlinkRoot/Movies/Collections/The Lord of the Rings - Extended/Return of the King.mkv',
  '$_downloadRoot/TV Shows/The.Expanse.S06E01.mkv':
      '$_hardlinkRoot/TV Shows/The.Expanse.S06E01.mkv',
  '$_downloadRoot/TV Shows/The.Expanse.S06E02.mkv':
      '$_hardlinkRoot/TV Shows/The.Expanse.S06E02.mkv',
  '$_downloadRoot/Music/Lo-fi Chill Mix.flac':
      '$_hardlinkRoot/Music/Lo-fi Chill Mix.flac',
};

class FilesPage extends StatefulWidget {
  const FilesPage({super.key, required this.onSnackRequested});

  final ValueChanged<String> onSnackRequested;

  @override
  State<FilesPage> createState() => _FilesPageState();
}

class _FilesPageState extends State<FilesPage> {
  final _downloadScrollController = ScrollController();
  final _hardlinkScrollController = ScrollController();

  String _search = '';
  String? _selectedDownloadPath;
  String? _selectedHardlinkPath;

  late final Map<String, String> _downloadToHardlink;
  late final Map<String, String> _hardlinkToDownload;
  late final Set<String> _downloadPathSet;
  late final Set<String> _hardlinkPathSet;

  @override
  void initState() {
    super.initState();
    _downloadToHardlink = Map.unmodifiable(_downloadToHardlinkRaw);
    _hardlinkToDownload = Map.unmodifiable({
      for (final entry in _downloadToHardlink.entries) entry.value: entry.key
    });
    _downloadPathSet = _collectPaths(_downloadTree, _downloadRoot);
    _hardlinkPathSet = _collectPaths(_hardlinkTree, _hardlinkRoot);
  }

  @override
  void dispose() {
    _downloadScrollController.dispose();
    _hardlinkScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keyword = _search.toLowerCase();
    final filteredDownloads = _filterNodes(_downloadTree, keyword);
    final filteredHardlinks = _filterNodes(_hardlinkTree, keyword);

    return Column(
      children: [
        _Toolbar(
          onRefresh: () => widget.onSnackRequested('文件树使用示例数据，无法刷新'),
          onSearchChanged: (value) => setState(() => _search = value),
          child: Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => widget.onSnackRequested('新建下载目录中的文件夹'),
                icon: const Icon(Icons.create_new_folder),
                label: const Text('在下载目录中新建'),
              ),
              OutlinedButton.icon(
                onPressed: () => widget.onSnackRequested('触发硬链接同步检查'),
                icon: const Icon(Icons.compare_arrows),
                label: const Text('同步映射检查'),
              ),
              TextButton.icon(
                onPressed: () => widget.onSnackRequested('修剪冗余硬链接'),
                icon: const Icon(Icons.link_off),
                label: const Text('修剪冗余硬链接'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 900;
                final children = [
                  _buildTreeColumn(
                    context,
                    title: '下载目录',
                    subtitle: '源目录 $_downloadRoot',
                    nodes: filteredDownloads,
                    root: _downloadRoot,
                    isDownload: true,
                    controller: _downloadScrollController,
                    emptyLabel: '下载目录暂无文件，先尝试其他筛选。',
                  ),
                  _buildTreeColumn(
                    context,
                    title: '硬链接目录',
                    subtitle: '目标目录 $_hardlinkRoot',
                    nodes: filteredHardlinks,
                    root: _hardlinkRoot,
                    isDownload: false,
                    controller: _hardlinkScrollController,
                    emptyLabel: '硬链接目录暂无文件，先尝试其他筛选。',
                  ),
                ];

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < children.length; i++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: i == 0 ? 12 : 0,
                              left: i == 1 ? 12 : 0,
                            ),
                            child: children[i],
                          ),
                        ),
                    ],
                  );
                }

                return Column(
                  children: [
                    children[0],
                    const SizedBox(height: 16),
                    children[1],
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTreeColumn(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<FileNode> nodes,
    required String root,
    required bool isDownload,
    required ScrollController controller,
    required String emptyLabel,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const Divider(height: 1),
          SizedBox(
            height: 420,
            child: Scrollbar(
              controller: controller,
              thumbVisibility: true,
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                children: nodes.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(child: Text(emptyLabel)),
                        ),
                      ]
                    : [
                        for (final node in nodes)
                          _buildNode(node, root, isDownload, 0),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FileNode> _filterNodes(List<FileNode> nodes, String keyword) {
    if (keyword.isEmpty) {
      return nodes;
    }
    return [
      for (final node in nodes)
        if (node.isDirectory)
          if (node.name.toLowerCase().contains(keyword))
            node
          else
            FileNode(
              name: node.name,
              isDirectory: true,
              sizeMiB: node.sizeMiB,
              hardLinkCount: node.hardLinkCount,
              children: _filterNodes(node.children, keyword),
            )
        else if (node.name.toLowerCase().contains(keyword)) node,
    ].where((node) {
      if (!node.isDirectory) return true;
      return node.name.toLowerCase().contains(keyword) || node.children.isNotEmpty;
    }).toList();
  }

  Widget _buildNode(FileNode node, String parentPath, bool isDownload, int depth) {
    final currentPath = '$parentPath/${node.name}';
    if (node.isDirectory) {
      final summary = _summarize(node, currentPath, isDownload);
      final hasMatch = summary.matched > 0;
      final hasMismatch = summary.unmatched > 0;
      final iconColor = hasMismatch
          ? Colors.red.shade400
          : hasMatch
              ? Colors.green.shade500
              : Theme.of(context).colorScheme.primary;

      return Padding(
        padding: EdgeInsets.only(left: depth * 12.0, right: 4, bottom: 8),
        child: Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          child: ExpansionTile(
            key: PageStorageKey('${isDownload ? 'dl' : 'hl'}:$currentPath'),
            initiallyExpanded: _shouldExpand(currentPath, isDownload) || _search.isNotEmpty,
            leading: Icon(Icons.folder, color: iconColor),
            title: Text(node.name),
            subtitle: Text('${summary.matched} 映射成功 · ${summary.unmatched} 未匹配'),
            childrenPadding: EdgeInsets.zero,
            children: [
              if (node.children.isEmpty)
                const ListTile(
                  dense: true,
                  title: Text('目录为空'),
                )
              else
                for (final child in node.children)
                  _buildNode(child, currentPath, isDownload, depth + 1),
            ],
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final isSelected = (isDownload ? _selectedDownloadPath : _selectedHardlinkPath) == currentPath;
    final statusColor = _fileStatusColor(currentPath, isDownload, theme);
    final sizeLabel = node.sizeMiB != null
        ? '${(node.sizeMiB! / 1024).toStringAsFixed(2)} GiB'
        : '未知大小';

    return Padding(
      padding: EdgeInsets.only(left: depth * 12.0 + 24, right: 4),
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 4),
        color: isSelected ? theme.colorScheme.surfaceVariant : null,
        child: ListTile(
          dense: true,
          leading: Icon(Icons.insert_drive_file, color: statusColor),
          title: Text(
            node.name,
            style: TextStyle(color: statusColor),
          ),
          subtitle: Text('硬链接 ${node.hardLinkCount} 个 · $sizeLabel'),
          trailing: Wrap(
            spacing: 4,
            children: [
              IconButton(
                tooltip: '生成硬链接',
                onPressed: () => widget.onSnackRequested('为 $currentPath 生成硬链接'),
                icon: const Icon(Icons.link),
              ),
              IconButton(
                tooltip: '重命名',
                onPressed: () => widget.onSnackRequested('重命名 $currentPath'),
                icon: const Icon(Icons.edit),
              ),
              IconButton(
                tooltip: '删除',
                onPressed: () => widget.onSnackRequested('删除 $currentPath'),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          onTap: () => _handleSelect(currentPath, isDownload),
        ),
      ),
    );
  }

  void _handleSelect(String path, bool isDownload) {
    final counterpart = isDownload
        ? _downloadToHardlink[path]
        : _hardlinkToDownload[path];

    setState(() {
      if (isDownload) {
        _selectedDownloadPath = path;
        _selectedHardlinkPath = counterpart;
      } else {
        _selectedHardlinkPath = path;
        _selectedDownloadPath = counterpart;
      }
    });

    if (counterpart != null) {
      widget.onSnackRequested('映射：$path → $counterpart');
    } else {
      widget.onSnackRequested('未找到映射：$path');
    }
  }

  bool _shouldExpand(String directoryPath, bool isDownload) {
    final selected = isDownload ? _selectedDownloadPath : _selectedHardlinkPath;
    if (selected == null) return false;
    return selected.startsWith(directoryPath);
  }

  Set<String> _collectPaths(List<FileNode> nodes, String parentPath) {
    final result = <String>{};
    for (final node in nodes) {
      final current = '$parentPath/${node.name}';
      result.add(current);
      if (node.isDirectory) {
        result.addAll(_collectPaths(node.children, current));
      }
    }
    return result;
  }

  _MatchSummary _summarize(FileNode node, String currentPath, bool isDownload) {
    if (!node.isDirectory) {
      return _isFileMatched(currentPath, isDownload)
          ? const _MatchSummary(matched: 1, unmatched: 0)
          : const _MatchSummary(matched: 0, unmatched: 1);
    }
    var matched = 0;
    var unmatched = 0;
    for (final child in node.children) {
      final summary = _summarize(child, '$currentPath/${child.name}', isDownload);
      matched += summary.matched;
      unmatched += summary.unmatched;
    }
    return _MatchSummary(matched: matched, unmatched: unmatched);
  }

  bool _isFileMatched(String path, bool isDownload) {
    final counterpart = isDownload
        ? _downloadToHardlink[path]
        : _hardlinkToDownload[path];
    if (counterpart == null) {
      return false;
    }
    final exists = isDownload
        ? _hardlinkPathSet.contains(counterpart)
        : _downloadPathSet.contains(counterpart);
    return exists;
  }

  Color _fileStatusColor(String path, bool isDownload, ThemeData theme) {
    return _isFileMatched(path, isDownload)
        ? Colors.green.shade600
        : Colors.red.shade500;
  }
}

class _MatchSummary {
  const _MatchSummary({required this.matched, required this.unmatched});

  final int matched;
  final int unmatched;
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.onSnackRequested});

  final ValueChanged<String> onSnackRequested;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _rpcController = TextEditingController(text: 'http://localhost:9091/transmission/rpc');
  final _usernameController = TextEditingController(text: 'transmission');
  final _passwordController = TextEditingController(text: '');
  final _downloadDirController =
      TextEditingController(text: '/volume1/downloads');
  final _hardlinkDirController =
      TextEditingController(text: '/volume1/media/hardlinks');

  bool _autoPrune = true;
  bool _autoStartSeeding = true;
  bool _enableNotifications = false;

  @override
  void dispose() {
    _rpcController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _downloadDirController.dispose();
    _hardlinkDirController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 720;
        final content = <Widget>[
          _buildConnectionCard(),
          _buildDirectoryCard(),
          _buildPreferencesCard(),
        ];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '基础设置',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                '配置 Transmission RPC、下载目录以及刮削硬链接目录。当前页面为示例状态，可直接调整参数并体验交互。',
              ),
              const SizedBox(height: 24),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < content.length; i++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: i == content.length - 1 ? 0 : 16),
                          child: content[i],
                        ),
                      ),
                  ],
                )
              else
                ...content.map((child) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: child,
                    )),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: _saveSettings,
                  icon: const Icon(Icons.save),
                  label: const Text('保存设置'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConnectionCard() {
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transmission 连接',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _rpcController,
              decoration: const InputDecoration(
                labelText: 'RPC 地址',
                hintText: 'http://host:port/transmission/rpc',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: '用户名',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: '密码',
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => widget.onSnackRequested('测试连接 ${_rpcController.text}'),
              icon: const Icon(Icons.wifi_tethering),
              label: const Text('测试连接'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectoryCard() {
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('目录配置', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _downloadDirController,
              decoration: const InputDecoration(
                labelText: '下载目录',
                helperText: 'Transmission 下载完成的默认目录',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _hardlinkDirController,
              decoration: const InputDecoration(
                labelText: '刮削/硬链接目录',
                helperText: '整理后的硬链接目录（可理解为媒体库）',
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => widget.onSnackRequested('选择目录（示例按钮）'),
              icon: const Icon(Icons.folder_open),
              label: const Text('浏览 NAS 目录'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesCard() {
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('自动化与通知',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _autoPrune,
              onChanged: (value) => setState(() => _autoPrune = value),
              title: const Text('定期修剪冗余硬链接'),
              subtitle: const Text('维持硬链接目录整洁，移除无引用文件'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _autoStartSeeding,
              onChanged: (value) => setState(() => _autoStartSeeding = value),
              title: const Text('下载完成后自动做种'),
              subtitle: const Text('保持种子活跃，提高分享率'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _enableNotifications,
              onChanged: (value) => setState(() => _enableNotifications = value),
              title: const Text('启用通知推送'),
              subtitle: const Text('通过 Telegram/邮件通知下载与硬链接状态'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveSettings() {
    FocusScope.of(context).unfocus();
    widget.onSnackRequested('设置已保存 (示例)');
  }
}
