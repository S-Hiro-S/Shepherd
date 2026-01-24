# リアルタイム同期 (Supabase + PowerSync) セットアップガイド

このガイドでは、Shepherdアプリでリアルタイム同期機能を有効にするためのクラウド側の設定手順を解説します。

## 1. Supabase (データベース) の設定

Supabaseは、クラウド上のPostgreSQLデータベースと認証機能を提供します。

### 手順
1. [Supabase](https://supabase.com/) にアクセスし、アカウント作成・ログインします。
2. **"New Project"** をクリックし、新しいプロジェクトを作成します。
    - **Name**: `Shepherd` (任意)
    - **Database Password**: 強力なパスワードを設定（忘れないようにメモしてください）
    - **Region**: `Tokyo` (日本で使用する場合)
3. プロジェクト作成完了まで数分待ちます。
4. サイドバーメニューの **"Settings" (歯車アイコン) > "API"** を開きます。
5. 以下の情報をメモします（`lib/config/supabase_config.dart` に入力します）：
    - **Project URL** (`https://...supabase.co`)
    - **anon public** key (`ey...`)

### テーブルとPublicationの作成
Driftのスキーマと同じテーブルをSupabase上に作成し、**PowerSync用のPublicationを作成する**必要があります。
Supabaseの **SQL Editor** で以下のコマンドを実行してください。

```sql
-- 1. PowerSync用のPublicationを作成（必須）
CREATE PUBLICATION powersync FOR TABLE 
  members, 
  attendance_records, 
  attendance_members, 
  meeting_types; 
  -- ※本来は全てのテーブルを列挙する必要がありますが、まずは動作確認用に主要なものだけでOKです。
  -- 後でPowerSync Dashboardが不足テーブルを教えてくれます。

-- 2. テーブル作成（まだの場合）
-- TODO: Driftのテーブル定義に対応するCREATE TABLE文を実行してください。
```

## 2. PowerSync (同期エンジン) の設定

PowerSyncは、Supabaseとアプリ間のデータを効率的に同期・キャッシュするサービスです。

### 手順
1. [PowerSync Dashboard](https://www.powersync.com/) にアクセスし、アカウント作成・ログインします。
2. **"Create New Instance"** をクリックします。
    - **Name**: `Shepherd Sync` (任意)
    - **Cloud Region**: Supabaseと同じか近いリージョンを選択
3. 作成後、**"Connect Database"** タブを開きます。
    - **Type**: `Supabase` があれば選択します。**なければ `Postgres` を選択してください。**
    - **URI**: Supabaseダッシュボード画面上部の **[Connect]** ボタンをクリックし、**"URI"** タブを選択してコピーします。
    - または: サイドバーの `Settings` > `Database` > `Connection string` のURIモードを選択します。
        - **重要**: `[YOUR-PASSWORD]` の部分は、プロジェクト作成時に設定した**データベースパスワード**に書き換えてください。
    - **SSL Mode**: **`verify-full`** を選択してください。（SupabaseはSSL接続に対応しています）
    - 接続テスト (Test Connection) を行い、成功したら保存します。
4. **"Credentials"** または **"Client Side Setup"** セクションを探します。
    - **PowerSync Instance URL** (`https://foo.powersync.journeyapps.com`) をメモします。

### Sync Rules (同期ルール) の設定
PowerSyncでは、「どのデータを誰に同期するか」を `sync-rules.yaml` で定義します。
今回の試験実装では、アクセス制御を行わず**全てのデータを全端末に同期**する簡単な設定を使用します。

Dashboardの **"Sync Rules"** エディタに以下を貼り付けて **"Publish"** してください。

```yaml
bucket_definitions:
  global:
    # 全てのユーザーに全てのデータを同期する設定（本番運用時は注意）
    data:
      - select * from members
      - select * from meeting_types
      - select * from attendance_records
      - select * from attendance_members
      - select * from meeting_regulars
      - select * from member_milestones
      - select * from ministry_roles
      - select * from family_relationships
      - select * from pastoral_logs
      - select * from custom_categories
      - select * from custom_ministry_groups
      - select * from attendance_guests
      - select * from system_settings
```

## 3. アプリへの設定反映

1. VS Codeで `lib/config/supabase_config.dart` を開きます。
2. 取得した値を入力します。

```dart
class SupabaseConfig {
  static const String url = 'https://YOUR_PROJECT.supabase.co';
  static const String anonKey = 'YOUR_ANON_KEY';
  static const String powerSyncUrl = 'https://YOUR_INSTANCE.powersync.journeyapps.com';
}
```

3. アプリを再起動し、Welcome画面で「クラウド同期 (試験版)」を選択してください。
