import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';

enum BrowserPreviewMode { iphone, tablet, desktop }

/// Wraps the app in a realistic iPhone preview frame when running in a browser
/// (or when [forcePreview] is true for testing). Includes a subtle mode switcher
/// to inspect iPhone, Tablet, and Desktop layouts live.
class IphonePreviewFrame extends StatefulWidget {
  const IphonePreviewFrame({
    super.key,
    required this.child,
    this.forcePreview = false,
  });

  final Widget child;
  final bool forcePreview;

  @override
  State<IphonePreviewFrame> createState() => _IphonePreviewFrameState();
}

class _IphonePreviewFrameState extends State<IphonePreviewFrame> {
  BrowserPreviewMode _mode = BrowserPreviewMode.iphone;

  @override
  Widget build(BuildContext context) {
    final showFrame = widget.forcePreview || kIsWeb;
    if (!showFrame) {
      return widget.child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // On narrow browser windows, render full-bleed naturally.
        if (constraints.maxWidth < 500 && !widget.forcePreview) {
          return widget.child;
        }

        return Scaffold(
          backgroundColor: FundoraColors.lavenderTint,
          body: Column(
            children: [
              _PreviewToolbar(
                mode: _mode,
                onChanged: (mode) => setState(() => _mode = mode),
              ),
              Expanded(
                child: Center(
                  child: switch (_mode) {
                    BrowserPreviewMode.iphone => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        child: _RealisticIphoneShell(child: widget.child),
                      ),
                    BrowserPreviewMode.tablet => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        child: _TabletPreviewShell(child: widget.child),
                      ),
                    BrowserPreviewMode.desktop => widget.child,
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PreviewToolbar extends StatelessWidget {
  const _PreviewToolbar({
    required this.mode,
    required this.onChanged,
  });

  final BrowserPreviewMode mode;
  final ValueChanged<BrowserPreviewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: FundoraColors.royalPurple,
        border: Border(bottom: BorderSide(color: Color(0xFF4A3670))),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, color: FundoraColors.coral, size: 18),
              SizedBox(width: 8),
              Text(
                'Fundora Browser Preview',
                style: TextStyle(
                  color: FundoraColors.warmIvory,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          SegmentedButton<BrowserPreviewMode>(
            segments: const [
              ButtonSegment(
                value: BrowserPreviewMode.iphone,
                icon: Icon(Icons.phone_iphone, size: 16),
                label: Text('iPhone'),
              ),
              ButtonSegment(
                value: BrowserPreviewMode.tablet,
                icon: Icon(Icons.tablet_mac, size: 16),
                label: Text('Tablet'),
              ),
              ButtonSegment(
                value: BrowserPreviewMode.desktop,
                icon: Icon(Icons.desktop_windows, size: 16),
                label: Text('Desktop'),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (selection) => onChanged(selection.first),
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return FundoraColors.royalPurple;
                }
                return FundoraColors.warmIvory;
              }),
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return FundoraColors.lavender;
                }
                return Colors.transparent;
              }),
              side: const WidgetStatePropertyAll(
                BorderSide(color: FundoraColors.lavender),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RealisticIphoneShell extends StatelessWidget {
  const _RealisticIphoneShell({required this.child});

  final Widget child;

  static const double _screenWidth = 390;
  static const double _screenHeight = 844;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Side volume buttons (left)
        Positioned(left: -3, top: 148, child: _SideButton(height: 30)),
        Positioned(left: -3, top: 196, child: _SideButton(height: 54)),
        Positioned(left: -3, top: 262, child: _SideButton(height: 54)),
        // Side power button (right)
        Positioned(right: -3, top: 210, child: _SideButton(height: 76)),

        // Outer titanium bezel
        Container(
          width: _screenWidth + 24,
          height: _screenHeight + 24,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1625),
            borderRadius: BorderRadius.circular(56),
            border: Border.all(color: const Color(0xFF534866), width: 2.5),
            boxShadow: [
              BoxShadow(
                color: FundoraColors.royalPurple.withValues(alpha: 0.28),
                blurRadius: 42,
                offset: const Offset(0, 22),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(44),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: const Size(_screenWidth, _screenHeight),
                padding: const EdgeInsets.only(top: 44, bottom: 24),
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: child),
                  // Top iOS status bar + Dynamic Island
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      color: FundoraColors.royalPurple,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '9:41',
                            style: TextStyle(
                              color: FundoraColors.warmIvory,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          // Dynamic Island
                          Container(
                            width: 108,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 10),
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Color(0xFF1E293B),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.signal_cellular_alt, color: FundoraColors.warmIvory, size: 14),
                              SizedBox(width: 4),
                              Icon(Icons.wifi, color: FundoraColors.warmIvory, size: 14),
                              SizedBox(width: 4),
                              Icon(Icons.battery_full, color: FundoraColors.warmIvory, size: 15),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Bottom home indicator
                  Positioned(
                    bottom: 6,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 126,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: FundoraColors.royalPurple.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TabletPreviewShell extends StatelessWidget {
  const _TabletPreviewShell({required this.child});

  final Widget child;

  static const double _width = 820;
  static const double _height = 680;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width + 24,
      height: _height + 24,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1625),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFF534866), width: 2),
        boxShadow: [
          BoxShadow(
            color: FundoraColors.royalPurple.withValues(alpha: 0.22),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: const Size(_width, _height),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3.5,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF534866),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
