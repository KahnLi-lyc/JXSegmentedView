import XCTest
import UIKit
@testable import JXSegmentedView

@MainActor
final class GlassTests: XCTestCase {
    func testCapsuleUsesBackgroundGeometryForSelectionAndInteractiveDrag() {
        let capsule = JXSegmentedIndicatorGlassView()
        capsule.isIndicatorWidthSameAsItemContent = true
        capsule.indicatorWidthIncrement = 12
        capsule.indicatorHeight = 32
        capsule.verticalOffset = 2
        let first = CGRect(x: 10, y: 0, width: 66, height: 44)
        let second = CGRect(x: 100, y: 0, width: 130, height: 44)

        capsule.refreshIndicatorState(model: selection(first, contentWidth: 40))
        XCTAssertEqual(capsule.frame, CGRect(x: 17, y: 8, width: 52, height: 32))
        XCTAssertFalse(capsule.isUserInteractionEnabled)
        XCTAssertFalse(capsule.isAccessibilityElement)
        XCTAssertEqual(capsule.accessibilityIdentifier, "JXSegmentedView.glassIndicator")

        capsule.contentScrollViewDidScroll(model: .init(
            currentSelectedIndex: 0, leftIndex: 0, leftItemFrame: first, leftItemContentWidth: 40,
            rightIndex: 1, rightItemFrame: second, rightItemContentWidth: 100, percent: 0.25
        ))
        XCTAssertEqual(capsule.frame, CGRect(x: 40, y: 8, width: 67, height: 32))

        for type in [JXSegmentedViewItemSelectedType.click, .code, .scroll] {
            capsule.refreshIndicatorState(model: selection(first, contentWidth: 40))
            capsule.selectItem(model: selection(second, contentWidth: 100, type: type))
            XCTAssertEqual(capsule.frame, CGRect(x: 109, y: 8, width: 112, height: 32))
        }
    }

    func testTrackIsOptInAndStaysInViewportWhenCollectionScrolls() throws {
        let (view, source, capsule) = makeBar()
        XCTAssertNil(view.glassTrackInsets)
        XCTAssertNil(track(in: view))
        view.glassTrackInsets = .zero
        view.layoutIfNeeded()
        let track = try XCTUnwrap(track(in: view))
        XCTAssertEqual(track.frame, CGRect(x: 0, y: 0, width: 220, height: 44))
        XCTAssertFalse(track.isUserInteractionEnabled)
        XCTAssertFalse(track.isAccessibilityElement)
        XCTAssertLessThan(try XCTUnwrap(view.subviews.firstIndex(of: track)),
                          try XCTUnwrap(view.subviews.firstIndex(of: view.collectionView)))
        view.collectionView.layoutIfNeeded()
        let firstCell = try XCTUnwrap(view.collectionView.cellForItem(at: IndexPath(item: 0, section: 0)))
        XCTAssertLessThan(try XCTUnwrap(view.collectionView.subviews.firstIndex(of: capsule)),
                          try XCTUnwrap(view.collectionView.subviews.firstIndex(of: firstCell)))
        let pillBeforeScroll = view.convert(capsule.bounds, from: capsule)

        view.collectionView.contentOffset.x = 50
        view.collectionView.layoutIfNeeded()
        XCTAssertEqual(track.frame, CGRect(x: 0, y: 0, width: 220, height: 44))
        XCTAssertEqual(view.convert(capsule.bounds, from: capsule).minX, pillBeforeScroll.minX - 50, accuracy: 0.01)

        view.glassTrackInsets = UIEdgeInsets(top: 3, left: 9, bottom: 5, right: 11)
        view.bounds.size = CGSize(width: 200, height: 52)
        view.layoutIfNeeded()
        XCTAssertEqual(track.frame, CGRect(x: 9, y: 3, width: 180, height: 44))
        XCTAssertEqual(capsule.frame.midY, 26, accuracy: 0.01)
        view.glassTrackInsets = nil
        view.layoutIfNeeded()
        XCTAssertNil(track.superview)
        XCTAssertFalse(capsule.isHidden)
        withExtendedLifetime(source) {}
    }

    func testEmptyReloadHidesBothSurfacesAndRestoringDataShowsThem() throws {
        let (view, source, capsule) = makeBar()
        view.glassTrackInsets = .zero
        view.layoutIfNeeded()
        let track = try XCTUnwrap(track(in: view))
        XCTAssertFalse(capsule.isHidden)
        XCTAssertFalse(track.isHidden)

        source.titles = []
        view.reloadData()
        view.layoutIfNeeded()
        XCTAssertTrue(capsule.isHidden)
        XCTAssertTrue(track.isHidden)

        source.titles = ["Restored"]
        view.reloadData()
        view.layoutIfNeeded()
        XCTAssertFalse(capsule.isHidden)
        XCTAssertFalse(track.isHidden)

        view.dataSource = nil
        view.reloadData()
        view.layoutIfNeeded()
        XCTAssertTrue(capsule.isHidden)
        XCTAssertTrue(track.isHidden)
    }

    func testSurfacesUseSystemGlassOrSemanticFallback() throws {
        let (view, source, capsule) = makeBar()
        view.glassTrackInsets = .zero
        view.layoutIfNeeded()
        let track = try XCTUnwrap(track(in: view))
        let pillEffect = capsule.subviews.compactMap { $0 as? UIVisualEffectView }.first
        let trackEffect = track.subviews.compactMap { $0 as? UIVisualEffectView }.first
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            XCTAssertTrue(pillEffect?.effect is UIGlassEffect)
            XCTAssertTrue(trackEffect?.effect is UIGlassEffect)
        } else {
            assertFallback(capsule: capsule, track: track)
        }
        #else
        assertFallback(capsule: capsule, track: track)
        #endif
        withExtendedLifetime(source) {}
    }

    func testCellIdentifierAndSelectedTraitFollowReusedModelAndKeepHostIdentifier() {
        let cell = JXSegmentedTitleCell()
        let first = JXSegmentedTitleItemModel()
        first.index = 1
        first.isSelected = true
        cell.reloadData(itemModel: first, selectedType: .code)
        XCTAssertEqual(cell.accessibilityIdentifier, "JXSegmentedView.item.1")
        XCTAssertTrue(cell.accessibilityTraits.contains(.selected))

        cell.prepareForReuse()
        let next = JXSegmentedTitleItemModel()
        next.index = 4
        cell.reloadData(itemModel: next, selectedType: .unknown)
        XCTAssertEqual(cell.accessibilityIdentifier, "JXSegmentedView.item.4")
        XCTAssertFalse(cell.accessibilityTraits.contains(.selected))

        cell.accessibilityIdentifier = "host.title"
        cell.prepareForReuse()
        cell.reloadData(itemModel: first, selectedType: .unknown)
        XCTAssertEqual(cell.accessibilityIdentifier, "host.title")
    }

    private func selection(_ frame: CGRect, contentWidth: CGFloat, type: JXSegmentedViewItemSelectedType = .unknown) -> JXSegmentedIndicatorSelectedParams {
        .init(currentSelectedIndex: 0, currentSelectedItemFrame: frame, selectedType: type,
              currentItemContentWidth: contentWidth, collectionViewContentSize: nil)
    }

    private func makeBar() -> (JXSegmentedView, JXSegmentedTitleDataSource, JXSegmentedIndicatorGlassView) {
        let view = JXSegmentedView(frame: CGRect(x: 0, y: 0, width: 220, height: 44))
        let source = JXSegmentedTitleDataSource()
        source.titles = ["First", "A considerably longer second", "Third"]
        let capsule = JXSegmentedIndicatorGlassView()
        view.indicators = [capsule]
        view.dataSource = source
        view.layoutIfNeeded()
        return (view, source, capsule)
    }

    private func track(in view: JXSegmentedView) -> UIView? {
        view.subviews.first { $0.accessibilityIdentifier == "JXSegmentedView.glassTrack" }
    }

    private func assertFallback(capsule: JXSegmentedIndicatorGlassView, track: UIView) {
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)
        XCTAssertEqual(capsule.backgroundColor?.resolvedColor(with: light), UIColor.secondarySystemFill.resolvedColor(with: light))
        XCTAssertEqual(track.backgroundColor?.resolvedColor(with: dark), UIColor.tertiarySystemFill.resolvedColor(with: dark))
        XCTAssertNotEqual(capsule.backgroundColor?.resolvedColor(with: light), capsule.backgroundColor?.resolvedColor(with: dark))
    }
}
