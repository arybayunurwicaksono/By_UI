import 'package:by_ui/by_ui.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/by_code_dialog.dart';
import '../../widgets/by_color_palette.dart';
import '../../widgets/by_drawer.dart';
import '../../widgets/by_showcase_choice_chip.dart';
import '../../widgets/by_showcase_control_card.dart';
import '../../widgets/by_showcase_header.dart';
import '../../widgets/by_showcase_integration_banner.dart';
import '../../widgets/by_showcase_preset_card.dart';
import '../../widgets/by_showcase_preview_card.dart';
import '../../widgets/by_showcase_slider_tile.dart';
import '../../widgets/widget_params_dialog.dart';
import 'node_graph/node_graph_sample_data.dart';

/// Interactive showcase screen for [ByNodeGraph].
class NodeGraphShowcaseScreen extends StatefulWidget {
  const NodeGraphShowcaseScreen({super.key});

  @override
  State<NodeGraphShowcaseScreen> createState() =>
      _NodeGraphShowcaseScreenState();
}

class _NodeGraphShowcaseScreenState extends State<NodeGraphShowcaseScreen> {
  final ByNodeGraphController _graphController = ByNodeGraphController();

  late ByNode<NodeGraphSampleData> _rootNode;
  late List<ByEdge> _edges;
  String? _selectedNodeTitle;
  String? _focusedNodeId;

  // Toggleable features
  bool _enableNodeTooltip = true;
  bool _dismissTooltipOnTapOutside = true;
  bool _enableNodeFocus = true;
  bool _showGrid = true;
  bool _showControls = true;
  bool _autoFocusOnExpand = true;
  bool _initialFitToScreen = false;
  bool _showEdgeArrows = true;
  bool _showResetZoomButton = false;
  bool _showLegend = true;
  Alignment _controlsAlignment = Alignment.bottomLeft;
  Alignment _legendAlignment = Alignment.topLeft;
  Axis _controlsAxis = Axis.vertical;
  bool _expandIconEnabled = true;
  bool _enablePulse = true;
  ByExpandPlacement _expandPlacement = ByExpandPlacement.nodeCorner;
  bool _simulateAsyncLoading = true;
  bool _isMaximized = false;
  int _activePresetIndex = 0;

  // Geometry
  ByGraphDirection _direction = ByGraphDirection.horizontal;
  ByEdgeStyle _edgeStyle = ByEdgeStyle.bezier;
  ByEdgeLabelPosition _edgeLabelPosition = ByEdgeLabelPosition.onLine;
  double _edgeLabelLineGap = 6.0;
  double _nodeWidth = 210.0;
  double _nodeHeight = 58.0;
  double _horizontalSpacing = 110.0;
  double _verticalSpacing = 24.0;
  double _partnerSpacing = 24.0;
  double _gridSpacing = 24.0;

  // Colors
  int _selectedAccentIndex = 0;
  int _selectedLoadingBorderColorIndex = 0;

  static const List<ShowcaseColorOption> _accentOptions = [
    ShowcaseColorOption('Primary Indigo', AppColors.primary),
    ShowcaseColorOption('Sky Cyan', AppColors.cyanAccent),
    ShowcaseColorOption('Violet Neon', AppColors.primaryAccent),
    ShowcaseColorOption('Electric Blue', Color(0xFF2563EB)),
    ShowcaseColorOption('Emerald Mint', AppColors.success),
    ShowcaseColorOption('Teal Mint', Color(0xFF14B8A6)),
    ShowcaseColorOption('Amber Gold', AppColors.warning),
    ShowcaseColorOption('Coral Orange', Color(0xFFF97316)),
    ShowcaseColorOption('Crimson Rose', AppColors.error),
    ShowcaseColorOption('Fuchsia Glow', Color(0xFFD946EF)),
    ShowcaseColorOption('Slate Charcoal', Color(0xFF334155)),
    ShowcaseColorOption('Pure White', Colors.white),
  ];

  static const List<ShowcaseColorOption> _loadingBorderColorOptions = [
    ShowcaseColorOption('Pure White', Colors.white),
    ShowcaseColorOption('Sky Cyan', AppColors.cyanAccent),
    ShowcaseColorOption('Primary Indigo', AppColors.primary),
    ShowcaseColorOption('Violet Neon', AppColors.primaryAccent),
    ShowcaseColorOption('Electric Blue', Color(0xFF2563EB)),
    ShowcaseColorOption('Emerald Mint', AppColors.success),
    ShowcaseColorOption('Amber Gold', AppColors.warning),
    ShowcaseColorOption('Coral Orange', Color(0xFFF97316)),
    ShowcaseColorOption('Crimson Rose', AppColors.error),
    ShowcaseColorOption('Fuchsia Glow', Color(0xFFD946EF)),
    ShowcaseColorOption('Slate Charcoal', Color(0xFF0F172A)),
  ];

  @override
  void initState() {
    super.initState();
    _loadPreset(0);
  }

  @override
  void dispose() {
    _graphController.dispose();
    super.dispose();
  }

  void _loadPreset(int index) {
    final preset = switch (index) {
      1 => NodeGraphSampleFactory.buildOrgHierarchyPreset(),
      2 => NodeGraphSampleFactory.buildServiceFlowPreset(),
      3 => NodeGraphSampleFactory.buildFamilyTreePreset(),
      _ => NodeGraphSampleFactory.buildCallTracePreset(),
    };
    _rootNode = preset.root;
    _edges = preset.edges;
    _activePresetIndex = index;
    _selectedNodeTitle = null;
    _focusedNodeId = null;
    if (index == 3) {
      _direction = ByGraphDirection.vertical;
      _edgeStyle = ByEdgeStyle.orthogonal;
      _horizontalSpacing = 36.0;
      _verticalSpacing = 84.0;
      _partnerSpacing = 72.0;
      _expandPlacement = ByExpandPlacement.partnerMidpoint;
      _edgeLabelPosition = ByEdgeLabelPosition.aboveLine;
      _edgeLabelLineGap = 14.0;
    } else {
      _direction = ByGraphDirection.horizontal;
      _edgeStyle = ByEdgeStyle.bezier;
      _horizontalSpacing = 110.0;
      _verticalSpacing = 24.0;
      _partnerSpacing = 24.0;
      _expandPlacement = ByExpandPlacement.nodeCorner;
      _edgeLabelPosition = ByEdgeLabelPosition.onLine;
      _edgeLabelLineGap = 6.0;
    }
  }

  void _resetToDefaults() {
    setState(() {
      _loadPreset(0);
      _enableNodeTooltip = true;
      _dismissTooltipOnTapOutside = true;
      _enableNodeFocus = true;
      _showGrid = true;
      _showControls = true;
      _autoFocusOnExpand = true;
      _initialFitToScreen = false;
      _showEdgeArrows = true;
      _showResetZoomButton = false;
      _showLegend = true;
      _controlsAlignment = Alignment.bottomLeft;
      _legendAlignment = Alignment.topLeft;
      _controlsAxis = Axis.vertical;
      _expandIconEnabled = true;
      _enablePulse = true;
      _expandPlacement = ByExpandPlacement.nodeCorner;
      _edgeLabelPosition = ByEdgeLabelPosition.onLine;
      _edgeLabelLineGap = 6.0;
      _simulateAsyncLoading = true;
      _nodeWidth = 210.0;
      _nodeHeight = 58.0;
      _horizontalSpacing = 110.0;
      _verticalSpacing = 24.0;
      _partnerSpacing = 24.0;
      _gridSpacing = 24.0;
      _selectedAccentIndex = 0;
      _selectedLoadingBorderColorIndex = 0;
    });
    _graphController.resetZoom();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor =
        _accentOptions[_selectedAccentIndex].color ?? AppColors.primary;

    return PopScope(
      canPop: !_isMaximized,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isMaximized) {
          setState(() => _isMaximized = false);
        }
      },
      child: ByScrollScope(
        child: Scaffold(
          backgroundColor: colors.scaffoldBg,
          extendBodyBehindAppBar: true,
          drawer: const ByDrawer(activeComponent: 'ByNodeGraph'),
          appBar: ByAppBar(
            child: ByShowcaseHeader(
              componentName: 'ByNodeGraph',
              titleSuffix: _isMaximized ? 'Live Preview' : 'Showcase',
              onReset: _isMaximized ? null : _resetToDefaults,
              onOpenParams: _isMaximized
                  ? null
                  : () => _showParamsDialog(context),
              onViewCode: () => _showCodeDialog(context),
              extraActions: _isMaximized
                  ? [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.unfold_more_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        tooltip: 'Expand All',
                        onPressed: _graphController.expandAll,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.center_focus_strong_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        tooltip: 'Reset View',
                        onPressed: _graphController.resetZoom,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.fullscreen_exit_rounded,
                          color: colors.textPrimary,
                          size: 22,
                        ),
                        tooltip: 'Minimize Preview',
                        onPressed: () => setState(() => _isMaximized = false),
                      ),
                    ]
                  : null,
            ),
          ),
          body: _isMaximized
              ? Padding(
                  padding: EdgeInsets.only(
                    top: ByAppBar.getContentTopPadding(context, extra: 4),
                  ),
                  child: _buildGraphWidget(
                    colors: colors,
                    isDark: isDark,
                    accentColor: accentColor,
                  ),
                )
              : ListView(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    ByAppBar.getContentTopPadding(context, extra: 10),
                    12,
                    24,
                  ),
                  children: [
                    // Layer 1: Active Configuration Preview
                    ByShowcasePreviewCard(
                      icon: Icons.account_tree_rounded,
                      subtitle:
                          'Live metrics for ByNodeGraph configuration state',
                      description: _selectedNodeTitle != null
                          ? 'Selected node: $_selectedNodeTitle'
                          : 'Pan 2D canvas freely, zoom, or tap nodes & expand buttons.',
                      metrics: [
                        ByMetricBadge(
                          label: 'Tooltip',
                          value: _enableNodeTooltip ? 'ON' : 'OFF',
                        ),
                        ByMetricBadge(
                          label: 'Grid',
                          value: _showGrid
                              ? '${_gridSpacing.toInt()}px'
                              : 'OFF',
                        ),
                        ByMetricBadge(
                          label: 'Pulse',
                          value: _enablePulse ? 'ON' : 'OFF',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Layer 2: Preset Example
                    ByShowcasePresetCard(
                      presets: [
                        ByShowcasePresetItem(
                          label: 'Call Trace Tree',
                          themeColor: accentColor,
                          isSelected: _activePresetIndex == 0,
                          onTap: () => setState(() => _loadPreset(0)),
                        ),
                        ByShowcasePresetItem(
                          label: 'Org Hierarchy',
                          themeColor: accentColor,
                          isSelected: _activePresetIndex == 1,
                          onTap: () => setState(() => _loadPreset(1)),
                        ),
                        ByShowcasePresetItem(
                          label: 'Service Flow',
                          themeColor: accentColor,
                          isSelected: _activePresetIndex == 2,
                          onTap: () => setState(() => _loadPreset(2)),
                        ),
                        ByShowcasePresetItem(
                          label: 'Family Tree',
                          themeColor: accentColor,
                          isSelected: _activePresetIndex == 3,
                          onTap: () => setState(() => _loadPreset(3)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Layer 3: Integration Banner
                    const ByShowcaseIntegrationBanner(
                      componentName: 'ByAppBar & ByDrawer',
                      description:
                          'Infinite 2D pan/zoom canvas with custom node-tap tooltips and one-shot radar pulse expand buttons.',
                    ),
                    const SizedBox(height: 12),

                    // Layer 4: Live Interactive Graph Canvas
                    Container(
                      decoration: BoxDecoration(
                        color: colors.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.hub_rounded,
                                  size: 18,
                                  color: accentColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Interactive Infinite Canvas',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle.fieldLabel.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.code_rounded,
                                    size: 18,
                                  ),
                                  tooltip: 'View Code',
                                  onPressed: () => _showCodeDialog(context),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.center_focus_strong_rounded,
                                    size: 18,
                                  ),
                                  tooltip: 'Reset View',
                                  onPressed: _graphController.resetZoom,
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.fullscreen_rounded,
                                    size: 20,
                                  ),
                                  tooltip: 'Maximize Preview',
                                  onPressed: () =>
                                      setState(() => _isMaximized = true),
                                ),
                              ],
                            ),
                          ),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: colors.border,
                          ),
                          SizedBox(
                            height: 340,
                            child: _buildGraphWidget(
                              colors: colors,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Layer 5: Numbered Control Cards
                    ByShowcaseControlCard(
                      title: '1. NODE INTERACTION & TOOLTIP',
                      icon: Icons.touch_app_rounded,
                      children: [
                        ByShowcaseSwitchTile(
                          title: 'Enable Node Focus & Path Highlight',
                          subtitle:
                              'Highlights correlation edges from root, styles tapped node, and centers camera (tap outside to reset)',
                          value: _enableNodeFocus,
                          onChanged: (val) => setState(() {
                            _enableNodeFocus = val;
                            if (!val) _focusedNodeId = null;
                          }),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Enable Node-Tap Tooltip',
                          subtitle:
                              'Toggle custom anchored tooltip when a node is pressed',
                          value: _enableNodeTooltip,
                          onChanged: (val) =>
                              setState(() => _enableNodeTooltip = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Dismiss Tooltip on Tap Outside',
                          subtitle:
                              'Closes active node tooltip when tapping empty canvas area',
                          value: _dismissTooltipOnTapOutside,
                          onChanged: (val) =>
                              setState(() => _dismissTooltipOnTapOutside = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Show Infinite Grid Background',
                          subtitle:
                              'Renders infinite viewport-synced square grid lines',
                          value: _showGrid,
                          onChanged: (val) => setState(() => _showGrid = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Show Canvas Zoom Controls',
                          subtitle:
                              'Displays floating Zoom In, Zoom Out, and Fit All Nodes buttons',
                          value: _showControls,
                          onChanged: (val) =>
                              setState(() => _showControls = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Auto-Focus on Expand',
                          subtitle:
                              'Smoothly pans camera to frame expanded node and its children',
                          value: _autoFocusOnExpand,
                          onChanged: (val) =>
                              setState(() => _autoFocusOnExpand = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Initial Fit to Screen',
                          subtitle:
                              'Automatically fits all visible nodes on first load',
                          value: _initialFitToScreen,
                          onChanged: (val) =>
                              setState(() => _initialFitToScreen = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ByShowcaseControlCard(
                      title: '2. EXPAND BUTTON & RADAR PULSE',
                      icon: Icons.radar_rounded,
                      children: [
                        ByShowcaseSwitchTile(
                          title: 'Show Expand/Collapse Button',
                          subtitle:
                              'Displays circular + / - toggle at the top-right corner',
                          value: _expandIconEnabled,
                          onChanged: (val) =>
                              setState(() => _expandIconEnabled = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'One-Shot Radar Pulse Effect',
                          subtitle:
                              'Triggers expanding pop & radar wave animation on tap',
                          value: _enablePulse,
                          onChanged: (val) =>
                              setState(() => _enablePulse = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Simulate Async API Loading',
                          subtitle:
                              'Spins dynamic border around + button before expanding children',
                          value: _simulateAsyncLoading,
                          onChanged: (val) =>
                              setState(() => _simulateAsyncLoading = val),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Expand Button Placement:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ByShowcaseChoiceChip(
                                label: 'Node Corner',
                                isSelected:
                                    _expandPlacement ==
                                    ByExpandPlacement.nodeCorner,
                                onTap: () => setState(
                                  () => _expandPlacement =
                                      ByExpandPlacement.nodeCorner,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ByShowcaseChoiceChip(
                                label: 'Partner Midpoint',
                                isSelected:
                                    _expandPlacement ==
                                    ByExpandPlacement.partnerMidpoint,
                                onTap: () => setState(
                                  () => _expandPlacement =
                                      ByExpandPlacement.partnerMidpoint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ByShowcaseControlCard(
                      title: '3. CANVAS & LAYOUT GEOMETRY',
                      icon: Icons.straighten_rounded,
                      children: [
                        Text(
                          'Layout Direction:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ByShowcaseChoiceChip(
                                label: 'Horizontal',
                                isSelected:
                                    _direction == ByGraphDirection.horizontal,
                                onTap: () => setState(
                                  () =>
                                      _direction = ByGraphDirection.horizontal,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ByShowcaseChoiceChip(
                                label: 'Vertical (Family Tree)',
                                isSelected:
                                    _direction == ByGraphDirection.vertical,
                                onTap: () => setState(
                                  () => _direction = ByGraphDirection.vertical,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Edge Style:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ByShowcaseChoiceChip(
                                label: 'Bezier',
                                isSelected: _edgeStyle == ByEdgeStyle.bezier,
                                onTap: () => setState(
                                  () => _edgeStyle = ByEdgeStyle.bezier,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ByShowcaseChoiceChip(
                                label: 'Orthogonal (Pedigree)',
                                isSelected:
                                    _edgeStyle == ByEdgeStyle.orthogonal,
                                onTap: () => setState(
                                  () => _edgeStyle = ByEdgeStyle.orthogonal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Edge Label Position:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ByShowcaseChoiceChip(
                                label: 'On Line',
                                isSelected:
                                    _edgeLabelPosition ==
                                    ByEdgeLabelPosition.onLine,
                                onTap: () => setState(
                                  () => _edgeLabelPosition =
                                      ByEdgeLabelPosition.onLine,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ByShowcaseChoiceChip(
                                label: 'Above Line',
                                isSelected:
                                    _edgeLabelPosition ==
                                    ByEdgeLabelPosition.aboveLine,
                                onTap: () => setState(
                                  () => _edgeLabelPosition =
                                      ByEdgeLabelPosition.aboveLine,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ByShowcaseChoiceChip(
                                label: 'Below Line',
                                isSelected:
                                    _edgeLabelPosition ==
                                    ByEdgeLabelPosition.belowLine,
                                onTap: () => setState(
                                  () => _edgeLabelPosition =
                                      ByEdgeLabelPosition.belowLine,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_edgeLabelPosition !=
                            ByEdgeLabelPosition.onLine) ...[
                          const SizedBox(height: 10),
                          ByShowcaseSliderTile(
                            label: 'Edge Label Line Gap:',
                            valueText: '${_edgeLabelLineGap.toInt()}px',
                            value: _edgeLabelLineGap,
                            min: 0.0,
                            max: 24.0,
                            divisions: 12,
                            onChanged: (val) =>
                                setState(() => _edgeLabelLineGap = val),
                          ),
                        ],
                        const SizedBox(height: 12),
                        ByShowcaseSliderTile(
                          label: 'Node Width:',
                          valueText: '${_nodeWidth.toInt()}px',
                          value: _nodeWidth,
                          min: 160.0,
                          max: 260.0,
                          divisions: 10,
                          onChanged: (val) => setState(() => _nodeWidth = val),
                        ),
                        const SizedBox(height: 10),
                        ByShowcaseSliderTile(
                          label: 'Horizontal Spacing:',
                          valueText: '${_horizontalSpacing.toInt()}px',
                          value: _horizontalSpacing,
                          min: 24.0,
                          max: 180.0,
                          divisions: 13,
                          onChanged: (val) =>
                              setState(() => _horizontalSpacing = val),
                        ),
                        const SizedBox(height: 10),
                        ByShowcaseSliderTile(
                          label: 'Vertical Spacing:',
                          valueText: '${_verticalSpacing.toInt()}px',
                          value: _verticalSpacing,
                          min: 12.0,
                          max: 120.0,
                          divisions: 9,
                          onChanged: (val) =>
                              setState(() => _verticalSpacing = val),
                        ),
                        const SizedBox(height: 10),
                        ByShowcaseSliderTile(
                          label: 'Partner Spacing:',
                          valueText: '${_partnerSpacing.toInt()}px',
                          value: _partnerSpacing,
                          min: 12.0,
                          max: 120.0,
                          divisions: 18,
                          onChanged: (val) =>
                              setState(() => _partnerSpacing = val),
                        ),
                        const SizedBox(height: 10),
                        ByShowcaseSliderTile(
                          label: 'Infinite Grid Spacing:',
                          valueText: '${_gridSpacing.toInt()}px',
                          value: _gridSpacing,
                          min: 16.0,
                          max: 48.0,
                          divisions: 8,
                          onChanged: (val) =>
                              setState(() => _gridSpacing = val),
                        ),
                        const SizedBox(height: 12),
                        ByShowcaseSwitchTile(
                          title: 'Show Edge Direction Arrows',
                          subtitle:
                              'Renders directional arrowheads on hierarchy Bezier curves',
                          value: _showEdgeArrows,
                          onChanged: (val) =>
                              setState(() => _showEdgeArrows = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Show Reset Zoom Button',
                          subtitle:
                              'Adds a 1:1 Reset Zoom button to the floating controls panel',
                          value: _showResetZoomButton,
                          onChanged: (val) =>
                              setState(() => _showResetZoomButton = val),
                        ),
                        const SizedBox(height: 8),
                        ByShowcaseSwitchTile(
                          title: 'Show Canvas Legend',
                          subtitle:
                              'Displays collapsible legend card and toggle button in action panel',
                          value: _showLegend,
                          onChanged: (val) => setState(() => _showLegend = val),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Legend Position:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final entry in const <(String, Alignment)>[
                                ('Top Left', Alignment.topLeft),
                                ('Top Right', Alignment.topRight),
                                ('Bottom Left', Alignment.bottomLeft),
                                ('Bottom Right', Alignment.bottomRight),
                              ]) ...[
                                ByShowcaseChoiceChip(
                                  label: entry.$1,
                                  isSelected: _legendAlignment == entry.$2,
                                  onTap: () => setState(
                                    () => _legendAlignment = entry.$2,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Controls Position:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final entry in const <(String, Alignment)>[
                                ('Bottom Right', Alignment.bottomRight),
                                ('Bottom Left', Alignment.bottomLeft),
                                ('Top Right', Alignment.topRight),
                                ('Top Left', Alignment.topLeft),
                              ]) ...[
                                ByShowcaseChoiceChip(
                                  label: entry.$1,
                                  isSelected: _controlsAlignment == entry.$2,
                                  onTap: () => setState(
                                    () => _controlsAlignment = entry.$2,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Controls Orientation:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ByShowcaseChoiceChip(
                                label: 'Vertical',
                                isSelected: _controlsAxis == Axis.vertical,
                                onTap: () => setState(
                                  () => _controlsAxis = Axis.vertical,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ByShowcaseChoiceChip(
                                label: 'Horizontal',
                                isSelected: _controlsAxis == Axis.horizontal,
                                onTap: () => setState(
                                  () => _controlsAxis = Axis.horizontal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ByShowcaseControlCard(
                      title: '4. ACCENT COLOR PALETTE',
                      icon: Icons.palette_rounded,
                      children: [
                        Text(
                          'Node & Expand Button Accent:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ByColorPalette.fromOptions(
                          options: _accentOptions,
                          selectedIndex: _selectedAccentIndex,
                          onSelected: (idx) =>
                              setState(() => _selectedAccentIndex = idx),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Loading Dynamic Border Color:',
                          style: AppTextStyle.fieldLabel.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ByColorPalette.fromOptions(
                          options: _loadingBorderColorOptions,
                          selectedIndex: _selectedLoadingBorderColorIndex,
                          onSelected: (idx) => setState(
                            () => _selectedLoadingBorderColorIndex = idx,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildGraphWidget({
    required AppColorPalette colors,
    required bool isDark,
    required Color accentColor,
  }) {
    final loadingBorderColor =
        _loadingBorderColorOptions[_selectedLoadingBorderColorIndex].color ??
        Colors.white;

    return ByNodeGraph<NodeGraphSampleData>(
      rootNode: _rootNode,
      edges: _edges,
      controller: _graphController,
      showGrid: _showGrid,
      autoFocusOnExpand: _autoFocusOnExpand,
      initialFitToScreen: _initialFitToScreen,
      controlsConfig: ByGraphControlsConfig(
        enabled: _showControls,
        alignment: _controlsAlignment,
        axis: _controlsAxis,
        showResetZoomButton: _showResetZoomButton,
      ),
      legendConfig: ByGraphLegendConfig(
        enabled: _showLegend,
        alignment: _legendAlignment,
        items: [
          ByGraphLegendItem.line(
            label: 'Direct contact',
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF334155),
          ),
          ByGraphLegendItem.dashedLine(
            label: 'Correlation between numbers on screen',
            color: accentColor,
          ),
          const ByGraphLegendItem.badge(
            label: 'Probability Below 50%',
            text: '%',
            color: Color(0xFF15803D),
          ),
          const ByGraphLegendItem.badge(
            label: 'Probability 50-69%',
            text: '%',
            color: Color(0xFFA16207),
          ),
          const ByGraphLegendItem.badge(
            label: 'Probability 70% and above',
            text: '%',
            color: Color(0xFFB91C1C),
          ),
        ],
      ),
      enableNodeTooltip: _enableNodeTooltip,
      enableNodeFocus: _enableNodeFocus,
      focusedEdgeColor: accentColor,
      onNodeFocusChanged: (node) {
        setState(() => _focusedNodeId = node?.id);
      },
      tooltipConfig: ByNodeTooltipConfig(
        dismissOnTapOutside: _dismissTooltipOnTapOutside,
      ),
      config: ByGraphConfig(
        direction: _direction,
        edgeStyle: _edgeStyle,
        nodeWidth: _nodeWidth,
        nodeHeight: _nodeHeight,
        horizontalSpacing: _horizontalSpacing,
        verticalSpacing: _verticalSpacing,
        partnerSpacing: _partnerSpacing,
        gridSpacing: _gridSpacing,
        showEdgeArrows: _showEdgeArrows,
        edgeLabelPosition: _edgeLabelPosition,
        edgeLabelLineGap: _edgeLabelLineGap,
        canvasBackgroundColor: colors.scaffoldBg,
      ),
      expandIconConfig: ByExpandIconConfig(
        enabled: _expandIconEnabled,
        enablePulse: _enablePulse,
        placement: _expandPlacement,
        backgroundColor: accentColor,
        iconColor: accentColor.computeLuminance() > 0.55
            ? const Color(0xFF0F172A)
            : Colors.white,
        loadingPulseColors: [
          loadingBorderColor,
          loadingBorderColor.withValues(alpha: 0.7),
        ],
      ),
      onBeforeExpand: _simulateAsyncLoading
          ? (node) async {
              await Future<void>.delayed(const Duration(milliseconds: 1400));
              return mounted;
            }
          : null,
      onNodeTap: (node) {
        setState(() => _selectedNodeTitle = node.data.title);
      },
      nodeTooltipBuilder: (context, node) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(node.data.icon, size: 16, color: accentColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    node.data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.fieldLabel.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${node.data.subtitle} • ${node.data.metric}',
              style: AppTextStyle.caption.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              'Children: ${node.children.length} (${node.isExpanded ? 'Expanded' : 'Collapsed'})',
              style: AppTextStyle.caption.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      },
      nodeBuilder: (context, node) {
        final bool isFocused = _enableNodeFocus && _focusedNodeId == node.id;
        final bool isInPath =
            _enableNodeFocus &&
            _focusedNodeId != null &&
            _graphController.isNodeInFocusedPath(node.id);
        final Color defaultBorderCol = isDark
            ? const Color(0xFF334155)
            : const Color(0xFFCBD5E1);
        final Color borderCol = (node.data.isRoot || isFocused)
            ? accentColor
            : (isInPath
                  ? accentColor.withValues(alpha: 0.65)
                  : defaultBorderCol);
        final Color cardBgCol = isFocused
            ? Color.alphaBlend(
                accentColor.withValues(alpha: isDark ? 0.24 : 0.14),
                colors.cardBg,
              )
            : colors.cardBg;
        final Color noteCol = isFocused
            ? accentColor.withValues(alpha: isDark ? 0.92 : 0.85)
            : colors.textMuted;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: cardBgCol,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderCol,
              width: (node.data.isRoot || isFocused) ? 1.8 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isFocused
                    ? accentColor.withValues(alpha: isDark ? 0.28 : 0.18)
                    : Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                blurRadius: isFocused ? 14 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                node.data.icon,
                size: 18,
                color: (node.data.isRoot || isFocused)
                    ? accentColor
                    : colors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      node.data.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.caption.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      node.data.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.caption.copyWith(
                        color: noteCol,
                        fontSize: 10,
                        fontWeight: isFocused
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _generateCodeSnippet() {
    final buffer = StringBuffer();
    buffer.writeln('ByNodeGraph<MyNodeData>(');
    buffer.writeln('  rootNode: rootNode,');
    buffer.writeln('  edges: allEdges,');
    buffer.writeln('  showGrid: $_showGrid,');
    buffer.writeln('  autoFocusOnExpand: $_autoFocusOnExpand,');
    buffer.writeln('  initialFitToScreen: $_initialFitToScreen,');
    buffer.writeln('  controlsConfig: const ByGraphControlsConfig(');
    buffer.writeln('    enabled: $_showControls,');
    buffer.writeln('    axis: $_controlsAxis,');
    buffer.writeln('    showResetZoomButton: $_showResetZoomButton,');
    buffer.writeln('  ),');
    if (_showLegend) {
      buffer.writeln('  legendConfig: const ByGraphLegendConfig(');
      buffer.writeln('    items: [');
      buffer.writeln(
        "      ByGraphLegendItem.line(label: 'Direct contact', color: Colors.slate),",
      );
      buffer.writeln(
        "      ByGraphLegendItem.dashedLine(label: 'Correlation', color: Colors.indigo),",
      );
      buffer.writeln(
        "      ByGraphLegendItem.badge(label: 'Below 50%', text: '%', color: Colors.green),",
      );
      buffer.writeln('    ],');
      buffer.writeln('  ),');
    }
    buffer.writeln('  enableNodeTooltip: $_enableNodeTooltip,');
    buffer.writeln('  enableNodeFocus: $_enableNodeFocus,');
    if (_enableNodeFocus) {
      buffer.writeln('  focusedEdgeColor: Colors.indigo,');
    }
    buffer.writeln('  config: const ByGraphConfig(');
    if (_direction != ByGraphDirection.horizontal) {
      buffer.writeln('    direction: ByGraphDirection.vertical,');
    }
    if (_edgeStyle != ByEdgeStyle.bezier) {
      buffer.writeln('    edgeStyle: ByEdgeStyle.orthogonal,');
    }
    buffer.writeln('    nodeWidth: ${_nodeWidth.toStringAsFixed(0)},');
    buffer.writeln('    nodeHeight: ${_nodeHeight.toStringAsFixed(0)},');
    buffer.writeln(
      '    horizontalSpacing: ${_horizontalSpacing.toStringAsFixed(0)},',
    );
    buffer.writeln(
      '    verticalSpacing: ${_verticalSpacing.toStringAsFixed(0)},',
    );
    buffer.writeln('    gridSpacing: ${_gridSpacing.toStringAsFixed(0)},');
    buffer.writeln('    partnerSpacing: ${_partnerSpacing.toStringAsFixed(0)},');
    buffer.writeln('    showEdgeArrows: $_showEdgeArrows,');
    if (_edgeLabelPosition != ByEdgeLabelPosition.onLine) {
      buffer.writeln('    edgeLabelPosition: $_edgeLabelPosition,');
      buffer.writeln(
        '    edgeLabelLineGap: ${_edgeLabelLineGap.toStringAsFixed(1)},',
      );
    }
    buffer.writeln('  ),');
    buffer.writeln('  expandIconConfig: const ByExpandIconConfig(');
    buffer.writeln('    enabled: $_expandIconEnabled,');
    buffer.writeln('    enablePulse: $_enablePulse,');
    if (_expandPlacement != ByExpandPlacement.nodeCorner) {
      buffer.writeln('    placement: $_expandPlacement,');
    }
    buffer.writeln('  ),');
    if (_simulateAsyncLoading) {
      buffer.writeln('  onBeforeExpand: (node) async {');
      buffer.writeln('    await fetchChildrenFromApi(node.id);');
      buffer.writeln('    return true;');
      buffer.writeln('  },');
    }
    if (_enableNodeTooltip) {
      buffer.writeln('  nodeTooltipBuilder: (context, node) {');
      buffer.writeln('    return Text(node.data.title);');
      buffer.writeln('  },');
    }
    buffer.writeln('  nodeBuilder: (context, node) {');
    buffer.writeln('    return MyNodeCard(data: node.data);');
    buffer.writeln('  },');
    buffer.write(')');
    return buffer.toString();
  }

  void _showCodeDialog(BuildContext context) {
    showByCodeDialog(
      context,
      componentName: 'ByNodeGraph',
      code: _generateCodeSnippet(),
    );
  }

  void _showParamsDialog(BuildContext context) {
    showWidgetParametersDialog(
      context,
      howToTry:
          'Drag the canvas in any direction (infinite 2D pan & zoom), tap + / - to expand branches with radar pulse, and tap any node to toggle its custom tooltip.',
      parameters: const [
        WidgetParamInfo(
          name: 'rootNode',
          type: 'ByNode<T>',
          defaultValue: 'required',
          description: 'Root hierarchy node with children and expand state.',
        ),
        WidgetParamInfo(
          name: 'edges',
          type: 'List<ByEdge>',
          defaultValue: 'const []',
          description: 'Hierarchy Bezier and lateral dashed connections.',
        ),
        WidgetParamInfo(
          name: 'enableNodeTooltip',
          type: 'bool',
          defaultValue: 'false',
          description:
              'Toggles whether tapping a node displays a custom anchored tooltip.',
        ),
        WidgetParamInfo(
          name: 'nodeTooltipBuilder',
          type: 'ByNodeTooltipBuilder<T>?',
          defaultValue: 'null',
          description:
              'Custom layout builder for the node-tap tooltip when enabled.',
        ),
        WidgetParamInfo(
          name: 'showGrid',
          type: 'bool',
          defaultValue: 'true',
          description:
              'Displays the infinite viewport-synced square grid background.',
        ),
        WidgetParamInfo(
          name: 'expandIconConfig',
          type: 'ByExpandIconConfig',
          defaultValue: 'const ByExpandIconConfig()',
          description:
              'Configures top-right + / - button and one-shot radar pulse.',
        ),
      ],
    );
  }
}
