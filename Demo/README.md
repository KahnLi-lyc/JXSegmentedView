# UIKit 玻璃分段 Demo

打开 [JXSegmentedViewDemo.xcodeproj](JXSegmentedViewDemo.xcodeproj/project.pbxproj)，选择 JXSegmentedViewDemo scheme 和专用 iOS Simulator。工程通过相对路径依赖本库 Swift Package。项目文件由 XcodeGen 2.46.0 根据 [project.yml](project.yml) 生成。

三种按钮切换底槽、胶囊和组合。点按标签或 Select first 切换页面，直接横滑页面可观察胶囊宽度。Refresh title 更新首个标签，Toggle empty 切换空数据和正常状态。设置启动参数 `--rtl` 验证从右到左布局，设置 `--light` 或 `--dark` 验证外观。

UITest 覆盖以上入口，并在 RTL 的深浅色状态分别保留截图。iOS 26 SDK 与 iOS 26 系统上的运行验证系统玻璃，Xcode 16 和 iOS 18 的组合验证语义色回退。
