2026-11-15 | skills/CLAUDE.md のトークン軽量化 | 常時ロード -19% / safe-rollback 発動時 -40%。Step 4 は references/branches.md に分離 | 2026-11-15-skills-token-slim.md
2026-12-08 | プロンプト→完了の待ち時間短縮（手順ルール整理） | 規模 S/M/L を導入し S はゲート省略。security-guidance 無効化。常時ロード 113→107 行 | 2026-12-08-workflow-latency.md
2026-12-08 | TCA を Xcode 27 / Swift 6.4 対応版へ | PointFree 製は新旧 2 世代。一式 update が必要。xcodebuild は AppFeature/Package.resolved を xcshareddata/swiftpm へ cp してピン固定 | 2026-12-08-tca-xcode27.md
2026-12-08 | Package.resolved を git 追跡に切り替え | 2 本（AppFeature / xcodeproj）を追跡。*.xcworkspace は残し各階層を順に開ける方式。同期は make resolve、依存更新は make update-deps
2026-12-08 | Claude Code 権限 allow の拡張 | allow 16→68 件。push / gh / python3 / sed / echo / rg は除外、Edit はソースと文書のみ。秘密情報の読み取りはフックが実際に止めることを確認 | 2026-12-08-workflow-latency.md
2026-12-08 | CI の SwiftFormat を 0.60.1 に固定 | ランナーのプリインストール版は予告なく変わる。リリース資産を env の SWIFTFORMAT_VERSION でタグ固定。--swiftversion 6.1 は 51/76 再整形になるため .swift-version は入れない
2026-12-08 | code-simple に main を取り込み（コンフリクト解消） | 衝突は AppFeature/Package.swift の dependencies 1 箇所のみ。TCA 1.26.2 の固定コメントと VerticalTextKit のパス依存を両立。VerticalTextKit は外部依存ゼロなので Package.resolved は不変
2026-12-08 | 大きいファイルの分割と重複排除 | @Reducer は「同一宣言内の」State / Action にしかマクロを足さないため、別ファイルへ出すときは @ObservableState / @CasePathable を手書きする。WorkListFeature 407→237 行、VerticalTextInput 253→129 行、PersistanceTests 314→3 ファイル。削除は使わず git mv
