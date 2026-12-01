import UIKit
import JXSegmentedView

@MainActor
final class GlassViewController: UIViewController, JXSegmentedViewDelegate, JXSegmentedListContainerViewDataSource {
    private let segmented = JXSegmentedView()
    private let titleSource = JXSegmentedTitleDataSource()
    private let capsule = JXSegmentedIndicatorGlassView()
    private let stateLabel = UILabel()
    private lazy var pager = JXSegmentedListContainerView(dataSource: self)
    private let titles = ["Today", "Recommendations", "Favorites"]
    private var clickCount = 0
    private var scrollCount = 0
    private var isEmpty = false
    private var sawInterpolation = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Segmented Glass"
        view.backgroundColor = .systemBackground
        titleSource.titles = titles
        titleSource.titleNormalColor = .label
        titleSource.titleSelectedColor = .label
        titleSource.titleNormalFont = .systemFont(ofSize: 15, weight: .medium)
        titleSource.titleSelectedFont = .systemFont(ofSize: 15, weight: .semibold)
        titleSource.itemSpacing = 16
        capsule.indicatorHeight = 36
        capsule.indicatorWidthIncrement = 14
        capsule.isIndicatorWidthSameAsItemContent = true
        segmented.dataSource = titleSource
        segmented.delegate = self
        segmented.listContainer = pager
        segmented.isContentScrollViewClickTransitionAnimationEnabled = !UIAccessibility.isReduceMotionEnabled

        let modes = row([
            button("Track only", id: "trackOnly") { $0.setMode(track: true, capsule: false) },
            button("Capsule only", id: "capsuleOnly") { $0.setMode(track: false, capsule: true) },
            button("Both", id: "both") { $0.setMode(track: true, capsule: true) }
        ])
        let controls = row([
            button("Select first", id: "selectFirst") { $0.segmented.selectItemAt(index: 0) },
            button("Refresh title", id: "refresh") { $0.refreshTitle() },
            button("Toggle empty", id: "empty") { $0.toggleEmpty() }
        ])
        stateLabel.accessibilityIdentifier = "glass.state"
        stateLabel.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        stateLabel.textColor = .secondaryLabel
        stateLabel.numberOfLines = 0
        let stack = UIStackView(arrangedSubviews: [modes, segmented, pager, controls, stateLabel])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),
            segmented.heightAnchor.constraint(equalToConstant: 52)
        ])
        setMode(track: true, capsule: true)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateState()
    }

    private func row(_ views: [UIView]) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: views)
        stack.distribution = .fillEqually
        return stack
    }

    private func button(_ title: String, id: String, action: @escaping @MainActor (GlassViewController) -> Void) -> UIButton {
        let button = UIButton(configuration: .plain(), primaryAction: UIAction(title: title) { [weak self] _ in
            guard let self else { return }
            action(self)
        })
        button.accessibilityIdentifier = "glass.\(id)"
        return button
    }

    private func setMode(track: Bool, capsule showCapsule: Bool) {
        segmented.glassTrackInsets = track ? .zero : nil
        segmented.indicators = showCapsule ? [capsule] : []
        segmented.reloadDataWithoutListContainer()
        segmented.layoutIfNeeded()
        updateState()
    }

    private func refreshTitle() {
        guard !isEmpty else { return }
        titleSource.titles[0] = titleSource.titles[0] == "Today" ? "Recent" : "Today"
        segmented.reloadItem(at: 0)
    }

    private func toggleEmpty() {
        isEmpty.toggle()
        titleSource.titles = isEmpty ? [] : titles
        segmented.reloadData()
        segmented.layoutIfNeeded()
        updateState()
    }

    private func updateState() {
        let track = segmented.subviews.first { $0.accessibilityIdentifier == "JXSegmentedView.glassTrack" }
        let capsuleView: UIView? = capsule.superview == nil ? nil : capsule
        let direction = segmented.segmentedViewShouldRTLLayout() ? "rtl" : "ltr"
        let appearance = traitCollection.userInterfaceStyle == .dark ? "dark" : "light"
        let message = "selected=\(segmented.selectedIndex) click=\(clickCount) scroll=\(scrollCount)\n"
            + "track=\(material(in: track)) capsule=\(material(in: capsuleView))\n"
            + "direction=\(direction) appearance=\(appearance) interpolated=\(sawInterpolation ? "yes" : "no")"
        if stateLabel.text != message { stateLabel.text = message }
    }

    private func material(in view: UIView?) -> String {
        guard let view, !view.isHidden else { return "hidden" }
        #if compiler(>=6.2)
        if #available(iOS 26.0, *),
           view.subviews.contains(where: { ($0 as? UIVisualEffectView)?.effect is UIGlassEffect }) {
            return "glass"
        }
        #endif
        return "fallback"
    }

    func segmentedView(_ segmentedView: JXSegmentedView, didSelectedItemAt index: Int) {
        updateState()
    }

    func segmentedView(_ segmentedView: JXSegmentedView, didClickSelectedItemAt index: Int) {
        clickCount += 1
    }

    func segmentedView(_ segmentedView: JXSegmentedView, didScrollSelectedItemAt index: Int) {
        scrollCount += 1
    }

    func segmentedView(_ segmentedView: JXSegmentedView, scrollingFrom leftIndex: Int, to rightIndex: Int, percent: CGFloat) {
        guard !sawInterpolation, capsule.superview != nil, percent > 0.05, percent < 0.95 else { return }
        let left = titleSource.segmentedView(segmentedView, widthForItemContentAt: leftIndex) + capsule.indicatorWidthIncrement
        let right = titleSource.segmentedView(segmentedView, widthForItemContentAt: rightIndex) + capsule.indicatorWidthIncrement
        sawInterpolation = capsule.frame.width > min(left, right) && capsule.frame.width < max(left, right)
        if sawInterpolation { updateState() }
    }

    func numberOfLists(in listContainerView: JXSegmentedListContainerView) -> Int {
        titleSource.titles.count
    }

    func listContainerView(_ listContainerView: JXSegmentedListContainerView, initListAt index: Int) -> JXSegmentedListContainerViewListDelegate {
        GlassPage(title: titles[index], index: index)
    }
}

@MainActor
private final class GlassPage: NSObject, JXSegmentedListContainerViewListDelegate {
    private let label = UILabel()

    init(title: String, index: Int) {
        super.init()
        label.text = title
        label.accessibilityIdentifier = "glass.page.\(index)"
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .title2)
        label.textColor = .label
        label.backgroundColor = .secondarySystemBackground
    }

    func listView() -> UIView { label }
}
