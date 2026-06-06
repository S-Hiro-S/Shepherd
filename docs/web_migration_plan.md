# Webアプリ化ハイブリッド移行設計・計画書

## 1. 背景と基本方針
本ドキュメントは、「Shepherd（教会出席・メンバー管理システム）」の現在のWindows/Android向けアプリの仕組みを維持・共存させつつ、Webアプリ版（Flutter Web）へ安全かつシームレスに移行するためのアーキテクチャ設計および実装ロードマップです。

ユーザー様からのフィードバックを基に、以下の3大方針を追求します。

1. **起動・同期の超高速化（登録者1名前提のロック方式同期）**
   同時に複数人が同一教会のデータへアクセスして競合することは発生しない（登録担当者は常に1人）という前提に基づき、常時接続が必要な同期エンジン（PowerSync等）を回避します。Supabase上に軽量な排他制御（ロック）テーブルを配置し、セッション開始時の一括差分ダウンロードおよび終了時の一括アップロードによるシンプルな同期モデルを構築し、通信オーバーヘッドを排除します。
2. **完全ローカル（オフライン・スタンドアロン）モードの完全維持**
   インターネットに接続できない環境（オフラインタブレットなど）での使用を考慮し、Windows/Androidアプリではクラウド同期を設定しない限り、起動時の通信やロック確認を一切行わない「完全ローカルモード」を維持します。これにより、従来通りの超高速な起動と動作を保証します。
3. **教団報告機能の簡略化（JSONエクスポートへの限定）**
   複雑な通信APIの構築は行わず、統計・レポート画面から「提出用フォーマットに準拠したJSONファイル」をローカルに直接書き出す（ダウンロードする）機能として実装します。

---

## 2. システムアーキテクチャ全体像（ハイブリッド共存モデル）
単一のFlutterコードベースから、Windows（デスクトップ）、Android（モバイル/タブレット）、Web（ブラウザ）の3環境を同時にビルド可能にします。

```mermaid
graph TD
    A[Shepherd シングルコードベース] --> B[Web プラットフォーム]
    A --> C[Windows / Android プラットフォーム]
    
    B --> B1[Drift WasmDatabase / IndexedDB]
    B --> B2[ロック方式クラウド同期必須]
    B --> B3[ブラウザダウンロードによるJSON出力]
    
    C --> C1[Drift NativeDatabase / SQLite]
    C --> C2[動作モードの選択が可能]
    C2 --> C2a[完全ローカルモード]
    C2 --> C2b[Google Drive同期モード]
    C2 --> C2c[ロック方式クラウド同期モード]
    C --> C3[ファイルIOによるJSON出力]
```

### 2-1. 条件付きインポート（Conditional Imports）とプラットフォームガード
Webブラウザ環境では `dart:io` （ファイルアクセス）がサポートされず、デスクトップ専用パッケージ（`window_manager`など）はコンパイルエラーとなります。これらを共存させるため、以下のコード設計を採用します。

- **プラットフォーム判定定数の活用**:
  `kIsWeb` 定数（`package:flutter/foundation.dart`）を用いて、デスクトップ専用の初期化コードをガードします。
  ```dart
  if (!kIsWeb) {
    // window_manager の初期化やウィンドウサイズ制御を実行
  }
  ```
- **条件付きインポートの構成例** (`database_connection.dart`):
  ```dart
  // stubファイル、web用、native用でインターフェースを分離
  export 'connection_stub.dart'
    if (dart.library.html) 'connection_web.dart'
    if (dart.library.io) 'connection_native.dart';
  ```

---

## 3. 完全ローカル（オフライン）モードの設計
オフラインタブレット等でクラウド同期を設定せずに使用する場合の仕様です。

- **通信処理の完全バイパス**:
  アプリの設定情報（`SystemSettings`）に「同期モード：完全ローカル」がある場合、起動時のSupabase接続確認、ロック獲得処理、データのプッシュ/プル処理をすべてバイパスします。
- **データ永続化**:
  ローカルの SQLite データベース（Drift / NativeDatabase）への直接読み書きのみを行い、デバイス内で完結させます。
- **手動バックアップ手順**:
  Google Drive同期も行わない完全オフライン環境では、設定画面の「データバックアップ」からデータベースファイル（`shepherd_db`）の保存先フォルダをエプローラーで開き、手動でUSBメモリ等にコピーできる導線を維持します。

---

## 4. ロック方式による高速同期モデル（Web / オンライン共存用）
オンライン環境でWeb版およびWindows/Android版をクラウド（Supabase）と同期して使用する場合の、排他制御（ロック）を用いた同期仕様です。

### 4-1. ロック管理テーブル `sync_locks` (Supabase側)
```sql
CREATE TABLE sync_locks (
  church_code VARCHAR(50) PRIMARY KEY,
  locked_by_device VARCHAR(100) NOT NULL,
  locked_at TIMESTAMP WITH TIME ZONE NOT NULL,
  expires_at TIMESTAMP WITH TIME ZONE NOT NULL
);
```

### 4-2. 同期シーケンス

```mermaid
sequenceDiagram
    autonumber
    actor User as ユーザー
    participant App as アプリ (Web/Native)
    participant Cloud as Supabase (Cloud)
    
    User->>App: アプリ起動 / 編集開始
    App->>Cloud: ロック状況の確認 (Query sync_locks)
    
    alt ロックが空いている、または期限切れ
        App->>Cloud: ロック獲得 (Upsert sync_locks)
        App->>Cloud: 前回の同期以降の差分データ取得 (一括DL)
        App->>App: ローカルDBの更新
        App-->>User: 通常編集モードで起動完了 (高速)
    else 他のデバイスがロック中
        App-->>User: 「閲覧専用モード」で起動完了 (警告表示)
    end
    
    Note over App, Cloud: 編集作業 (ローカルSQLite/IndexedDBへの書き込み)
    
    User->>App: アプリ終了 / ログアウト
    App->>Cloud: ローカルの変更差分データを一括アップロード
    App->>Cloud: ロック解放 (Delete sync_locks)
    App-->>User: 終了完了
```

### 4-3. 仕様詳細
- **高速ダウンロード（起動時）**:
  最後に同期した日時（`lastSyncedAt`）を保持しておき、Supabase上の各テーブルから `updated_at > lastSyncedAt` のレコードのみをクエリして一括取得し、ローカルDBを更新します。常時通信しないため、起動にかかる時間はほぼ1リクエスト分で済み、劇的に高速化します。
- **高速アップロード（終了時）**:
  ローカルで編集されたレコード（`updatedAt > lastSyncedAt` かつ `isDeleted` フラグが付いたもの）のみを抽出し、Supabase側へバルクインサート/アップデート（Upsert）を一括で送信します。
- **セッション維持とTTL（有効期限）**:
  予期せぬシャットダウンやブラウザクローズによりロックが解放されなかった場合を防ぐため、ロックの有効期限（`expires_at`）は **「獲得から30分」** とし、アプリ動作中はバックグラウンドで10分ごとにタイマーで有効期限を延長（ハートビート）します。期限切れのロックは、他端末の起動時に自動で上書き解放されます。

---

## 5. データストレージのWeb対応（Drift Wasm化）
ブラウザ環境での Drift データベース接続の設計です。

- **WasmDatabase の構築**:
  `sqlite3.wasm` と `drift_worker.js` を Web サーバー上の `web/` ディレクトリに配置し、ブラウザの **IndexedDB** ストレージ上にデータベースを構築します。
- **データベース接続プロバイダの分岐**:
  ```dart
  Future<QueryExecutor> connectDatabase() async {
    if (kIsWeb) {
      return WasmDatabase.open(
        databaseName: 'shepherd_db',
        sqlite3Uri: Uri.parse('sqlite3.wasm'),
        driftWorkerUri: Uri.parse('drift_worker.js'),
      );
    } else {
      // 従来の NativeDatabase (SQLiteファイル)
      final dbFile = await getDatabaseFile();
      return NativeDatabase(dbFile);
    }
  }
  ```

---

## 6. 教団報告用JSONエクスポート機能
統計・分析データを出力するための簡易機能です。

### 6-1. 送出データスキーマ（JSON構造案）
教団本部が扱いやすいよう、対象年月の集計情報および集会ごとのサマリーを出力します。個人情報保護のため、メンバーの氏名などの個別プライバシー情報は含めず、統計数字のみに絞ります。
```json
{
  "shepherd_version": "0.2.9",
  "church_code": "C12345",
  "church_name": "○○キリスト教会",
  "report_year": 2026,
  "report_month": 6,
  "summary": {
    "total_members": 120,
    "active_members": 95,
    "attendance_rate_average": 78.5
  },
  "meetings": [
    {
      "meeting_name": "主日礼拝",
      "occurrences_count": 4,
      "average_attendees": {
        "total": 45,
        "in_person": 35,
        "remote": 10
      },
      "average_offering": 125000
    },
    {
      "meeting_name": "教会学校",
      "occurrences_count": 4,
      "average_attendees": {
        "total": 12,
        "in_person": 12,
        "remote": 0
      },
      "average_offering": 2500
    }
  ],
  "exported_at": "2026-06-06T17:50:00Z"
}
```

### 6-2. ファイル保存の実装方針
- **Web環境**:
  `dart:html` または `universal_html` パッケージを用いて、JSON文字列をブラウザのBlobデータとしてラップし、一時的なダウンロード用アンカータグを動的に生成してクリック（発火）させます。
  ```dart
  import 'dart:html' as html;

  void downloadJsonWeb(String jsonString, String fileName) {
    final blob = html.Blob([jsonString], 'application/json');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute("download", fileName)
      ..click();
    html.Url.revokeObjectUrl(url);
  }
  ```
- **Windows / Android環境**:
  従来通り、ファイル保存ダイアログを表示してローカルフォルダに直接書き出します。

---

## 7. フェーズ別実装ロードマップ

### Phase 1: Web動作基盤と完全ローカルモードの確立
- **目的**: まず現在の状態でWebアプリとしてコンパイルしてブラウザ上で完全に（同期なしローカルのみで）動作させ、オフラインタブレット用の完全ローカルモードも整理します。
- **タスク**:
  - `drift` の WebAssembly / IndexedDB 接続設定の追加。
  - `kIsWeb` ガードによる `window_manager` の除外および条件付きインポートによる `dart:io` の分離。
  - Windows/Androidでの同期機能を完全にバイパスする「完全ローカルモード」の動作確認と設定画面への明示。

### Phase 2: ロック同期システムとJSON書き出しの実装
- **目的**: Web/オンライン環境向けの高速ロック同期と、教団報告用のJSONデータ出力を実装します。
- **タスク**:
  - Supabase上に `sync_locks` テーブルを作成。
  - 起動時のロック検証と差分高速ダウンロード・終了時の差分アップロードおよびロック解放機能の実装。
  - 統計画面に「教団提出データ出力（JSON）」ボタンを実装し、WebでのBlobダウンロード・デスクトップでのファイルエクスポートを実装。
