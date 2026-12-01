import UIKit

/// 随选中标签移动的玻璃胶囊。将实例加入分段栏的 ``JXSegmentedView/indicators``。
///
/// 尺寸、位置和互动拖动继承 ``JXSegmentedIndicatorBackgroundView``。
/// iOS 26 使用 UIKit 的 regular Liquid Glass。较早系统使用 ``indicatorColor``，
/// 默认值为会随系统深浅色切换的 `secondarySystemFill`。
/// 胶囊位于标签下方，点击和辅助功能焦点仍由标签处理。
open class JXSegmentedIndicatorGlassView: JXSegmentedIndicatorBackgroundView {
    private var glassEffectView: UIVisualEffectView?

    open override func commonInit() {
        super.commonInit()
        if #available(iOS 13.0, *) {
            indicatorColor = .secondarySystemFill
        }
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        accessibilityIdentifier = accessibilityIdentifier ?? "JXSegmentedView.glassIndicator"
        glassEffectView = installSegmentedGlassEffect(in: self, isTrack: false)
    }

    override func updateAppearance(cornerRadius: CGFloat) {
        if let glassEffectView {
            setSegmentedGlassCornerRadius(cornerRadius, on: glassEffectView)
        } else {
            super.updateAppearance(cornerRadius: cornerRadius)
        }
    }

    override var allowsSelectionAnimation: Bool { !UIAccessibility.isReduceMotionEnabled }
}

/// 独立于滚动内容的底槽。底槽和胶囊采用各自的材质和圆角。
final class JXSegmentedGlassTrackView: UIView {
    private var glassEffectView: UIVisualEffectView?

    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        accessibilityIdentifier = "JXSegmentedView.glassTrack"
        glassEffectView = installSegmentedGlassEffect(in: self, isTrack: true)
        if glassEffectView == nil {
            if #available(iOS 13.0, *) {
                backgroundColor = .tertiarySystemFill
            } else {
                backgroundColor = UIColor.lightGray.withAlphaComponent(0.25)
            }
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let radius = min(bounds.width, bounds.height) / 2
        if let glassEffectView {
            setSegmentedGlassCornerRadius(radius, on: glassEffectView)
        } else {
            layer.cornerRadius = radius
        }
    }
}

@MainActor
private func installSegmentedGlassEffect(in view: UIView, isTrack: Bool) -> UIVisualEffectView? {
    #if compiler(>=6.2)
    if #available(iOS 26.0, *) {
        let effectView = UIVisualEffectView(effect: UIGlassEffect(style: isTrack ? .clear : .regular))
        effectView.frame = view.bounds
        effectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        effectView.isUserInteractionEnabled = false
        effectView.isAccessibilityElement = false
        view.addSubview(effectView)
        return effectView
    }
    #endif
    return nil
}

@MainActor
private func setSegmentedGlassCornerRadius(_ radius: CGFloat, on view: UIVisualEffectView) {
    #if compiler(>=6.2)
    if #available(iOS 26.0, *) {
        view.cornerConfiguration = .uniformCorners(radius: .fixed(max(0, radius)))
    }
    #endif
}
