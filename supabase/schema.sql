-- Manuscript — 紙上時光｜Kiki OS Cross-Device Sync Schema (Supabase PostgreSQL)
-- 與 Kiki OS (Life Blueprint / Mileage Optimizer / Japan Daily Reader) 共用同一 Supabase 專案
-- 所有稿件與個人文具設定皆由 PostgreSQL RLS (auth.uid() = user_id) 嚴格隔離

CREATE TABLE IF NOT EXISTS public.manuscript_states (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  schema_version integer NOT NULL DEFAULT 1,
  revision bigint NOT NULL DEFAULT 1,
  device_id text NOT NULL DEFAULT '',
  state jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.manuscript_states ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "manuscript_select_own" ON public.manuscript_states;
CREATE POLICY "manuscript_select_own"
  ON public.manuscript_states FOR SELECT
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "manuscript_insert_own" ON public.manuscript_states;
CREATE POLICY "manuscript_insert_own"
  ON public.manuscript_states FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "manuscript_update_own" ON public.manuscript_states;
CREATE POLICY "manuscript_update_own"
  ON public.manuscript_states FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "manuscript_delete_own" ON public.manuscript_states;
CREATE POLICY "manuscript_delete_own"
  ON public.manuscript_states FOR DELETE
  USING (auth.uid() = user_id);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.manuscript_states TO authenticated;
REVOKE ALL ON public.manuscript_states FROM anon;

ALTER TABLE public.manuscript_states REPLICA IDENTITY FULL;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'manuscript_states'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.manuscript_states;
  END IF;
END $$;
