-- 客户记录表
CREATE TABLE IF NOT EXISTS customer_tracking (
  id BIGSERIAL PRIMARY KEY,
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  customer_name TEXT DEFAULT '',
  bank TEXT NOT NULL,
  apply_amount NUMERIC DEFAULT 0,
  loan_amount NUMERIC DEFAULT 0,
  status TEXT DEFAULT '预约开户',
  detail TEXT DEFAULT '',
  note TEXT DEFAULT '',
  next_date DATE,
  person TEXT DEFAULT '',
  is_deleted BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 账号表
CREATE TABLE IF NOT EXISTS user_accounts (
  id BIGSERIAL PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL DEFAULT '123456',
  role TEXT NOT NULL DEFAULT 'sub',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 操作日志表
CREATE TABLE IF NOT EXISTS change_log (
  id BIGSERIAL PRIMARY KEY,
  username TEXT NOT NULL,
  action TEXT NOT NULL,
  record_id BIGINT,
  detail TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS策略（先删后建，避免冲突）
ALTER TABLE customer_tracking ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE change_log ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "r1" ON customer_tracking;
DROP POLICY IF EXISTS "r2" ON customer_tracking;
DROP POLICY IF EXISTS "r3" ON customer_tracking;
DROP POLICY IF EXISTS "r4" ON customer_tracking;
DROP POLICY IF EXISTS "a1" ON customer_tracking;
DROP POLICY IF EXISTS "a2" ON customer_tracking;
DROP POLICY IF EXISTS "a3" ON customer_tracking;
DROP POLICY IF EXISTS "a4" ON customer_tracking;
CREATE POLICY "r1" ON customer_tracking FOR SELECT USING (is_deleted = FALSE);
CREATE POLICY "r2" ON customer_tracking FOR INSERT WITH CHECK (true);
CREATE POLICY "r3" ON customer_tracking FOR UPDATE USING (true) WITH CHECK (true);
CREATE POLICY "r4" ON customer_tracking FOR DELETE USING (true);

DROP POLICY IF EXISTS "ua_select" ON user_accounts;
DROP POLICY IF EXISTS "ua_insert" ON user_accounts;
DROP POLICY IF EXISTS "ua_update" ON user_accounts;
DROP POLICY IF EXISTS "ua_delete" ON user_accounts;
CREATE POLICY "ua_select" ON user_accounts FOR SELECT USING (true);
CREATE POLICY "ua_insert" ON user_accounts FOR INSERT WITH CHECK (true);
CREATE POLICY "ua_update" ON user_accounts FOR UPDATE USING (true) WITH CHECK (true);
CREATE POLICY "ua_delete" ON user_accounts FOR DELETE USING (true);

DROP POLICY IF EXISTS "cl_all" ON change_log;
CREATE POLICY "cl_all" ON change_log FOR ALL USING (true) WITH CHECK (true);

-- 实时同步
ALTER PUBLICATION supabase_realtime ADD TABLE customer_tracking;

-- 默认账号（密码SHA256哈希）
INSERT INTO user_accounts (username, password, role) VALUES 
('sunjia8888','15e2b0d3c33891ebb0f1ef609ec419420c20e320ce94c65fbc8c3312448eb225','super'),
('程锐','8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92','deputy'),
('孙佳龙','8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92','sub')
ON CONFLICT (username) DO NOTHING;

-- V2.1 内部增强版增量字段（重复执行安全）
ALTER TABLE customer_tracking
  ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS deleted_by TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS updated_by TEXT DEFAULT '';

ALTER TABLE user_accounts
  ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW(),
  ADD COLUMN IF NOT EXISTS last_login_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS must_change_password BOOLEAN DEFAULT FALSE;

ALTER TABLE change_log
  ADD COLUMN IF NOT EXISTS customer_name TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS field_name TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS old_value TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS new_value TEXT DEFAULT '';

CREATE INDEX IF NOT EXISTS idx_customer_tracking_next_date ON customer_tracking(next_date);
CREATE INDEX IF NOT EXISTS idx_customer_tracking_deleted_at ON customer_tracking(is_deleted, deleted_at);
CREATE INDEX IF NOT EXISTS idx_change_log_record_id ON change_log(record_id);
