-- AI Fitness Expert: Supabase Schema

-- Users table (one row per registered user)
CREATE TABLE users (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  telegram_id TEXT UNIQUE,
  whatsapp_number TEXT UNIQUE,
  name TEXT,
  daily_calories_target NUMERIC DEFAULT 1750,
  daily_protein_target_g NUMERIC DEFAULT 170,
  daily_fat_target_g NUMERIC DEFAULT 60,
  timezone TEXT DEFAULT 'UTC',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Meal logs table (one row per meal entry)
CREATE TABLE meal_logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  meal_description TEXT NOT NULL,
  calories NUMERIC NOT NULL DEFAULT 0,
  protein_g NUMERIC NOT NULL DEFAULT 0,
  fat_g NUMERIC NOT NULL DEFAULT 0,
  raw_llm_response JSONB,
  logged_at TIMESTAMPTZ DEFAULT NOW()
);

-- Daily summaries (computed at end of day)
CREATE TABLE daily_summaries (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  total_calories NUMERIC DEFAULT 0,
  total_protein_g NUMERIC DEFAULT 0,
  total_fat_g NUMERIC DEFAULT 0,
  calorie_target_met BOOLEAN DEFAULT FALSE,
  protein_target_met BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, date)
);

-- Indexes for fast lookups
CREATE INDEX idx_meal_logs_user_date ON meal_logs(user_id, date);
CREATE INDEX idx_daily_summaries_user_date ON daily_summaries(user_id, date);
