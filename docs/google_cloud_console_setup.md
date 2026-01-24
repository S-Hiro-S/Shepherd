# Google Cloud Console 設定ガイド

このアプリでGoogle Drive同期を使用するには、Google Cloud Consoleでの設定が必要です。

## 1. プロジェクト作成

1. [Google Cloud Console](https://console.cloud.google.com/) にアクセス
2. 「新しいプロジェクト」をクリック
3. プロジェクト名を入力（例: `Shepherd App`）
4. 「作成」をクリック

## 2. Google Drive API 有効化

1. 左側メニューから「APIとサービス」→「ライブラリ」を選択
2. 「Google Drive API」を検索
3. 「有効にする」をクリック

## 3. OAuth 同意画面の設定

1. 「APIとサービス」→「OAuth 同意画面」を選択
2. ユーザータイプ: 「外部」を選択（組織内のみの場合は「内部」）
3. 以下を入力:
   - アプリ名: `Shepherd`
   - ユーザーサポートメール: あなたのメールアドレス
   - デベロッパーの連絡先: あなたのメールアドレス
4. スコープ: デフォルトのまま続行
5. テストユーザー: 開発中は自分のGoogleアカウントを追加

## 4. OAuth クライアントID 作成

### Android 用

1. 「APIとサービス」→「認証情報」を選択
2. 「認証情報を作成」→「OAuthクライアントID」
3. アプリケーションの種類: **Android**
4. 名前: `Shepherd Android`
5. パッケージ名: `com.church.shepherd`
6. SHA-1証明書フィンガープリント: `71:06:B4:29:30:A4:45:66:92:3F:C2:D1:6D:EA:9D:47:E4:6C:6B:66`
   - ※上記は開発用(debug)のフィンガープリントです
   - リリース版では異なるkeystoreのSHA-1が必要になります
7. 「作成」をクリック

### Windows / デスクトップ用

1. 「認証情報を作成」→「OAuthクライアントID」
2. アプリケーションの種類: **デスクトップアプリ**
3. 名前: `Shepherd Desktop`
4. 「作成」をクリック
5. **クライアントIDをコピー**（後でコードに設定する場合に使用）
566843025785-3v374uge00nprdq48o99o7gjo6iqvgtv.apps.googleusercontent.com

## 5. 動作確認

1. アプリを起動
2. 「設定」→「データ管理と同期」を開く
3. 「Google Drive同期」を選択
4. 「ログイン」をクリック
5. Googleアカウントにサインイン
6. 「今すぐ同期」で動作確認

## トラブルシューティング

### 「PlatformException: sign_in_failed」エラー

- SHA-1フィンガープリントが正しく設定されているか確認
- パッケージ名が `com.church.shepherd` と一致しているか確認

### 「permission denied」エラー

- Google Drive APIが有効になっているか確認
- OAuth同意画面でテストユーザーに自分のアカウントを追加しているか確認
