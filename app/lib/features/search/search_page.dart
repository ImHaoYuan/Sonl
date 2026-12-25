import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../data/local/models/local_models.dart';
import 'search_controller.dart';

/// 全局搜索页 `/search`，也可传入 convId 作为会话内搜索。
///
/// 只依赖 B 的路由与主题，不修改 B/C 任何文件。
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.initialQuery = '', this.convId});

  final String initialQuery;
  final String? convId;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _input = TextEditingController();

  @override
  void initState() {
    super.initState();
    _input.text = widget.initialQuery;
    if (widget.initialQuery.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(searchControllerProvider.notifier)
            .search(widget.initialQuery, convId: widget.convId);
      });
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    ref
        .read(searchControllerProvider.notifier)
        .scheduleSearch(value, convId: widget.convId);
  }

  void _openHit(SearchHit hit) {
    final msgId = hit.messageId ?? hit.refId ?? '';
    if (hit.kind == SearchHitKind.contact) {
      context.push('/contacts');
      return;
    }
    if (hit.convId == null) return;
    var query = '?name=${Uri.encodeComponent(hit.title)}';
    if (hit.kind == SearchHitKind.message && msgId.isNotEmpty) {
      query += '&msgId=${Uri.encodeComponent(msgId)}';
    }
    context.push('/chat/${hit.convId}$query');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final grouped = <SearchHitKind, List<SearchHit>>{};
    for (final hit in state.hits) {
      grouped.putIfAbsent(hit.kind, () => []).add(hit);
    }

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _input,
          autofocus: true,
          onChanged: _onChanged,
          decoration: InputDecoration(
            hintText: widget.convId == null ? '搜索消息、联系人、群聊' : '搜索本会话消息',
            border: InputBorder.none,
            suffixIcon: _input.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _input.clear();
                      ref.read(searchControllerProvider.notifier).clear();
                      setState(() {});
                    },
                  ),
          ),
        ),
      ),
      body: SafeArea(
        child: switch (state) {
          SearchState(:final loading) when loading && state.hits.isEmpty =>
            const LoadingView(message: '正在搜索…'),
          SearchState(:final error) when error != null => ErrorRetryView(
            message: error,
            onRetry: () => ref
                .read(searchControllerProvider.notifier)
                .search(state.query, convId: widget.convId),
          ),
          SearchState(:final hits) when hits.isEmpty => EmptyState(
            icon: state.query.isEmpty
                ? Icons.search_rounded
                : Icons.search_off_rounded,
            title: state.query.isEmpty ? '输入关键字开始搜索' : '没有找到相关结果',
          ),
          _ => ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              for (final entry in grouped.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Text(
                    entry.key.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: tokens.accent,
                    ),
                  ),
                ),
                for (final hit in entry.value)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(
                        switch (hit.kind) {
                          SearchHitKind.message => Icons.chat_bubble_outline,
                          SearchHitKind.contact => Icons.person_outline,
                          SearchHitKind.group => Icons.group_outlined,
                        },
                        color: theme.colorScheme.onPrimaryContainer,
                        size: 20,
                      ),
                    ),
                    title: _HighlightedText(
                      text: hit.title,
                      keyword: state.query,
                      style: theme.textTheme.bodyLarge,
                    ),
                    subtitle: hit.snippet == null
                        ? null
                        : _HighlightedText(
                            text: hit.snippet!,
                            keyword: state.query,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: tokens.textSecondary,
                            ),
                          ),
                    onTap: () => _openHit(hit),
                  ),
              ],
            ],
          ),
        },
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.keyword,
    this.style,
  });

  final String text;
  final String keyword;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = style ?? theme.textTheme.bodyLarge;
    final color = context.tokens.accent;
    if (keyword.isEmpty) return Text(text, style: baseStyle, maxLines: 1);
    final lowerText = text.toLowerCase();
    final lowerKey = keyword.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final index = lowerText.indexOf(lowerKey, start);
      if (index < 0) break;
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index), style: baseStyle));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + keyword.length),
          style: baseStyle?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      start = index + keyword.length;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start), style: baseStyle));
    }
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(children: spans, style: baseStyle),
    );
  }
}

extension on SearchHitKind {
  String get label => switch (this) {
    SearchHitKind.message => '消息',
    SearchHitKind.contact => '联系人',
    SearchHitKind.group => '群聊',
  };
}
