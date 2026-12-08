# Android アプリのテンプレート

新しい Android アプリを、AI ( Claude Code ) と一緒に作り始めるための土台。
最小の動くアプリ ( Compose の画面1つとテスト1つ )・確認のスクリプト・AI 向けの指示書・書類の枠がそろっている。

> このファイルと `new-app.ps1` は、新しいプロジェクトにはコピーされない。

## 特徴
- Kotlin・Jetpack Compose + Material3 の最小のアプリが、そのままビルドとテストを通る
- `scripts\check.ps1` 1つで Android lint・ktlint・単体テスト ( Robolectric ) をまとめて流せる。Java 21 と Android SDK の場所は自動で探す
- `AGENTS.md`・`CLAUDE.md`・`.claude/agents/` に、AI の作業の進め方と4つの担当 ( 計画・レビュー・テスト・実装 ) を書いてある
- `docs/` に、要件定義から機能実装までの書類の枠と、書類ごとの記載ルール・ひな形がある

## 必要なもの
- Windows と PowerShell ( `new-app.ps1`・`scripts\check.ps1` を使う )
- Android Studio ( 付属の Java 21 と Android SDK を使う )。別の Java 21 を使うときは `JAVA_HOME` を設定する
- git

Linux・クラウドでは `bash scripts/check.sh` で確認できる ( `docs/guide/cloud-setup.md` )。新しいアプリを作る `new-app.ps1` は Windows で使う。

## 作り方
1. このリポジトリを clone する

   ```powershell
   git clone https://github.com/KoyaTofu/android-app-template.git
   ```

2. PowerShell で、テンプレートのフォルダに移って次を実行する ( 例：`MyApp` を `com.example.myapp` で作る )

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\new-app.ps1 -AppName MyApp -PackageName com.example.myapp
   ```

- テンプレートのフォルダと同じ階層に `MyApp` のフォルダができる。別の場所に作るときは `-Destination <パス>` を付ける
- 作る場所がすでにあるときは、何もせずに止まる

## 置き換える目印
| 目印 | 置き換える値 | 使っている場所 |
|---|---|---|
| `{{APP_NAME}}` | `-AppName` ( 例：`MyApp` ) | `settings.gradle.kts`・`strings.xml`・`themes.xml`・テーマの関数名・テスト・`AGENTS.md`・`.claude/agents/`・書類 |
| `{{PACKAGE_NAME}}` | `-PackageName` ( 例：`com.example.myapp` ) | `app/build.gradle.kts` ( `namespace`・`applicationId` )・`.kt` の `package`・`AGENTS.md` |
| `{{PACKAGE_PATH}}` ( フォルダー名 ) | パッケージのフォルダー ( 例：`com\example\myapp` ) | `app/src/main/java/`・`app/src/test/java/` |

- 画面に出るアプリ名 ( `strings.xml` の `app_name` ) は `-AppName` の値になる。日本語の名前にするときは、作った後に `strings.xml` とテスト ( `MainActivityTest.kt` ) を一緒に直す

## 作った後にすること
1. `scripts\check.ps1` が通ることを確かめる ( 初回は10分以上かかることがある )

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\check.ps1
   ```

2. `AGENTS.md` の「プロジェクト概要」の `TODO ( 要確認 )` を書く
3. `docs/app/requirements/spec.md` の `TODO ( 要確認 )` を書く ( 仕様を書くのは開発者 )
4. git のリポジトリを作り、最初のコミットをする ( `docs/work/tasks.md` の T001 )

   ```powershell
   git init -b main
   ```

   ```powershell
   git config user.email "<GitHub の noreply アドレス>"
   ```

   ```powershell
   git add -A
   ```

   ```powershell
   git update-index --chmod=+x gradlew scripts/check.sh scripts/setup-android-sdk.sh
   ```

   ```powershell
   git commit -m "T001: テンプレートからプロジェクトを作る"
   ```

5. `docs/work/progress.md` の T001 を「完了」にし、日付を入れる
6. クラウド ( Linux ) でも作業するなら、`docs/guide/cloud-setup.md` のとおりにネットワークの許可とセットアップスクリプトを設定する
7. 技術スタック ( `docs/work/adr/T001_tech-stack.md` ) がアプリに合わないときは、新しい ADR を書いて変える

## 中身
| 場所 | 中身 |
|---|---|
| `app/` | 最小の Compose アプリ ( `MainActivity`・テーマ ) と、Robolectric のテスト1つ |
| `gradle/`・`gradlew`・`gradlew.bat` | Gradle Wrapper と、ライブラリの版 ( `libs.versions.toml` ) |
| `scripts/` | 確認のスクリプト ( `check.ps1`・`check.sh` ) と、クラウドで SDK を入れるスクリプト |
| `.editorconfig`・`.gitattributes`・`.gitignore` | 文字コード・改行・ktlint・git の設定 |
| `AGENTS.md`・`CLAUDE.md`・`.claude/agents/` | AI 向けの指示書と、4つの担当 ( 計画・レビュー・テスト・実装 ) |
| `docs/` | 書類の枠と、書類ごとの記載ルール ( `docs/guide/write-rules/` )・ひな形 ( `docs/guide/templates/` )。構成は `docs/README.md` |

- 入れていないもの：`local.properties` ( Android Studio が作る )・`.idea/`・`.gradle/`・`build/`・`.kotlin/` ( どれも PC ごとに作られる )
- `gradle/gradle-daemon-jvm.properties` も入れていない ( Android Studio の同期で作られることがある )

## テンプレートを直すとき
- テンプレートの `scripts\check.ps1` は、目印のままではビルドできない。`new-app.ps1` で一時的な場所に作ってから確かめる
- `*.ps1` は UTF-8 の BOM 付き・CRLF にする ( Windows PowerShell 5.1 が日本語を読むため )
- テンプレート自身も git で管理している。直す前の状態はコミットに残るので、控えのフォルダーは作らない
- 書類の仕組み ( 記載ルール・ひな形・`AGENTS.md` の作業の進め方など ) を直すときは、次のとおりにする
  - 仮の番号 T000 で、計画 ( `docs/work/plans/T000_<名前>.md` ) と報告 ( `docs/work/reports/T000_<名前>.md` ) を書く。`docs/work/tasks.md`・`progress.md` には足さない
  - 終わったら、開発者の承認を得て T000 の計画と報告を消してから `new-app.ps1` を使う ( `new-app.ps1` は `docs/` をそのまま新しいアプリにコピーするため )
