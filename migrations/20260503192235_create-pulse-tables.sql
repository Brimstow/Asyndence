-- ============================================================
-- Asyndence: Ultradian Focus Timer — Initial Schema
-- Migration: 20260503192235_create-pulse-tables
-- ============================================================

-- ----------------------------------------------------------
-- 1. timer_sessions
-- Focus + break session records
-- ----------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.timer_sessions (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  start_time    TIMESTAMPTZ NOT NULL,
  end_time      TIMESTAMPTZ,
  focus_duration_seconds  INTEGER NOT NULL,
  break_duration_seconds  INTEGER NOT NULL,
  completed_cycles INTEGER  NOT NULL DEFAULT 0,
  outcome       TEXT        NOT NULL CHECK (outcome IN ('completed', 'abandoned', 'inProgress')),
  device_id     TEXT,
  synced        BOOLEAN     NOT NULL DEFAULT false,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------
-- 2. biometric_sessions
-- HRV tracking sessions tied to a timer session
-- ----------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.biometric_sessions (
  id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  timer_session_id  UUID        NOT NULL REFERENCES public.timer_sessions(id) ON DELETE CASCADE,
  start_time        TIMESTAMPTZ NOT NULL,
  end_time          TIMESTAMPTZ,
  reading_count     INTEGER     NOT NULL DEFAULT 0,
  average_metrics   JSONB,
  baseline_metrics  JSONB,
  final_metrics     JSONB,
  intensity_level   TEXT        CHECK (intensity_level IN ('crashed', 'declining', 'stable', 'rising')),
  device_id         TEXT,
  synced            BOOLEAN     NOT NULL DEFAULT false,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------
-- 3. hrv_readings
-- Individual HRV readings captured at a point in time
-- ----------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.hrv_readings (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  session_id    UUID        REFERENCES public.biometric_sessions(id) ON DELETE SET NULL,
  timestamp     TIMESTAMPTZ NOT NULL,
  metrics       JSONB       NOT NULL,
  device_id     TEXT,
  data_source   TEXT        NOT NULL DEFAULT 'unknown',
  synced        BOOLEAN     NOT NULL DEFAULT false,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------
-- 4. user_settings
-- Per-user, per-device configuration
-- ----------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.user_settings (
  id                          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id                     UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  focus_minutes               INTEGER     NOT NULL DEFAULT 90,
  break_minutes               INTEGER     NOT NULL DEFAULT 20,
  audio_enabled               BOOLEAN     NOT NULL DEFAULT true,
  visual_cues_enabled         BOOLEAN     NOT NULL DEFAULT true,
  audio_volume                DOUBLE PRECISION NOT NULL DEFAULT 0.7,
  wind_down_seconds           INTEGER     NOT NULL DEFAULT 120,
  ramp_up_seconds             INTEGER     NOT NULL DEFAULT 60,
  preferred_breathing_pattern TEXT,
  device_id                   TEXT,
  created_at                  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at                  TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id, device_id)
);

-- ============================================================
-- Indexes
-- ============================================================

-- Timer sessions: history queries by user, sorted by start time
CREATE INDEX idx_timer_sessions_user_start
  ON public.timer_sessions (user_id, start_time DESC);

-- Biometric sessions: FK lookup from timer session
CREATE INDEX idx_biometric_sessions_timer_session
  ON public.biometric_sessions (timer_session_id);

-- Biometric sessions: user's biometric history
CREATE INDEX idx_biometric_sessions_user_start
  ON public.biometric_sessions (user_id, start_time DESC);

-- HRV readings: time-series queries within a session
CREATE INDEX idx_hrv_readings_session_timestamp
  ON public.hrv_readings (session_id, timestamp DESC);

-- HRV readings: user's readings across sessions
CREATE INDEX idx_hrv_readings_user_timestamp
  ON public.hrv_readings (user_id, timestamp DESC);

-- User settings: lookup by user
CREATE INDEX idx_user_settings_user
  ON public.user_settings (user_id);

-- ============================================================
-- Row-Level Security
-- ============================================================

ALTER TABLE public.timer_sessions    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.biometric_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hrv_readings      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_settings     ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------
-- timer_sessions policies
-- ----------------------------------------------------------
CREATE POLICY "Users can view own timer sessions"
  ON public.timer_sessions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own timer sessions"
  ON public.timer_sessions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own timer sessions"
  ON public.timer_sessions FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own timer sessions"
  ON public.timer_sessions FOR DELETE
  USING (auth.uid() = user_id);

-- ----------------------------------------------------------
-- biometric_sessions policies
-- ----------------------------------------------------------
CREATE POLICY "Users can view own biometric sessions"
  ON public.biometric_sessions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own biometric sessions"
  ON public.biometric_sessions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own biometric sessions"
  ON public.biometric_sessions FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own biometric sessions"
  ON public.biometric_sessions FOR DELETE
  USING (auth.uid() = user_id);

-- ----------------------------------------------------------
-- hrv_readings policies
-- ----------------------------------------------------------
CREATE POLICY "Users can view own HRV readings"
  ON public.hrv_readings FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own HRV readings"
  ON public.hrv_readings FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own HRV readings"
  ON public.hrv_readings FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own HRV readings"
  ON public.hrv_readings FOR DELETE
  USING (auth.uid() = user_id);

-- ----------------------------------------------------------
-- user_settings policies
-- ----------------------------------------------------------
CREATE POLICY "Users can view own settings"
  ON public.user_settings FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own settings"
  ON public.user_settings FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own settings"
  ON public.user_settings FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own settings"
  ON public.user_settings FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================
-- Auto-update updated_at trigger function
-- ============================================================
CREATE OR REPLACE FUNCTION public.set_updated_at()
  RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_timer_sessions_updated_at
  BEFORE UPDATE ON public.timer_sessions
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER set_biometric_sessions_updated_at
  BEFORE UPDATE ON public.biometric_sessions
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER set_hrv_readings_updated_at
  BEFORE UPDATE ON public.hrv_readings
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER set_user_settings_updated_at
  BEFORE UPDATE ON public.user_settings
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();