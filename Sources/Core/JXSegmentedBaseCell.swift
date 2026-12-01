//
//  JXSegmentedBaseCell.swift
//  JXSegmentedView
//
//  Created by jiaxin on 2018/12/26.
//  Copyright © 2018 jiaxin. All rights reserved.
//

import UIKit

public typealias JXSegmentedCellSelectedAnimationClosure = @MainActor @Sendable (CGFloat)->()

@MainActor
open class JXSegmentedBaseCell: UICollectionViewCell, JXSegmentedViewRTLCompatible {
    open var itemModel: JXSegmentedBaseItemModel?
    open var animator: JXSegmentedAnimator?
    private var generatedAccessibilityIdentifier: String?
    private var selectedAnimationClosureArray = [JXSegmentedCellSelectedAnimationClosure]()

    /// 结束旧标签的选中动画，等待新模型配置复用视图。
    open override func prepareForReuse() {
        super.prepareForReuse()

        animator?.stop()
        animator = nil
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)

        commonInit()
    }

    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)

        commonInit()
    }

    open func commonInit() {
        if segmentedViewShouldRTLLayout() {
            segmentedView(horizontalFlipForView: self)
            segmentedView(horizontalFlipForView: contentView)
        }
    }

    open func canStartSelectedAnimation(itemModel: JXSegmentedBaseItemModel, selectedType: JXSegmentedViewItemSelectedType) -> Bool {
        var isSelectedAnimatable = false
        if itemModel.isSelectedAnimable {
            if selectedType == .scroll {
                //滚动选中且没有开启左右过渡，允许动画
                if !itemModel.isItemTransitionEnabled {
                    isSelectedAnimatable = true
                }
            }else if selectedType == .click || selectedType == .code {
                //点击和代码选中，允许动画
                isSelectedAnimatable = true
            }
        }
        return isSelectedAnimatable
    }

    open func appendSelectedAnimationClosure(closure: @escaping JXSegmentedCellSelectedAnimationClosure) {
        selectedAnimationClosureArray.append(closure)
    }

    open func startSelectedAnimationIfNeeded(itemModel: JXSegmentedBaseItemModel, selectedType: JXSegmentedViewItemSelectedType) {
        if itemModel.isSelectedAnimable && canStartSelectedAnimation(itemModel: itemModel, selectedType: selectedType) {
            //需要更新isTransitionAnimating，用于处理在过滤时，禁止响应点击，避免界面异常。
            guard let animator else { return }
            itemModel.trackTransition(with: animator)
            animator.progressClosure = { [weak self, weak animator] percent in
                guard let self, let animator, self.animator === animator else { return }
                for closure in self.selectedAnimationClosureArray {
                    guard self.animator === animator else { break }
                    closure(percent)
                }
            }
            animator.completedClosure = { [weak self, weak animator] in
                guard let animator else { return }
                itemModel.finishTransition(with: animator)
                if let self, self.animator === animator {
                    self.selectedAnimationClosureArray.removeAll()
                }
            }
            animator.start()
        }
    }

    /// 配置当前索引和选中状态，并保留宿主设置的辅助功能标识。
    open func reloadData(itemModel: JXSegmentedBaseItemModel, selectedType: JXSegmentedViewItemSelectedType) {
        animator?.stop()
        animator = nil
        selectedAnimationClosureArray.removeAll()
        self.itemModel = itemModel
        if accessibilityIdentifier == nil || accessibilityIdentifier == generatedAccessibilityIdentifier {
            let identifier = "JXSegmentedView.item.\(itemModel.index)"
            generatedAccessibilityIdentifier = identifier
            accessibilityIdentifier = identifier
        }
        if itemModel.isSelected {
            accessibilityTraits.insert(.selected)
        } else {
            accessibilityTraits.remove(.selected)
        }

        if itemModel.isSelectedAnimable {
            if canStartSelectedAnimation(itemModel: itemModel, selectedType: selectedType) {
                animator = JXSegmentedAnimator()
                animator?.duration = itemModel.selectedAnimationDuration
            }else {
                animator?.stop()
                animator = nil
            }
        }
    }
    
    open override var isSelected: Bool {
        didSet {
            setSelectedStyle(isSelected: isSelected)
        }
    }
    
    open override var isHighlighted: Bool {
        didSet {
            setSelectedStyle(isSelected: isHighlighted)
        }
    }
    
    func setSelectedStyle(isSelected: Bool) {
        
    }
}
