-- Shepherd App Schema for Supabase
-- Driftのテーブル定義 (lib/database/tables.dart) に基づくPostgreSQL用スキーマ

-- メンバー (members)
CREATE TABLE members (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    photo_url TEXT,
    furigana TEXT,
    phone_number TEXT,
    email TEXT,
    address TEXT,
    join_date TIMESTAMP NOT NULL,
    birth_date TIMESTAMP,
    is_birth_year_unknown BOOLEAN DEFAULT FALSE,
    baptism_date TIMESTAMP,
    is_baptism_year_unknown BOOLEAN DEFAULT FALSE,
    category INTEGER,
    ministry_group INTEGER,
    notes TEXT,
    favorite_hymn TEXT,
    death_date TIMESTAMP,
    is_in_separate_list BOOLEAN DEFAULT FALSE,
    gender INTEGER,
    joined_at TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

-- 集会種別 (meeting_types)
CREATE TABLE meeting_types (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    color TEXT,
    day_of_week INTEGER,
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

-- 出席記録 (attendance_records)
CREATE TABLE attendance_records (
    id SERIAL PRIMARY KEY,
    date TIMESTAMP NOT NULL,
    meeting_type_id INTEGER REFERENCES meeting_types(id),
    notes TEXT,
    memo TEXT,
    special_event_name TEXT,
    offering_amount INTEGER,
    total_count INTEGER DEFAULT 0,
    is_summary_only BOOLEAN DEFAULT FALSE,
    manual_adult_count INTEGER,
    manual_child_count INTEGER,
    cloud_doc_id TEXT,
    last_synced_at TIMESTAMP,
    needs_sync BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    updated_by TEXT
);

-- 出席メンバー (attendance_members) - 中間テーブル
CREATE TABLE attendance_members (
    attendance_id INTEGER REFERENCES attendance_records(id),
    member_id INTEGER REFERENCES members(id),
    checked_at TIMESTAMP NOT NULL,
    method INTEGER,
    memo TEXT,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP,
    PRIMARY KEY (attendance_id, member_id)
);

-- 常連メンバー (meeting_regulars)
CREATE TABLE meeting_regulars (
    meeting_type_id INTEGER REFERENCES meeting_types(id),
    member_id INTEGER REFERENCES members(id),
    created_at TIMESTAMP NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP,
    PRIMARY KEY (meeting_type_id, member_id)
);

-- マイルストーン (member_milestones)
CREATE TABLE member_milestones (
    id SERIAL PRIMARY KEY,
    member_id INTEGER REFERENCES members(id),
    date TIMESTAMP NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    created_at TIMESTAMP NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL
);

-- 奉仕履歴 (ministry_roles)
CREATE TABLE ministry_roles (
    id SERIAL PRIMARY KEY,
    member_id INTEGER REFERENCES members(id),
    role TEXT NOT NULL,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP,
    created_at TIMESTAMP NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL
);

-- 家族関係 (family_relationships)
CREATE TABLE family_relationships (
    id SERIAL PRIMARY KEY,
    from_member_id INTEGER REFERENCES members(id),
    to_member_id INTEGER REFERENCES members(id),
    relationship TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL
);

-- 牧会ログ (pastoral_logs)
CREATE TABLE pastoral_logs (
    id SERIAL PRIMARY KEY,
    member_id INTEGER REFERENCES members(id),
    recorded_at TIMESTAMP NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL
);

-- カスタムカテゴリ (custom_categories)
CREATE TABLE custom_categories (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    color TEXT,
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL
);

-- カスタム奉仕グループ (custom_ministry_groups)
CREATE TABLE custom_ministry_groups (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    color TEXT,
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL
);

-- ゲスト出席 (attendance_guests)
CREATE TABLE attendance_guests (
    id SERIAL PRIMARY KEY,
    attendance_id INTEGER REFERENCES attendance_records(id),
    guest_name TEXT NOT NULL,
    adult_male_count INTEGER DEFAULT 0,
    adult_female_count INTEGER DEFAULT 0,
    child_male_count INTEGER DEFAULT 0,
    child_female_count INTEGER DEFAULT 0,
    created_at TIMESTAMP NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL
);

-- システム設定 (system_settings)
CREATE TABLE system_settings (
    id SERIAL PRIMARY KEY,
    church_name TEXT DEFAULT 'Shepherd',
    is_setup_completed BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

-- 最後にPublicationの設定を更新
-- (既にCREATE PUBLICATION powersync; を実行済みの場合)
ALTER PUBLICATION powersync ADD TABLE 
    members, 
    meeting_types, 
    attendance_records, 
    attendance_members, 
    meeting_regulars,
    member_milestones,
    ministry_roles,
    family_relationships,
    pastoral_logs,
    custom_categories,
    custom_ministry_groups,
    attendance_guests,
    system_settings;
