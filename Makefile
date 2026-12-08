.PHONY: fmt lint resolve update-deps

XCODE_RESOLVED := NovelAssistEditor.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved

lint:
	swiftlint

fmt:
	swiftformat .

# Package.resolved は AppFeature 側と xcodeproj 側の 2 本あり、ずれると
# 新旧世代の依存が混在して IssueReporting の target 名衝突になる。
# xcodebuild には update 相当が無いので、SwiftPM 側で解決して写すのが唯一の手順。
resolve:
	swift package resolve --package-path AppFeature
	cp AppFeature/Package.resolved $(XCODE_RESOLVED)

# 依存を意図的に上げるとき（Xcode 更新で壊れた場合など）。
update-deps:
	swift package update --package-path AppFeature
	cp AppFeature/Package.resolved $(XCODE_RESOLVED)
