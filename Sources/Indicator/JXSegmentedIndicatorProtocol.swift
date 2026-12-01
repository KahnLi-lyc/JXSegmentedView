//
//  JXSegmentedIndicatorProtocol.swift
//  JXSegmentedView
//
//  Created by jiaxin on 2018/12/26.
//  Copyright © 2018 jiaxin. All rights reserved.
//

import Foundation
import UIKit

@MainActor
public protocol JXSegmentedIndicatorProtocol: UIView {
    /// 是否需要将当前的indicator的frame转换到cell。辅助JXSegmentedTitleDataSourced的isTitleMaskEnabled属性使用。
    /// 如果添加了多个indicator，仅能有一个indicator的isIndicatorConvertToItemFrameEnabled为true。
    /// 如果有多个indicator的isIndicatorConvertToItemFrameEnabled为true，则以最后一个isIndicatorConvertToItemFrameEnabled为true的indicator为准。
    var isIndicatorConvertToItemFrameEnabled: Bool { get }
    
    /// 布局或重载时，根据选中项和内容范围刷新指示器。
    func refreshIndicatorState(model: JXSegmentedIndicatorSelectedParams)

    /// 分页手势过渡时，根据两端标签几何与进度更新指示器。
    func contentScrollViewDidScroll(model: JXSegmentedIndicatorTransitionParams)

    /// 点按、代码选择或分页完成时，将指示器定位到目标标签。
    func selectItem(model: JXSegmentedIndicatorSelectedParams)
}
