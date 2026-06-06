# Shepherd (羊飼い) - 仕様書

## 1. 概要
本システム「Shepherd (羊飼い)」は、教会の出席管理やメンバー情報をシンプルかつ強力に管理するためのアプリケーションです。牧者が羊の群れを見守るように、教会員一人ひとりの歩みに寄り添うためのツールを目指しています。
現行のデスクトップアプリ版（Windows向け・Drift SQLite）を起点とし、将来的なWebアプリ化（Flutter Web）およびクラウド・リアルタイム同期（Supabase / PowerSync）を見据えた設計がなされています。

---

## 2. システム構成・技術スタック
- **Framework**: Flutter (Windowsデスクトップ、将来的なWeb化を考慮)
- **Database**: Drift (SQLite) を使用したローカルファースト設計
- **State Management**: Riverpod
- **Backend (クラウド基盤)**: Supabase (Authによる認証 / 将来的なデータベース同期)
- **Sync Engine**: PowerSync (ローカルSQLiteとSupabase間の双方向リアルタイム同期・試験実装済み)
- **Backup**: Google Drive API を用いた手動/自動のデータベースバックアップ
- **Auto Update**: GitHub GistおよびGoogle Driveを中継したインストーラー/APKダウンロードによる自動アップデート

---

## 3. データベース物理・論理スキーマ (Drift / SQLite)
データベース定義は `lib/database/tables.dart` に基づいており、オフライン動作およびクラウド同期用のカラム（`isDeleted`, `updatedAt`等）を標準で備えています。

### 3-1. Members (メンバー教会員テーブル)
教会員および来会者の基本情報を管理します。
| カラム名 | 物理型 | Drift/論理型 | 制約・デフォルト値 | 説明 |
| :--- | :--- | :--- | :--- | :--- |
| `id` | INTEGER | Int | 主キー、自動インクリメント | メンバー一意識別ID |
| `name` | TEXT | String | 必須、長さ1〜100 | 氏名 |
| `furigana` | TEXT | String | 任意 | ふりがな |
| `photoUrl` | TEXT | String | 任意 | 顔写真のストレージパス/URL |
| `phoneNumber` | TEXT | String | 任意 | 電話番号 |
| `email` | TEXT | String | 任意 | メールアドレス |
| `address` | TEXT | String | 任意 | 住所 |
| `joinDate` | DATETIME | DateTime | 必須 | データベース登録日 |
| `birthDate` | DATETIME | DateTime | 任意 | 生年月日 |
| `isBirthYearUnknown` | BOOLEAN | bool | デフォルト: `false` | 生まれ年が不明な場合のフラグ |
| `isBirthDayUnknown` | BOOLEAN | bool | デフォルト: `false` | 誕生日月日のみ不明な場合のフラグ |
| `baptismDate` | DATETIME | DateTime | 任意 | 受洗日 |
| `isBaptismYearUnknown`| BOOLEAN | bool | デフォルト: `false` | 受洗年が不明な場合のフラグ |
| `isBaptismDayUnknown` | BOOLEAN | bool | デフォルト: `false` | 受洗月日のみ不明な場合のフラグ |
| `category` | INTEGER | MemberCategory | 任意 (Enum index) | メンバー種別（会員、求道者など） |
| `ministryGroup` | INTEGER | MinistryGroup | 任意 (Enum index) | 所属グループ（大人、子供など） |
| `notes` | TEXT | String | 任意 | 備考・家族メモ |
| `favoriteHymn` | TEXT | String | 任意 | 好きな讃美歌 |
| `deathDate` | DATETIME | DateTime | 任意 | 召天日（死亡日） |
| `isInSeparateList` | BOOLEAN | bool | デフォルト: `false` | 別帳簿（常時来ないメンバー）フラグ |
| `gender` | INTEGER | Gender | 任意 (Enum index) | 性別 |
| `joinedAt` | DATETIME | DateTime | 任意 | 入会日・転入日 |
| `isActive` | BOOLEAN | bool | デフォルト: `true` | アクティブ状態 |
| `isDeleted` | BOOLEAN | bool | デフォルト: `false` | 論理削除フラグ（クラウド同期用） |
| `createdAt` | DATETIME | DateTime | 必須 | レコード作成日時 |
| `updatedAt` | DATETIME | DateTime | 必須 | レコード最終更新日時 |

### 3-2. MeetingTypes (集会種別テーブル)
礼拝や祈祷会などの集会枠を定義します。
| カラム名 | 物理型 | 論理型 | 制約・デフォルト値 | 説明 |
| :--- | :--- | :--- | :--- | :--- |
| `id` | INTEGER | Int | 主キー、自動インクリメント | 集会種別一意識別ID |
| `name` | TEXT | String | 必須、長さ1〜100 | 集会名 |
| `description` | TEXT | String | 任意 | 集会の説明 |
| `color` | TEXT | String | 任意 (HEX形式) | UI表示用カラーコード（例: `#FFFFFF`） |
| `dayOfWeek` | INTEGER | Int | 任意 (1:月〜7:日, null:不定) | 定期開催される曜日 |
| `displayOrder` | INTEGER | Int | デフォルト: `0` | UIでの表示順序順 |
| `isActive` | BOOLEAN | bool | デフォルト: `true` | アクティブ状態 |
| `isDeleted` | BOOLEAN | bool | デフォルト: `false` | 論理削除フラグ |
| `createdAt` | DATETIME | DateTime | 必須 | 作成日時 |
| `updatedAt` | DATETIME | DateTime | 必須 | 更新日時 |

### 3-3. AttendanceRecords (出席記録テーブル)
開催された各集会の親レコードです。
| カラム名 | 物理型 | 論理型 | 制約・デフォルト値 | 説明 |
| :--- | :--- | :--- | :--- | :--- |
| `id` | INTEGER | Int | 主キー、自動インクリメント | 出席記録一意識別ID |
| `date` | DATETIME | DateTime | 必須 | 集会開催日（日付け部分のみ保持） |
| `meetingTypeId` | INTEGER | Int | `MeetingTypes(id)` 参照 | 対象の集会種別ID |
| `notes` | TEXT | String | 任意 | 備考（古い実装の移行用） |
| `memo` | TEXT | String | 任意 | 集会メモ（当日の様子、講師、天候等） |
| `specialEventName` | TEXT | String | 任意 | 特別集会名（特別集会時のみ格納、通常はnull） |
| `offeringAmount` | INTEGER | Int | 任意 | 献金額 |
| `totalCount` | INTEGER | Int | デフォルト: `0` | 合計出席人数（計算値または直接値） |
| `isSummaryOnly` | BOOLEAN | bool | デフォルト: `false` | 簡易入力モード（名簿登録せず人数のみ入力） |
| `manualAdultCount` | INTEGER | Int | 任意 | 簡易入力時の手動入力大人人数 |
| `manualChildCount` | INTEGER | Int | 任意 | 簡易入力時の手動入力子供人数 |
| `cloudDocId` | TEXT | String | 任意 | クラウド同期用ID |
| `lastSyncedAt` | DATETIME | DateTime | 任意 | 最終同期日時 |
| `needsSync` | BOOLEAN | bool | デフォルト: `false` | 同期必要フラグ |
| `isDeleted` | BOOLEAN | bool | デフォルト: `false` | 論理削除フラグ |
| `createdAt` | DATETIME | DateTime | 必須 | 作成日時 |
| `updatedAt` | DATETIME | DateTime | 必須 | 更新日時 |
| `updatedBy` | TEXT | String | 任意 | 更新デバイス/ユーザーID |

### 3-4. AttendanceMembers (出席メンバー中間テーブル)
どのメンバーがどの集会にどう出席したかの明細レコードです（多対多の関係）。
- **複合主キー**: `(attendanceId, memberId)`
| カラム名 | 物理型 | 論理型 | 制約・デフォルト値 | 説明 |
| :--- | :--- | :--- | :--- | :--- |
| `attendanceId` | INTEGER | Int | `AttendanceRecords(id)` 参照 | 出席記録ID |
| `memberId` | INTEGER | Int | `Members(id)` 参照 | メンバーID |
| `checkedAt` | DATETIME | DateTime | 必須 | 出席打刻/登録日時 |
| `method` | INTEGER | AttendanceMethod | 任意 (Enum index) | 出席方法（会堂、YouTube、Meet等） |
| `memo` | TEXT | String | 任意 | 個別メモ |
| `isDeleted` | BOOLEAN | bool | デフォルト: `false` | 論理削除フラグ（同期復活防止） |
| `updatedAt` | DATETIME | DateTime | 任意 | 更新日時 |

### 3-5. MeetingRegulars (集会常連テーブル)
出席入力画面で「スター（常連）」として優先表示するメンバーのマスターです。
- **複合主キー**: `(meetingTypeId, memberId)`
| カラム名 | 物理型 | 論理型 | 制約・デフォルト値 | 説明 |
| :--- | :--- | :--- | :--- | :--- |
| `meetingTypeId` | INTEGER | Int | `MeetingTypes(id)` 参照 | 集会種別ID |
| `memberId` | INTEGER | Int | `Members(id)` 参照 | メンバーID |
| `createdAt` | DATETIME | DateTime | 必須 | 登録日時 |
| `isDeleted` | BOOLEAN | bool | デフォルト: `false` | 論理削除フラグ（同期復活防止用） |
| `updatedAt` | DATETIME | DateTime | 任意 | 更新日時 |

### 3-6. 関連拡張テーブル群 (将来機能および拡張用)
1. **MemberMilestones (マイルストーンテーブル)**
   - メンバー個人の歩み（受洗、入会、その他転機）を記録するテーブル。
   - フィールド: `id`, `memberId`, `date`, `title`, `description`, `isDeleted`, `createdAt`, `updatedAt`
2. **MinistryRoles (奉仕履歴テーブル)**
   - 教会内での奉仕（役員、教会学校教師など）の履歴。
   - フィールド: `id`, `memberId`, `role`, `startDate`, `endDate`, `isDeleted`, `createdAt`, `updatedAt`
3. **FamilyRelationships (家族関係テーブル)**
   - メンバー間の家族の紐付け（配偶者、親子等）。
   - フィールド: `id`, `fromMemberId`, `toMemberId`, `relationship`, `isDeleted`, `createdAt`, `updatedAt`
4. **PastoralLogs (牧会ログテーブル)**
   - 面談、相談内容等の記録（デリケートな情報のためロール制御対象）。
   - フィールド: `id`, `memberId`, `recordedAt`, `content`, `isDeleted`, `createdAt`, `updatedAt`
5. **CustomCategories (カスタムメンバー種別)** / **CustomMinistryGroups (カスタム奉仕グループ)**
   - ユーザーが動的に追加できるメンバー区分および奉仕グループテーブル。
   - フィールド: `id`, `name`, `color`, `displayOrder`, `isActive`, `isDeleted`, `createdAt`, `updatedAt`
6. **AttendanceGuests (ゲスト登録テーブル)**
   - メンバー名簿にいない新来者やゲスト出席者を、大人/子供、男女別で簡易集計するためのテーブル。
   - フィールド: `id`, `attendanceId`, `guestName`, `adultMaleCount`, `adultFemaleCount`, `childMaleCount`, `childFemaleCount`, `isDeleted`, `createdAt`, `updatedAt`
7. **SystemSettings (システム設定テーブル)**
   - 教会名、セットアップ完了フラグ、出席方法のカスタムラベル（会堂、YouTube、Meet等）を管理。
   - フィールド: `id`, `churchName`, `isSetupCompleted`, `inPersonLabel`, `youtubeLabel`, `meetLabel`, `isYoutubeEnabled`, `isMeetEnabled`, `isDeleted`, `createdAt`, `updatedAt`

---

## 4. 機能仕様

### 4-1. 認証とアクセスロール制御
セキュリティおよび個人情報保護の観点から、アプリ起動時に認証を要求し、以下のロールに基づく権限ガードを行います。
- **管理者 (Admin)**: 全機能へのアクセス権。パスワード変更、自動ログイン設定、データ同期・修復などを実行可能。
- **スタッフ (Staff)**: メンバー情報、出席記録、分析データの閲覧および書き込み。管理者専用設定にはアクセス不可。
- **閲覧専用 (Viewer)**: 出席記録の登録状態や統計情報の閲覧のみ。個人情報保護のため「個人別出席履歴」など一部画面にはアクセスガードが発動する。

### 4-2. メンバー管理
- **メンバー登録とクレンジング**:
  氏名・ふりがな・連絡先・各種日付（受洗・誕生日・入会）などを登録。
  「データ不備フィルター」により、「性別未設定」「生年月日未設定」「生まれ年不明」のレコードを絞り込み、一括でデータクレンジングを行うことができる。
- **日付の曖昧性対応**:
  「生まれ年や受洗年は分かっているが、月日までは不明」というケースに対応するため、日付選択時に「月日不明」チェックボックスを設ける。内部的には 1月1日 で補完保存しつつ、画面表示上は「年（和暦併記）」のみで表示する。年齢からの逆算設定も可能。
- **年齢算出**:
  生年月日から現在の年齢を動的に算出。召天メンバーについては「召天時没年齢」と「存命の場合の現在年齢」の双方を表示。歩みの記録タイムラインでは、ライフイベント当時の年齢も自動算出されて表示される。

### 4-3. 出席・献金管理
- **出席登録**:
  曜日・集会種別から名簿リストを動的に構築。「常連（スター）」登録されているメンバーが上位表示される。
  「対面（会堂）」「オンライン（YouTube/Meet）」等の個別出席方法を打刻できる。
  メンバー名簿を用いない「簡易入力モード」では、合計人数および手動での内訳（大人・子供）のみを登録可能。
- **献金額の記録**:
  集会ごとに献金の合計金額を入力し記録できる。
- **特別集会**:
  「元旦礼拝」「クリスマス特別集会」など、通常の集会枠（日曜日等の定期開催）に当てはまらない集会を「特別集会」として記録する。特別集会名は画面上からダイレクトに変更可能。
- **出席履歴の簡易編集・論理削除**:
  過去の出席履歴リストから、メモや献金額を簡易ダイアログで直接編集可能。また、出席記録や常連登録の削除時は、Google Drive同期による「意図しない復活」を防ぐため、物理削除ではなく `isDeleted = true` の「論理削除」を徹底する。

### 4-4. 統計・レポート・分析
- **期間・週次・集会フィルター**:
  分析画面において「対象年」と「期間（1〜12月、上半期、下半期、年間）」をChoiceChipで直接指定可能。
  「週フィルター」（第1〜5週の複数選択トグル）は、単月選択時のみ有効化される。さらに「集会種別」ごとの絞り込みも行える。
- **出席分析ダッシュボード**:
  - 平均出席者数（会堂/リモート/総出席）サマリーカード。
  - 出席者数推移（折れ線グラフ：描画データ数が多い場合はX軸の日付ラベルを自動で適切な点数に間引く）。
  - 出席者男女比率（円グラフ）。
  - 年齢層・世代別構成（棒グラフ）。
  - *注意*: グラフおよび推移データの集計において、統計のノイズとなる「特別集会」データは自動で除外される。
- **月別詳細レポート**:
  月別の出席数と献金額を一覧で「リスト形式」または「マトリクス（表形式）」で表示する。特別集会は専用のセクションに分けて下部に表示される。セル（日付、献金額、メモ）をタップすることで直接その場で編集ダイアログやDatePickerを呼び出し更新できる。
- **データエクスポート**:
  現在のフィルター絞り込み状態と完全に連動し、集計データを CSV または JSON 形式でローカルデバイスへ保存できる。

### 4-5. インフラと同期・自動アップデート
- **オフラインファースト**:
  すべてのデータはまずローカルのSQLiteに保存され、ネットワークがない環境でも快適に動作する。
- **Google Drive 同期**:
  Google アカウントと連携し、データベースのバックアップファイルを Google Drive 上に自動/手動で保存する。リモートフォルダが物理削除された場合の自動再生成や、同期マージ時のマスター重複（同一名カテゴリ等）の自動クリーンアップ・修復処理を備える。
- **自動アップデート**:
  最新のリリース情報を記載した GitHub Gist URL を内部参照し、起動時に確認。インストーラー（Windows）や APK（Android）をダウンロードする。Windows環境では、ファイルの上書き競合ハングアップを防ぐため、PowerShell経由で古いプロセスを完全に落としてから適用する安全な仕組みを持つ。Google Driveのセキュリティ警告画面に対処するため、自動でプレビューURLへ変換・トークン抽出を行う。

---

## 5. Webアプリ化（Flutter Web）への移行要件・不足仕様の整理
デスクトップ専用設計からWebブラウザ上で動作するWebアプリへと移行するにあたり、以下の改修が必要となります。

```mermaid
graph TD
    A[Shepherd Desktop] -->|移行改修| B[Shepherd Web]
    B --> C[Drift 接続のWasm化]
    B --> D[dart:io 依存の排除]
    B --> E[window_manager 等の除外]
    B --> F[Google OAuthのWeb対応]
    B --> G[自動アップデートのWeb除外]
```

### 5-1. データベース接続のWasm（WebAssembly）化
- **現状**: SQLiteのローカルファイルに対し、Driftの `NativeDatabase` (FFI接続) を使用して接続しています。
- **移行要件**:
  - Webブラウザ環境にはOSの直接的なファイルシステム接続がないため、**Wasm接続**を利用してブラウザの内部データベース（**IndexedDB**）へ保存する方式に切り替える必要があります。
  - `database_provider.dart` などにおいて、`kIsWeb` 定数を用いて、Web環境とデスクトップ環境でデータベースのオープン処理を条件分岐（条件付きインポート）させるようスキーマを調整します。

### 5-2. ファイル入出力（`dart:io`）の排除
- **現状**: `dart:io` の `File` クラスを用いて、ローカルの物理パス（`C:\Users\...`等）にCSV/JSONファイルやバックアップファイルを直接出力しています。
- **移行要件**:
  - Web環境では `dart:io` をインポートするだけでコンパイルエラー（Unsupported operation）となるため、ファイル出力ロジックを全面的に見直します。
  - CSV/JSONエクスポートの際は、データをメモリ上のバイト配列（`Uint8List`）として保持し、ブラウザの「Blobおよびアンカータグ（`<a>`）」のダウンロードトリガーを発火させてユーザーの「ダウンロード」フォルダに保存させる設計に書き換えます。ファイルのピックには `file_picker`（Web対応済み）を利用します。

### 5-3. デスクトップ専用パッケージのガード
- **現状**: デスクトップアプリとしてのウィンドウサイズ固定や最大化制御のために `window_manager` パッケージを使用しています。
- **移行要件**:
  - `window_manager` などのネイティブOS向けAPIはWeb環境では動作しません。
  - アプリ起動時の初期化ロジック等で `if (!kIsWeb)` などのガードを設け、Web環境ではこれらのパッケージが呼び出されないように制御します。

### 5-4. Google OAuth (Google Drive 同期) のWebアプリケーション設定
- **現状**: デスクトップアプリケーション用の OAuth クライアントIDを用いて認証しています。
- **移行要件**:
  - Google Cloud Consoleで「Webアプリケーション」としてのOAuthクライアントIDを別途追加作成し、リダイレクトURI（またはポップアップ設定）を正しく登録する必要があります。
  - 認証フロー実行時にブラウザのポップアップまたはページリダイレクトが発生するため、これに対応したWeb用ログインハンドラを設定します。

### 5-5. 自動アップデート機能のWeb環境における無効化
- **現状**: 起動時および設定画面からインストーラー（Windows）やAPK（Android）をダウンロードして更新します。
- **移行要件**:
  - Webアプリはサーバーから最新のHTML/JSアセットが常に配信されるため、クライアント側での「インストーラー適用によるアップデート」という概念自体が不要になります。
  - Web環境で実行されている場合は、設定画面の「アップデートの確認」項目およびデバッグ設定（バージョン連打による隠し画面）を非表示・無効化します。

---

## 6. 将来機能要件：「教団報告自動化（ワンクリック報告）」
各個教会が算出した月次の出席・統計レポート（出席数、内訳、献金額等）を、教団本部が管理するシステムへボタン一つで直接送信・報告するための要件定義です。

### 6-1. 通信インターフェースとデータ構造
教団本部側のシステム状況により、以下の送信手段を選択できるように設計します。
1. **REST API (HTTPS POST) 連携 (推奨)**:
   - 教団側の受付用API（エンドポイント）へ、暗号化したJSONデータを直接POST送信します。
   - スキーマ例:
     ```json
     {
       "church_code": "C12345",
       "report_year": 2026,
       "report_month": 6,
       "attendance_summary": {
         "sunday_worship_average": 45.5,
         "prayer_meeting_average": 12.0
       },
       "offering_total": 450000,
       "sent_at": "2026-06-06T17:30:00Z"
     }
     ```
2. **メール自動送信連携（API未提供の場合の代替案）**:
   - 教団側システムにAPIがない場合、アプリのバックエンドまたはローカルから教団指定のフォーマット（Excel / PDF）を生成し、教団報告専用アドレスへメールで自動送信します。

### 6-2. セキュリティ・認証
- **報告設定画面**:
  各教会設定に「教団連携設定」を追加し、教団から発行された「教会コード（ID）」および「報告用APIトークン（秘密鍵）」を登録するフィールドを設けます。
- **安全なトークン保管**:
  ブラウザ環境の `localStorage` 等に生データで置くことは避け、暗号化（またはセキュアなバックエンドでの処理）を考慮します。

### 6-3. 送信ログ・履歴管理 (ReportLogs テーブルの新規追加)
報告が正しく行われたか、エラーが発生したかを管理者が確認・再試行できるようにするためのテーブルをデータベースに追加します。

```mermaid
erDiagram
    ATTENDANCE_RECORDS ||--o{ REPORT_LOGS : "reported_in"
    REPORT_LOGS {
        int id PK
        int report_year
        int report_month
        datetime sent_at
        string status "SUCCESS / FAILED / SENDING"
        string response_message
        text sent_data_snapshot
    }
```

- **ReportLogs テーブル定義案**:
  - `id`: INTEGER (主キー, 自動インクリメント)
  - `reportYear`: INTEGER (対象年)
  - `reportMonth`: INTEGER (対象月)
  - `sentAt`: DATETIME (送信日時)
  - `status`: TEXT (送信状態 - 成功/失敗/送信中)
  - `responseMessage`: TEXT (教団サーバーから返された受付IDまたはエラー内容)
  - `sentDataSnapshot`: TEXT (実際に送信したJSONデータのスナップショット。送信時の検証用)
- **UI要件**:
  - 設定または分析画面内に「教団報告履歴」タブを追加し、過去の報告日時、担当者、成否ステータスを一覧表示します。失敗した場合はワンタップで「再送信」できる機能を設けます。
