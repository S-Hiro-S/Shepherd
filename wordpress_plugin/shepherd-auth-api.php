<?php
/**
 * Plugin Name: Shepherd Auth API
 * Description: Shepherd アプリ用の認証 REST API (JWT)
 * Version: 1.0.0
 * Author: Antigravity
 */

if (!defined('ABSPATH')) exit;

class Shepherd_Auth_API {
    private $namespace = 'shepherd/v1';
    private $secret_key = 'CHANGE_THIS_TO_A_RANDOM_STRING'; // 実際にはwp-configに書くべき

    public function __construct() {
        add_action('rest_api_init', [$this, 'register_routes']);
    }

    public function register_routes() {
        // ログインエンドポイント
        register_rest_route($this->namespace, '/login', [
            'methods' => 'POST',
            'callback' => [$this, 'handle_login'],
            'permission_callback' => '__return_true',
        ]);

        // トークン検証エンドポイント
        register_rest_route($this->namespace, '/validate', [
            'methods' => 'POST',
            'callback' => [$this, 'validate_token'],
            'permission_callback' => '__return_true',
        ]);
    }

    public function handle_login($request) {
        $username = $request->get_param('username');
        $password = $request->get_param('password');

        if (empty($username) || empty($password)) {
            return new WP_Error('missing_params', 'ユーザーIDとパスワードが必要です', ['status' => 400]);
        }

        $user = wp_authenticate($username, $password);

        if (is_wp_error($user)) {
            return new WP_Error('invalid_login', 'ユーザーIDまたはパスワードが正しくありません', ['status' => 403]);
        }

        // ユーザー情報の取得
        $roles = $user->roles;
        $is_admin = in_array('administrator', $roles) || in_array('shepherd_admin', $roles);
        
        // シンプルなJWTライクなトークン生成 (本番では Firebase JWT 等を推奨)
        $token = base64_encode(json_encode([
            'user_id' => $user->ID,
            'username' => $user->user_login,
            'exp' => time() + (30 * DAY_IN_SECONDS)
        ]));

        return [
            'token' => $token,
            'user' => [
                'id' => $user->ID,
                'username' => $user->user_login,
                'nickname' => $user->display_name,
                'email' => $user->user_email,
                'role' => $is_admin ? 'admin' : 'user',
            ],
            'status' => 'success'
        ];
    }

    public function validate_token($request) {
        $token = $request->get_param('token');
        if (empty($token)) return false;
        
        $data = json_decode(base64_decode($token), true);
        if (!$data || $data['exp'] < time()) {
            return new WP_Error('expired_token', 'トークンの期限が切れています', ['status' => 401]);
        }
        
        return ['valid' => true];
    }
}

new Shepherd_Auth_API();
